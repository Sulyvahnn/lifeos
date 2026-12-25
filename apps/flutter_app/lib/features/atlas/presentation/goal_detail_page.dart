import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/db/app_database.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/logical_date.dart';
import '../../journal/application/journal_providers.dart';
import '../../log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../plan/presentation/sheets/task_editor_sheet.dart';
import '../application/atlas_providers.dart';
import '../domain/atlas_icons.dart';
import '../domain/atlas_models.dart';
import 'sheets/goal_editor_sheet.dart';
import 'sheets/milestone_editor_sheet.dart';
import 'widgets/atlas_progress_bar.dart';

enum _ActivityFilter { all, journal, logs, tasks }

/// Dedicated warm-paper detail view for a single Atlas Goal showing progress
/// controls, ordered milestones, drift indicator, and reverse activity feed.
class GoalDetailPage extends ConsumerStatefulWidget {
  const GoalDetailPage({
    super.key,
    required this.goalId,
  });

  final String goalId;

  static Future<void> push(BuildContext context, {required String goalId}) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => GoalDetailPage(goalId: goalId),
      ),
    );
  }

  @override
  ConsumerState<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends ConsumerState<GoalDetailPage> {
  _ActivityFilter _activityFilter = _ActivityFilter.all;
  double? _manualSliderDraft;

  Future<void> _confirmAndDeleteGoal(BuildContext context, AtlasGoal goal) async {
    final tokens = context.tokens;
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text(
          'Soft-deletes "${goal.title}", its milestones, and links to it.',
          style: tokens.bodySecondary,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await ref.read(atlasRepositoryProvider).softDeleteGoal(goal.id);
    if (mounted) {
      navigator.pop();
    }
  }

  Future<void> _openGoalEditor(AtlasGoal goal) async {
    final regions =
        ref.read(atlasAllRegionsStreamProvider).value ?? const <AtlasRegion>[];
    if (regions.isEmpty || !mounted) {
      return;
    }
    await GoalEditorSheet.show(
      context,
      availableRegions: regions,
      existing: goal,
    );
  }

  Future<void> _moveMilestone(
    List<AtlasMilestone> milestones,
    int fromIndex,
    int toIndex,
  ) async {
    if (toIndex < 0 || toIndex >= milestones.length) {
      return;
    }
    final reordered = milestones.map((m) => m.id).toList();
    final id = reordered.removeAt(fromIndex);
    reordered.insert(toIndex, id);
    await ref
        .read(atlasRepositoryProvider)
        .reorderMilestones(widget.goalId, reordered);
  }

  String _formatTargetCountdown(String isoDate, LogicalDate today) {
    final target = LogicalDate.tryParse(isoDate);
    if (target == null) {
      return isoDate;
    }
    final diff = today.daysUntil(target);
    if (diff == 0) {
      return '$isoDate · Due today';
    }
    if (diff > 0) {
      return '$isoDate · ${diff}d remaining';
    }
    return '$isoDate · ${-diff}d past target';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final detailAsync = ref.watch(atlasGoalDetailProvider(widget.goalId));
    final driftEnabled = ref.watch(atlasDriftEnabledProvider);
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final today = LogicalDate.today(
      rolloverHour: rolloverHour,
      clock: ref.watch(atlasClockProvider),
    );

    if (detailAsync.hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Goal')),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(tokens.spaceLg),
            child: Text(
              'Unable to load goal: ${detailAsync.error}',
              style: tokens.bodySecondary,
            ),
          ),
        ),
      );
    }

    if (!detailAsync.hasValue) {
      return Scaffold(
        appBar: AppBar(title: const Text('Goal')),
        body: Center(
          child: CircularProgressIndicator(color: tokens.accent),
        ),
      );
    }

    final detail = detailAsync.requireValue;
    if (detail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Goal')),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(tokens.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Goal not found', style: tokens.sectionTitle),
                SizedBox(height: tokens.spaceSm),
                Text(
                  'This goal may have been removed.',
                  style: tokens.bodySecondary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final goal = detail.goal;
    final region = detail.region;
    final status = detail.status;
    final filteredActivity = detail.activity.where((item) {
      return switch (_activityFilter) {
        _ActivityFilter.all => true,
        _ActivityFilter.journal => item.sourceType == 'journal_day',
        _ActivityFilter.logs => item.sourceType == 'log_node',
        _ActivityFilter.tasks => item.sourceType == 'task',
      };
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(region.name),
        actions: [
          IconButton(
            tooltip: 'Edit Goal',
            onPressed: () => unawaited(_openGoalEditor(goal)),
            icon: Icon(Icons.edit_outlined, color: tokens.inkSecondary),
          ),
          PopupMenuButton<String>(
            tooltip: 'Goal options',
            onSelected: (action) {
              final repo = ref.read(atlasRepositoryProvider);
              switch (action) {
                case 'achieved':
                  unawaited(repo.setGoalStatus(goal.id, GoalStatus.achieved));
                case 'active':
                  unawaited(repo.setGoalStatus(goal.id, GoalStatus.active));
                case 'paused':
                  unawaited(repo.setGoalStatus(goal.id, GoalStatus.paused));
                case 'abandoned':
                  unawaited(repo.setGoalStatus(goal.id, GoalStatus.abandoned));
                case 'toggle_private':
                  unawaited(
                    repo.setGoalPrivate(goal.id, isPrivate: !goal.isPrivate),
                  );
                case 'delete':
                  unawaited(_confirmAndDeleteGoal(context, goal));
              }
            },
            itemBuilder: (context) => [
              if (status != GoalStatus.achieved)
                const PopupMenuItem<String>(
                  value: 'achieved',
                  child: Text('Mark Achieved'),
                ),
              if (status != GoalStatus.active)
                const PopupMenuItem<String>(
                  value: 'active',
                  child: Text('Resume (Active)'),
                ),
              if (status != GoalStatus.paused)
                const PopupMenuItem<String>(
                  value: 'paused',
                  child: Text('Pause Goal'),
                ),
              if (status != GoalStatus.abandoned)
                const PopupMenuItem<String>(
                  value: 'abandoned',
                  child: Text('Abandon Goal'),
                ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'toggle_private',
                child: Text(
                  goal.isPrivate ? 'Make Shareable (MCP)' : 'Mark Private / No-MCP',
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text('Delete Goal'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(tokens.spaceLg),
        children: [
          _buildHeaderCard(
            tokens: tokens,
            detail: detail,
            today: today,
            driftEnabled: driftEnabled,
          ),
          SizedBox(height: tokens.spaceMd),
          _buildProgressCard(tokens, detail),
          SizedBox(height: tokens.spaceXl),
          _buildMilestonesHeader(tokens, detail),
          SizedBox(height: tokens.spaceSm),
          if (detail.milestones.isEmpty)
            PaperCard(
              subtle: true,
              child: Text(
                'No milestones yet. Break this goal into clear checkpoints.',
                style: tokens.bodySecondary,
              ),
            )
          else
            for (var i = 0; i < detail.milestones.length; i++) ...[
              _MilestoneCard(
                milestone: detail.milestones[i],
                canMoveUp: i > 0,
                canMoveDown: i < detail.milestones.length - 1,
                onToggle: (completed) => unawaited(
                  ref.read(atlasRepositoryProvider).toggleMilestoneCompleted(
                        detail.milestones[i].id,
                        completed: completed,
                      ),
                ),
                onEdit: () => unawaited(
                  MilestoneEditorSheet.show(
                    context,
                    goalId: goal.id,
                    existing: detail.milestones[i],
                  ),
                ),
                onMoveUp: () =>
                    unawaited(_moveMilestone(detail.milestones, i, i - 1)),
                onMoveDown: () =>
                    unawaited(_moveMilestone(detail.milestones, i, i + 1)),
                onDelete: () => unawaited(
                  ref
                      .read(atlasRepositoryProvider)
                      .softDeleteMilestone(detail.milestones[i].id),
                ),
              ),
              if (i != detail.milestones.length - 1)
                SizedBox(height: tokens.spaceSm),
            ],
          SizedBox(height: tokens.spaceXl),
          Row(
            children: [
              Expanded(
                child: Text('Activity Timeline', style: tokens.sectionTitle),
              ),
              AtlasBadge(label: '${detail.activity.length}'),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            children: [
              for (final filter in _ActivityFilter.values)
                ChoiceChip(
                  label: Text(
                    switch (filter) {
                      _ActivityFilter.all => 'All',
                      _ActivityFilter.journal => 'Journal',
                      _ActivityFilter.logs => 'Logs',
                      _ActivityFilter.tasks => 'Tasks',
                    },
                  ),
                  selected: _activityFilter == filter,
                  onSelected: (_) => setState(() => _activityFilter = filter),
                ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          if (filteredActivity.isEmpty)
            PaperCard(
              subtle: true,
              child: Text(
                detail.activity.isEmpty
                    ? 'No linked activity yet. Mentions from journals, logs, '
                        'and tasks will collect here chronologically.'
                    : 'No items match the selected filter.',
                style: tokens.bodySecondary,
              ),
            )
          else
            for (var i = 0; i < filteredActivity.length; i++)
              _ActivityTimelineRow(
                item: filteredActivity[i],
                isLast: i == filteredActivity.length - 1,
                onTap: switch (filteredActivity[i].sourceType) {
                  'log_node' => () => unawaited(() async {
                        final node = await ref
                            .read(appDatabaseProvider)
                            .logNodeDao
                            .getLogNodeById(filteredActivity[i].sourceId);
                        if (node == null || !context.mounted) {
                          return;
                        }
                        await LogNodeEditorSheet.show(
                          context,
                          schemaId: node.schemaId,
                          existingNodeId: node.id,
                        );
                      }()),
                  'journal_day' => () {
                      ref
                          .read(journalDateSelectionProvider.notifier)
                          .selectIsoDate(filteredActivity[i].logicalDate);
                      ref
                          .read(selectedTabProvider.notifier)
                          .select(LifeOsTab.today);
                      Navigator.of(context).pop();
                    },
                  'task' => () => unawaited(
                        TaskEditorSheet.show(
                          context,
                          existingTaskId: filteredActivity[i].sourceId,
                        ),
                      ),
                  _ => null,
                },
              ),
          SizedBox(height: tokens.space2xl),
        ],
      ),
    );
  }

  Widget _buildHeaderCard({
    required LifeOsTokens tokens,
    required AtlasGoalDetailData detail,
    required LogicalDate today,
    required bool driftEnabled,
  }) {
    final goal = detail.goal;
    final region = detail.region;
    final status = detail.status;
    final drift = detail.drift;
    final achievedDate = goal.achievedAtUtc == null
        ? null
        : LogicalDate.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(goal.achievedAtUtc!),
          ).toIsoString();

    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            children: [
              AtlasBadge(
                label: region.name,
                icon: resolveAtlasIcon(region.iconKey),
              ),
              AtlasBadge(
                label: status.label,
                highlighted: status == GoalStatus.achieved,
                muted:
                    status == GoalStatus.paused || status == GoalStatus.abandoned,
              ),
              if (goal.isPrivate)
                const AtlasBadge(
                  label: 'Private · No-MCP',
                  icon: Icons.lock_outline,
                  muted: true,
                ),
              if (driftEnabled && drift != null && drift.isDrifting)
                AtlasBadge(
                  label: drift.label,
                  icon: Icons.schedule_outlined,
                  muted: true,
                ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Text(goal.title, style: tokens.displayTitle),
          if (goal.targetDate != null) ...[
            SizedBox(height: tokens.spaceSm),
            Row(
              children: [
                Icon(Icons.event_outlined, size: 16, color: tokens.inkSecondary),
                SizedBox(width: tokens.spaceXs),
                Text(
                  _formatTargetCountdown(goal.targetDate!, today),
                  style: tokens.mono,
                ),
              ],
            ),
          ],
          if (achievedDate != null) ...[
            SizedBox(height: tokens.spaceXs),
            Row(
              children: [
                Icon(Icons.verified_outlined, size: 16, color: tokens.accent),
                SizedBox(width: tokens.spaceXs),
                Text(
                  'Achieved $achievedDate',
                  style: tokens.caption.copyWith(color: tokens.accent),
                ),
              ],
            ),
          ],
          if (goal.descriptionMd.trim().isNotEmpty) ...[
            SizedBox(height: tokens.spaceMd),
            Text(goal.descriptionMd.trim(), style: tokens.body),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressCard(LifeOsTokens tokens, AtlasGoalDetailData detail) {
    final goal = detail.goal;
    final progress = detail.progress;
    final status = detail.status;
    final mutedBar =
        status == GoalStatus.paused || status == GoalStatus.abandoned;
    final effectiveManualSlider =
        (_manualSliderDraft ?? goal.manualProgressPct).clamp(0.0, 100.0);
    final rule = detail.parsedMetricRule;

    Future<void> setManual(double value) async {
      final clamped = value.clamp(0.0, 100.0);
      setState(() => _manualSliderDraft = clamped);
      try {
        await ref
            .read(atlasRepositoryProvider)
            .updateManualProgress(goal.id, clamped);
      } finally {
        if (mounted) {
          setState(() => _manualSliderDraft = null);
        }
      }
    }

    return PaperCard(
      subtle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AtlasBadge(label: progress.mode.label),
              const Spacer(),
              Text(
                '${progress.displayPercent}%',
                style: tokens.sectionTitle.copyWith(
                  color: mutedBar ? tokens.inkSecondary : tokens.accent,
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          AtlasProgressBar(
            fraction: progress.clampedFraction,
            muted: mutedBar,
            height: 8,
          ),
          SizedBox(height: tokens.spaceSm),
          Text(progress.primaryLabel, style: tokens.cardTitle),
          if (progress.secondaryLabel != null) ...[
            SizedBox(height: tokens.spaceXs),
            Text(progress.secondaryLabel!, style: tokens.caption),
          ],
          if (progress.mode == GoalProgressMode.manual) ...[
            SizedBox(height: tokens.spaceSm),
            Slider(
              value: effectiveManualSlider,
              min: 0,
              max: 100,
              divisions: 20,
              label: '${effectiveManualSlider.round()}%',
              onChanged: (value) => setState(() => _manualSliderDraft = value),
              onChangeEnd: (value) => unawaited(setManual(value)),
            ),
            Wrap(
              spacing: tokens.spaceSm,
              children: [
                OutlinedButton(
                  onPressed: () =>
                      unawaited(setManual(goal.manualProgressPct - 5)),
                  child: const Text('-5%'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      unawaited(setManual(goal.manualProgressPct + 5)),
                  child: const Text('+5%'),
                ),
                OutlinedButton(
                  onPressed: () => unawaited(setManual(100)),
                  child: const Text('100%'),
                ),
              ],
            ),
          ] else if (progress.mode == GoalProgressMode.logMetric) ...[
            SizedBox(height: tokens.spaceMd),
            if (rule != null)
              Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                children: [
                  AtlasBadge(
                    label:
                        '${rule.aggregation.dbValue}(${rule.fieldKey}) · ${detail.metricSchemaLabel ?? rule.schemaId}',
                  ),
                  if (rule.windowStart != null || rule.windowEnd != null)
                    AtlasBadge(
                      label:
                          '${rule.windowStart ?? '∞'} → ${rule.windowEnd ?? '∞'}',
                      muted: true,
                    ),
                  if (rule.onlyLinked)
                    const AtlasBadge(
                      label: 'Linked only',
                      icon: Icons.link,
                      muted: true,
                    ),
                ],
              ),
            SizedBox(height: tokens.spaceSm),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_openGoalEditor(goal)),
                icon: const Icon(Icons.tune_outlined, size: 18),
                label: const Text('Edit rule'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMilestonesHeader(
    LifeOsTokens tokens,
    AtlasGoalDetailData detail,
  ) {
    final completed =
        detail.milestones.where((m) => m.completedAtUtc != null).length;
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Milestones', style: tokens.sectionTitle),
              AtlasBadge(label: '$completed/${detail.milestones.length}'),
            ],
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        OutlinedButton.icon(
          onPressed: () => unawaited(
            MilestoneEditorSheet.show(context, goalId: detail.goal.id),
          ),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Milestone'),
        ),
      ],
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({
    required this.milestone,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onToggle,
    required this.onEdit,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
  });

  final AtlasMilestone milestone;
  final bool canMoveUp;
  final bool canMoveDown;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final done = milestone.completedAtUtc != null;

    return PaperCard(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceSm,
        vertical: tokens.spaceSm,
      ),
      onTap: onEdit,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: done,
            activeColor: tokens.accent,
            checkColor: tokens.accentOnColor,
            onChanged: (value) => onToggle(value ?? false),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: tokens.spaceSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.title,
                    style: done
                        ? tokens.cardTitle.copyWith(
                            color: tokens.inkMuted,
                            decoration: TextDecoration.lineThrough,
                          )
                        : tokens.cardTitle,
                  ),
                  if (milestone.description.trim().isNotEmpty) ...[
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      milestone.description.trim(),
                      style: tokens.bodySecondary,
                    ),
                  ],
                  if (milestone.targetDate != null) ...[
                    SizedBox(height: tokens.spaceXs),
                    Text(milestone.targetDate!, style: tokens.mono),
                  ],
                ],
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Milestone options',
            onSelected: (action) {
              switch (action) {
                case 'edit':
                  onEdit();
                case 'up':
                  onMoveUp();
                case 'down':
                  onMoveDown();
                case 'delete':
                  onDelete();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
              if (canMoveUp)
                const PopupMenuItem<String>(value: 'up', child: Text('Move up')),
              if (canMoveDown)
                const PopupMenuItem<String>(
                  value: 'down',
                  child: Text('Move down'),
                ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityTimelineRow extends StatelessWidget {
  const _ActivityTimelineRow({
    required this.item,
    required this.isLast,
    this.onTap,
  });

  final GoalActivityItem item;
  final bool isLast;
  final VoidCallback? onTap;

  String _sourceLabel(String type) {
    return switch (type) {
      'journal_day' => 'Journal',
      'log_node' => 'Log',
      'task' => 'Task',
      _ => type,
    };
  }

  String _linkKindLabel(String kind) {
    return switch (kind) {
      'inline_mention' => '@mention',
      'progress_tag' => 'Progress',
      _ => 'Linked',
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: tokens.spaceLg,
            child: Column(
              children: [
                SizedBox(height: tokens.spaceMd),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: item.linkKind == 'progress_tag'
                        ? tokens.accent
                        : tokens.inkSecondary,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: tokens.borderWidth,
                      color: tokens.hairline,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: tokens.spaceSm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : tokens.spaceSm),
              child: PaperCard(
                subtle: true,
                padding: EdgeInsets.all(tokens.spaceMd),
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: tokens.spaceSm,
                      runSpacing: tokens.spaceXs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AtlasBadge(label: _sourceLabel(item.sourceType)),
                        Text(item.logicalDate, style: tokens.mono),
                        AtlasBadge(
                          label: _linkKindLabel(item.linkKind),
                          muted: true,
                        ),
                        if (item.viaMilestoneTitle != null)
                          AtlasBadge(
                            label: 'via ${item.viaMilestoneTitle}',
                            muted: true,
                          ),
                        if (item.isPrivate)
                          Icon(
                            Icons.lock_outline,
                            size: 14,
                            color: tokens.inkMuted,
                          ),
                      ],
                    ),
                    SizedBox(height: tokens.spaceSm),
                    Text(item.title, style: tokens.cardTitle),
                    if (item.subtitle != null &&
                        item.subtitle!.trim().isNotEmpty) ...[
                      SizedBox(height: tokens.spaceXs / 2),
                      Text(item.subtitle!, style: tokens.caption),
                    ],
                    if (item.preview.isNotEmpty) ...[
                      SizedBox(height: tokens.spaceXs),
                      Text(
                        item.preview,
                        style: item.isEncrypted
                            ? tokens.caption
                            : tokens.bodySecondary,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
