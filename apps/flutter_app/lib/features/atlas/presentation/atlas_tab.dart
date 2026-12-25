import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/db/app_database.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/logical_date.dart';
import '../../timeline/presentation/life_timeline_view.dart';
import '../application/atlas_providers.dart';
import '../domain/atlas_icons.dart';
import '../domain/atlas_models.dart';
import 'goal_detail_page.dart';
import 'sheets/era_editor_sheet.dart';
import 'sheets/goal_editor_sheet.dart';
import 'sheets/region_editor_sheet.dart';
import 'widgets/atlas_progress_bar.dart';

/// Read-first Atlas workspace hosting Regions & Goals, Life Chapters, and the
/// zoomable Birth-to-Future Life Timeline. Management controls stay hidden
/// until the user toggles Edit mode in the top ribbon.
class AtlasTab extends ConsumerWidget {
  const AtlasTab({super.key});

  Future<void> _confirmDeleteRegion(
    BuildContext context,
    WidgetRef ref,
    AtlasRegionSummary summary,
  ) async {
    final tokens = context.tokens;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete region?'),
        content: Text(
          summary.totalGoalCount > 0
              ? 'Soft-deletes "${summary.region.name}" along with '
                  '${summary.totalGoalCount} '
                  '${summary.totalGoalCount == 1 ? 'goal' : 'goals'} and their '
                  'milestones.'
              : 'Soft-deletes "${summary.region.name}". Linked chapters keep '
                  'their dates without a region.',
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
    if (confirmed == true) {
      await ref
          .read(atlasRepositoryProvider)
          .softDeleteRegion(summary.region.id);
    }
  }

  List<AtlasRegion> _regionsForEra(
    List<AtlasRegion> activeRegions,
    List<AtlasRegion> allRegions,
    AtlasEra? era,
  ) {
    final base = activeRegions.isNotEmpty
        ? List<AtlasRegion>.from(activeRegions)
        : List<AtlasRegion>.from(allRegions);
    final linkedId = era?.regionId;
    if (linkedId != null && !base.any((r) => r.id == linkedId)) {
      for (final candidate in allRegions) {
        if (candidate.id == linkedId) {
          base.add(candidate);
          break;
        }
      }
    }
    return base;
  }

  Future<void> _moveRegion(
    WidgetRef ref,
    List<AtlasRegionSummary> allRegions,
    List<AtlasRegionSummary> visibleRegions,
    int fromIndex,
    int toIndex,
  ) async {
    if (toIndex < 0 || toIndex >= visibleRegions.length) {
      return;
    }
    final orderedIds = allRegions.map((s) => s.region.id).toList();
    final fromId = visibleRegions[fromIndex].region.id;
    final toId = visibleRegions[toIndex].region.id;
    final fullFromIndex = orderedIds.indexOf(fromId);
    final fullToIndex = orderedIds.indexOf(toId);
    if (fullFromIndex < 0 || fullToIndex < 0) {
      return;
    }
    final temp = orderedIds[fullFromIndex];
    orderedIds[fullFromIndex] = orderedIds[fullToIndex];
    orderedIds[fullToIndex] = temp;
    await ref.read(atlasRepositoryProvider).reorderRegions(orderedIds);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final subView = ref.watch(atlasSubViewProvider);
    final goalFilter = ref.watch(atlasGoalFilterProvider);
    final showArchived = ref.watch(atlasShowArchivedRegionsProvider);
    final driftEnabled = ref.watch(atlasDriftEnabledProvider);
    final isEditing = ref.watch(atlasEditModeProvider);
    final regionsAsync = ref.watch(atlasRegionsOverviewProvider);
    final erasAsync = ref.watch(atlasErasOverviewProvider);

    if (subView == AtlasSubView.timeline) {
      return const LifeTimelineView();
    }

    final allRegions = regionsAsync.value ?? const <AtlasRegionSummary>[];
    final activeRegions = allRegions
        .where((r) => !r.isArchived)
        .map((r) => r.region)
        .toList(growable: false);
    final allRegionEntities =
        allRegions.map((r) => r.region).toList(growable: false);

    return Column(
      children: [
        if (isEditing)
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spaceLg,
              tokens.spaceSm,
              tokens.spaceLg,
              tokens.spaceXs,
            ),
            child: Row(
              children: [
                FilledButton.icon(
                  key: const Key('atlas_edit_add_button'),
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () {
                    if (subView == AtlasSubView.regions) {
                      unawaited(RegionEditorSheet.show(context));
                    } else {
                      unawaited(
                        EraEditorSheet.show(
                          context,
                          availableRegions: _regionsForEra(
                            activeRegions,
                            allRegionEntities,
                            null,
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    subView == AtlasSubView.regions ? 'Region' : 'Chapter',
                  ),
                ),
                SizedBox(width: tokens.spaceSm),
                Expanded(
                  child: Text(
                    'Editing Atlas',
                    style: tokens.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () =>
                      ref.read(atlasEditModeProvider.notifier).setEditing(false),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        Expanded(
          child: subView == AtlasSubView.regions
              ? _buildRegionsBody(
                  context: context,
                  ref: ref,
                  tokens: tokens,
                  regionsAsync: regionsAsync,
                  allRegions: allRegions,
                  goalFilter: goalFilter,
                  showArchived: showArchived,
                  driftEnabled: driftEnabled,
                  isEditing: isEditing,
                )
              : _buildErasBody(
                  context: context,
                  ref: ref,
                  tokens: tokens,
                  erasAsync: erasAsync,
                  activeRegions: activeRegions,
                  allRegions: allRegionEntities,
                ),
        ),
      ],
    );
  }

  Widget _buildRegionsBody({
    required BuildContext context,
    required WidgetRef ref,
    required LifeOsTokens tokens,
    required AsyncValue<List<AtlasRegionSummary>> regionsAsync,
    required List<AtlasRegionSummary> allRegions,
    required AtlasGoalFilter goalFilter,
    required bool showArchived,
    required bool driftEnabled,
    required bool isEditing,
  }) {
    if (regionsAsync.hasError) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Text(
            'Unable to load Atlas: ${regionsAsync.error}',
            style: tokens.bodySecondary,
          ),
        ),
      );
    }

    if (!regionsAsync.hasValue) {
      return Center(
        child: CircularProgressIndicator(color: tokens.accent),
      );
    }

    final visibleRegions = showArchived
        ? allRegions
        : allRegions.where((r) => !r.isArchived).toList(growable: false);

    if (visibleRegions.isEmpty) {
      final hasArchivedOnly =
          allRegions.isNotEmpty && allRegions.every((r) => r.isArchived);
      return ListView(
        padding: EdgeInsets.all(tokens.spaceLg),
        children: [
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasArchivedOnly ? 'All regions archived' : 'Shape your Atlas',
                  style: tokens.sectionTitle,
                ),
                SizedBox(height: tokens.spaceSm),
                Text(
                  hasArchivedOnly
                      ? 'Toggle "Show archived" in Filter to restore a region, or create a new one.'
                      : 'Organize long-horizon goals under life regions like Health, '
                          'Craft, Relationships, and Growth.',
                  style: tokens.bodySecondary,
                ),
                SizedBox(height: tokens.spaceLg),
                Wrap(
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceSm,
                  children: [
                    FilledButton.icon(
                      onPressed: () => unawaited(RegionEditorSheet.show(context)),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Create Region'),
                    ),
                    if (!hasArchivedOnly)
                      OutlinedButton.icon(
                        onPressed: () => unawaited(
                          ref
                              .read(atlasRepositoryProvider)
                              .seedStarterRegions(),
                        ),
                        icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                        label: const Text('Add Starter Regions'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }

    final availableRegionEntities =
        allRegions.map((s) => s.region).toList(growable: false);

    return ListView.separated(
      key: const PageStorageKey<String>('atlas_regions_list'),
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceSm,
        tokens.spaceLg,
        tokens.space2xl,
      ),
      itemCount: visibleRegions.length,
      separatorBuilder: (context, index) => SizedBox(height: tokens.spaceMd),
      itemBuilder: (context, index) {
        final summary = visibleRegions[index];
        final filteredGoals = summary.goals.where((goalSummary) {
          return switch (goalFilter) {
            AtlasGoalFilter.all => true,
            AtlasGoalFilter.active => goalSummary.status == GoalStatus.active,
            AtlasGoalFilter.achieved =>
              goalSummary.status == GoalStatus.achieved,
            AtlasGoalFilter.paused => goalSummary.status == GoalStatus.paused ||
                goalSummary.status == GoalStatus.abandoned,
          };
        }).toList(growable: false);

        return _RegionCard(
          summary: summary,
          goals: filteredGoals,
          goalFilter: goalFilter,
          driftEnabled: driftEnabled,
          isEditing: isEditing,
          canMoveUp: index > 0,
          canMoveDown: index < visibleRegions.length - 1,
          onAddGoal: () => unawaited(
            GoalEditorSheet.show(
              context,
              availableRegions: availableRegionEntities,
              initialRegionId: summary.region.id,
            ),
          ),
          onEditRegion: () => unawaited(
            RegionEditorSheet.show(context, existing: summary.region),
          ),
          onMoveUp: () => unawaited(
            _moveRegion(ref, allRegions, visibleRegions, index, index - 1),
          ),
          onMoveDown: () => unawaited(
            _moveRegion(ref, allRegions, visibleRegions, index, index + 1),
          ),
          onToggleArchive: () => unawaited(
            ref.read(atlasRepositoryProvider).setRegionArchived(
                  summary.region.id,
                  archived: !summary.isArchived,
                ),
          ),
          onDeleteRegion: () =>
              unawaited(_confirmDeleteRegion(context, ref, summary)),
        );
      },
    );
  }

  Widget _buildErasBody({
    required BuildContext context,
    required WidgetRef ref,
    required LifeOsTokens tokens,
    required AsyncValue<List<AtlasEraSummary>> erasAsync,
    required List<AtlasRegion> activeRegions,
    required List<AtlasRegion> allRegions,
  }) {
    if (erasAsync.hasError) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spaceLg),
          child: Text(
            'Unable to load chapters: ${erasAsync.error}',
            style: tokens.bodySecondary,
          ),
        ),
      );
    }

    if (!erasAsync.hasValue) {
      return Center(
        child: CircularProgressIndicator(color: tokens.accent),
      );
    }

    final eras = erasAsync.requireValue;
    if (eras.isEmpty) {
      return ListView(
        padding: EdgeInsets.all(tokens.spaceLg),
        children: [
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No life chapters yet', style: tokens.sectionTitle),
                SizedBox(height: tokens.spaceSm),
                Text(
                  'Capture broad eras like school years, career chapters, or '
                  'cities you lived in to frame your timeline.',
                  style: tokens.bodySecondary,
                ),
                SizedBox(height: tokens.spaceLg),
                FilledButton.icon(
                  onPressed: () => unawaited(
                    EraEditorSheet.show(
                      context,
                      availableRegions: _regionsForEra(
                        activeRegions,
                        allRegions,
                        null,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Life Chapter'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final today = LogicalDate.today(
      rolloverHour: rolloverHour,
      clock: ref.watch(atlasClockProvider),
    );

    return ListView.separated(
      key: const PageStorageKey<String>('atlas_eras_list'),
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceSm,
        tokens.spaceLg,
        tokens.space2xl,
      ),
      itemCount: eras.length,
      separatorBuilder: (context, index) => SizedBox(height: tokens.spaceMd),
      itemBuilder: (context, index) {
        final summary = eras[index];
        return _EraCard(
          summary: summary,
          today: today,
          onTap: () => unawaited(
            EraEditorSheet.show(
              context,
              existing: summary.era,
              availableRegions: _regionsForEra(
                activeRegions,
                allRegions,
                summary.era,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RegionCard extends StatelessWidget {
  const _RegionCard({
    required this.summary,
    required this.goals,
    required this.goalFilter,
    required this.driftEnabled,
    required this.isEditing,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onAddGoal,
    required this.onEditRegion,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onToggleArchive,
    required this.onDeleteRegion,
  });

  final AtlasRegionSummary summary;
  final List<AtlasGoalSummary> goals;
  final AtlasGoalFilter goalFilter;
  final bool driftEnabled;
  final bool isEditing;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onAddGoal;
  final VoidCallback onEditRegion;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onToggleArchive;
  final VoidCallback onDeleteRegion;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final region = summary.region;
    final iconColor = resolveRegionAccentColor(region.accentToken, tokens);

    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(tokens.spaceSm),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: BorderRadius.circular(tokens.radiusSm),
                  border: Border.all(
                    color: tokens.hairline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Icon(
                  resolveAtlasIcon(region.iconKey),
                  color: iconColor,
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: tokens.spaceSm,
                      runSpacing: tokens.spaceXs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(region.name, style: tokens.sectionTitle),
                        if (summary.isArchived)
                          const AtlasBadge(label: 'Archived', muted: true),
                      ],
                    ),
                    if (region.description.trim().isNotEmpty) ...[
                      SizedBox(height: tokens.spaceXs / 2),
                      Text(region.description, style: tokens.bodySecondary),
                    ],
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      '${summary.activeGoalCount} active · '
                      '${summary.achievedGoalCount} achieved',
                      style: tokens.caption,
                    ),
                  ],
                ),
              ),
              if (isEditing)
                PopupMenuButton<String>(
                  tooltip: 'Region options',
                  onSelected: (action) {
                    switch (action) {
                      case 'add_goal':
                        onAddGoal();
                      case 'edit':
                        onEditRegion();
                      case 'up':
                        onMoveUp();
                      case 'down':
                        onMoveDown();
                      case 'archive':
                        onToggleArchive();
                      case 'delete':
                        onDeleteRegion();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'add_goal',
                      child: Text('Add goal'),
                    ),
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Text('Edit region'),
                    ),
                    if (canMoveUp)
                      const PopupMenuItem<String>(
                        value: 'up',
                        child: Text('Move up'),
                      ),
                    if (canMoveDown)
                      const PopupMenuItem<String>(
                        value: 'down',
                        child: Text('Move down'),
                      ),
                    PopupMenuItem<String>(
                      value: 'archive',
                      child: Text(summary.isArchived ? 'Restore' : 'Archive'),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Text('Delete region'),
                    ),
                  ],
                ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          if (goals.isEmpty)
            Text(
              goalFilter == AtlasGoalFilter.all
                  ? 'No goals in this region yet.'
                  : 'No goals match the selected filter.',
              style: tokens.caption,
            )
          else
            for (var i = 0; i < goals.length; i++) ...[
              _GoalTile(
                summary: goals[i],
                driftEnabled: driftEnabled,
                onTap: () => unawaited(
                  GoalDetailPage.push(context, goalId: goals[i].goal.id),
                ),
              ),
              if (i != goals.length - 1) SizedBox(height: tokens.spaceSm),
            ],
          if (isEditing) ...[
            SizedBox(height: tokens.spaceSm),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddGoal,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add goal'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.summary,
    required this.driftEnabled,
    required this.onTap,
  });

  final AtlasGoalSummary summary;
  final bool driftEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final goal = summary.goal;
    final progress = summary.progress;
    final status = summary.status;
    final drift = summary.drift;
    final muted = status == GoalStatus.paused || status == GoalStatus.abandoned;

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(goal.title, style: tokens.cardTitle),
              ),
              SizedBox(width: tokens.spaceSm),
              Text(
                '${progress.displayPercent}%',
                style: tokens.label.copyWith(
                  color: muted ? tokens.inkMuted : tokens.inkPrimary,
                ),
              ),
              SizedBox(width: tokens.spaceXs),
              Icon(Icons.chevron_right, size: 18, color: tokens.inkMuted),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          AtlasProgressBar(
            fraction: progress.clampedFraction,
            muted: muted,
          ),
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(progress.primaryLabel, style: tokens.caption),
              if (status != GoalStatus.active)
                AtlasBadge(
                  label: status.label,
                  highlighted: status == GoalStatus.achieved,
                  muted: muted,
                ),
              if (goal.isPrivate)
                const AtlasBadge(
                  label: 'Private',
                  icon: Icons.lock_outline,
                  muted: true,
                ),
              if (driftEnabled && drift != null && drift.isDrifting)
                AtlasBadge(
                  label: drift.label,
                  icon: Icons.schedule_outlined,
                  muted: true,
                ),
              if (goal.targetDate != null)
                Text(goal.targetDate!, style: tokens.mono),
            ],
          ),
        ],
      ),
    );
  }
}

class _EraCard extends StatelessWidget {
  const _EraCard({
    required this.summary,
    required this.today,
    required this.onTap,
  });

  final AtlasEraSummary summary;
  final LogicalDate today;
  final VoidCallback onTap;

  String _formatDuration() {
    final start = LogicalDate.tryParse(summary.era.startDate);
    if (start == null) {
      return '';
    }
    final end = summary.isOngoing
        ? today
        : (LogicalDate.tryParse(summary.era.endDate!) ?? today);
    final days = start.daysUntil(end);
    if (days < 0) {
      return 'Starts in ${-days}d';
    }
    if (days < 30) {
      return '${days}d';
    }
    final months = days ~/ 30;
    if (months < 12) {
      return '$months mo';
    }
    final years = days ~/ 365;
    final remMonths = (days % 365) ~/ 30;
    return remMonths == 0 ? '$years yr' : '$years yr $remMonths mo';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final era = summary.era;
    final region = summary.region;
    final duration = _formatDuration();
    final dateRange =
        summary.isOngoing ? '${era.startDate} → Present' : '${era.startDate} → ${era.endDate}';

    return PaperCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (summary.isOngoing)
                const AtlasBadge(label: 'Ongoing', highlighted: true),
              Text(dateRange, style: tokens.mono),
              if (duration.isNotEmpty)
                AtlasBadge(label: duration, muted: true),
              if (region != null)
                AtlasBadge(
                  label: region.name,
                  icon: resolveAtlasIcon(region.iconKey),
                ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Text(era.title, style: tokens.sectionTitle),
          if (era.subtitle.trim().isNotEmpty) ...[
            SizedBox(height: tokens.spaceXs / 2),
            Text(era.subtitle.trim(), style: tokens.bodySecondary),
          ],
          if (era.notesMd.trim().isNotEmpty) ...[
            SizedBox(height: tokens.spaceSm),
            Text(
              era.notesMd.trim(),
              style: tokens.caption,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

/// Modal filter sheet for `Atlas → Goals` launched from the top ribbon Filter
/// icon. Controls goal status filtering and archived region visibility.
class AtlasFilterSheet extends ConsumerWidget {
  const AtlasFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const AtlasFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final goalFilter = ref.watch(atlasGoalFilterProvider);
    final showArchived = ref.watch(atlasShowArchivedRegionsProvider);
    final hasCustomFilter = goalFilter != AtlasGoalFilter.all || showArchived;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AtlasSheetHandle(),
          SizedBox(height: tokens.spaceLg),
          Row(
            children: [
              Expanded(
                child: Text('Filter Atlas', style: tokens.sectionTitle),
              ),
              if (hasCustomFilter)
                TextButton(
                  onPressed: () {
                    ref
                        .read(atlasGoalFilterProvider.notifier)
                        .select(AtlasGoalFilter.all);
                    ref
                        .read(atlasShowArchivedRegionsProvider.notifier)
                        .setShowArchived(false);
                  },
                  child: const Text('Reset'),
                ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Text('Goal status', style: tokens.label),
          SizedBox(height: tokens.spaceXs),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            children: [
              for (final filter in AtlasGoalFilter.values)
                ChoiceChip(
                  label: Text(
                    switch (filter) {
                      AtlasGoalFilter.all => 'All',
                      AtlasGoalFilter.active => 'Active',
                      AtlasGoalFilter.achieved => 'Achieved',
                      AtlasGoalFilter.paused => 'Paused',
                    },
                  ),
                  selected: goalFilter == filter,
                  onSelected: (_) => ref
                      .read(atlasGoalFilterProvider.notifier)
                      .select(filter),
                ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          PaperCard(
            subtle: true,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Show archived regions', style: tokens.cardTitle),
              subtitle: Text(
                'Display archived life regions so you can review or restore them.',
                style: tokens.caption,
              ),
              value: showArchived,
              onChanged: (value) => ref
                  .read(atlasShowArchivedRegionsProvider.notifier)
                  .setShowArchived(value),
            ),
          ),
        ],
      ),
    );
  }
}
