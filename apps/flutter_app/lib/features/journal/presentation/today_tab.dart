import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/db/app_database.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/age_calculator.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../atlas/presentation/goal_detail_page.dart';
import '../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../../log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../log_nodes/presentation/widgets/log_node_card.dart';
import '../../plan/application/plan_providers.dart';
import '../../plan/domain/task_models.dart';
import '../../plan/presentation/sheets/task_editor_sheet.dart';
import '../application/journal_providers.dart';
import '../domain/journal_date_formatter.dart';
import '../domain/journal_models.dart';
import 'sheets/journal_date_navigator_sheet.dart';
import 'widgets/journal_editor_card.dart';
import 'widgets/on_this_day_card.dart';

/// Unified item rendered chronologically in Today's calm single-day activity
/// list (appointments, tasks, milestones, and logs for the selected date only).
sealed class _TodayActivityItem {
  const _TodayActivityItem({required this.sortKey, required this.tieBreaker});

  final int sortKey;
  final String tieBreaker;
}

class _LogActivityItem extends _TodayActivityItem {
  const _LogActivityItem({
    required this.view,
    required super.sortKey,
    required super.tieBreaker,
  });

  final LogNodeEntryView view;
}

class _TaskActivityItem extends _TodayActivityItem {
  const _TaskActivityItem({
    required this.taskView,
    required super.sortKey,
    required super.tieBreaker,
  });

  final TaskView taskView;
}

class _MilestoneActivityItem extends _TodayActivityItem {
  const _MilestoneActivityItem({
    required this.milestone,
    required this.goal,
    required super.sortKey,
    required super.tieBreaker,
  });

  final AtlasMilestone milestone;
  final AtlasGoal? goal;
}

/// Calm two-part `Today` page:
/// 1. Compact date header + Markdown Daily Journal editor front-and-center.
/// 2. One unified chronological activity list containing only the selected
///    day's appointments, tasks, milestones, and logs.
///
/// Horizontal swiping on the page body steps between days whenever the journal
/// text editor does not hold active edit focus.
class TodayTab extends ConsumerStatefulWidget {
  const TodayTab({super.key});

  @override
  ConsumerState<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends ConsumerState<TodayTab> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _selectDate(LogicalDate date, {bool scrollToTop = false}) {
    ref.read(journalDateSelectionProvider.notifier).selectDate(date);
    if (scrollToTop && _scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        ),
      );
    }
  }

  Future<void> _openDateNavigator(LogicalDate selectedDate) async {
    final picked = await JournalDateNavigatorSheet.show(
      context,
      initialDate: selectedDate,
    );
    if (picked != null && mounted) {
      _selectDate(picked, scrollToTop: true);
    }
  }

  void _handleBodyHorizontalSwipe(DragEndDetails details) {
    final focusedWidget = FocusManager.instance.primaryFocus?.context?.widget;
    if (focusedWidget is EditableText) {
      return;
    }
    final velocity = details.primaryVelocity ?? 0;
    if (velocity < -250) {
      ref.read(journalDateSelectionProvider.notifier).stepDays(1);
    } else if (velocity > 250) {
      ref.read(journalDateSelectionProvider.notifier).stepDays(-1);
    }
  }

  List<_TodayActivityItem> _buildUnifiedDayActivity({
    required List<LogNodeEntryView> dayLogs,
    required List<TaskView> dayTasks,
    required List<({AtlasMilestone milestone, AtlasGoal? goal})> dayMilestones,
  }) {
    final items = <_TodayActivityItem>[];
    const undatedBase = 0;

    for (final taskView in dayTasks) {
      final dueTime = taskView.task.dueTimeUtc;
      items.add(
        _TaskActivityItem(
          taskView: taskView,
          sortKey: dueTime ?? undatedBase,
          tieBreaker: '${taskView.status == TaskStatus.done ? '2' : '0'}_'
              '${taskView.task.title.toLowerCase()}_${taskView.task.id}',
        ),
      );
    }

    for (final entry in dayMilestones) {
      final completedAt = entry.milestone.completedAtUtc;
      items.add(
        _MilestoneActivityItem(
          milestone: entry.milestone,
          goal: entry.goal,
          sortKey: completedAt ?? undatedBase,
          tieBreaker: '1_${entry.milestone.title.toLowerCase()}_${entry.milestone.id}',
        ),
      );
    }

    for (final view in dayLogs) {
      items.add(
        _LogActivityItem(
          view: view,
          sortKey: view.node.occurredAtUtc,
          tieBreaker: '3_${view.node.id}',
        ),
      );
    }

    items.sort((a, b) {
      final cmp = a.sortKey.compareTo(b.sortKey);
      if (cmp != 0) {
        return cmp;
      }
      return a.tieBreaker.compareTo(b.tieBreaker);
    });
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final clock = ref.watch(atlasClockProvider);
    final today = LogicalDate.today(rolloverHour: rolloverHour, clock: clock);
    final selectedDate = ref.watch(activeJournalDateProvider);
    final selectedIso = selectedDate.toIsoString();
    final isViewingToday = ref.watch(isViewingTodayJournalProvider);

    final profileName = ref.watch(profileNameProvider);
    final profileBirthdateRaw = ref.watch(profileBirthdateProvider);
    final birthDate = profileBirthdateRaw == null
        ? null
        : LogicalDate.tryParse(profileBirthdateRaw);
    final ageSummary = birthDate == null
        ? null
        : AgeCalculator.calculate(
            birthDate: birthDate,
            targetDate: selectedDate,
          ).formatShort();

    final activeEras = ref.watch(dayActiveErasProvider(selectedIso));
    final subtitleParts = <String>[
      if (profileName != null && profileName.isNotEmpty) profileName,
      ?ageSummary,
      for (final era in activeEras)
        if (era.title.trim().isNotEmpty) era.title.trim(),
    ];
    final subtitleLine = subtitleParts.isEmpty ? null : subtitleParts.join(' · ');

    final isBirthday = birthDate != null &&
        JournalDateFormatter.isBirthday(selectedDate, birthDate);
    final isBirthDayExact = birthDate != null && selectedDate == birthDate;
    final relativeLabel = isViewingToday
        ? null
        : JournalDateFormatter.formatRelativeDayLabel(
            date: selectedDate,
            today: today,
            birthDate: birthDate,
          );

    final journalDay = ref.watch(journalDayStreamProvider(selectedIso)).value;
    final conflicts =
        ref.watch(journalConflictsStreamProvider(selectedIso)).value ??
            const <JournalConflict>[];
    final mentionContext = ref.watch(journalMentionContextProvider);
    final dayTasks = ref.watch(dayPlanTaskViewsProvider(selectedIso));
    final dayMilestones = ref.watch(dayMilestonesProvider(selectedIso));
    final dayLogs = ref.watch(dayLogNodeViewsProvider(selectedIso)).value ??
        const <LogNodeEntryView>[];

    final unifiedActivity = _buildUnifiedDayActivity(
      dayLogs: dayLogs,
      dayTasks: dayTasks,
      dayMilestones: dayMilestones,
    );

    final onThisDayEnabled = ref.watch(onThisDayEnabledProvider);
    final onThisDayGroups = onThisDayEnabled
        ? (ref.watch(onThisDayGroupsProvider(selectedIso)).value ??
            const <OnThisDayYearGroup>[])
        : const <OnThisDayYearGroup>[];
    final overdueMaintenance = isViewingToday
        ? ref.watch(maintenanceOverdueTaskViewsProvider)
        : const <TaskView>[];
    final soonMaintenance = isViewingToday
        ? ref.watch(maintenanceSoonTaskViewsProvider)
        : const <TaskView>[];

    return GestureDetector(
      key: const Key('today_swipe_area'),
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: _handleBodyHorizontalSwipe,
      child: ListView(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceSm,
          tokens.spaceLg,
          tokens.space2xl,
        ),
        children: [
          _buildDateHeader(
            tokens: tokens,
            selectedDate: selectedDate,
            isViewingToday: isViewingToday,
            relativeLabel: relativeLabel,
            subtitleLine: subtitleLine,
            isBirthday: isBirthday,
            isBirthDayExact: isBirthDayExact,
          ),
          SizedBox(height: tokens.spaceMd),
          JournalEditorCard(
            logicalDate: selectedIso,
            existingDay: journalDay,
            conflicts: conflicts,
            mentionContext: mentionContext,
          ),
          if (unifiedActivity.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            for (var i = 0; i < unifiedActivity.length; i++) ...[
              _buildActivityItem(tokens, unifiedActivity[i]),
              if (i != unifiedActivity.length - 1)
                SizedBox(height: tokens.spaceSm),
            ],
          ],
          if (isViewingToday &&
              (overdueMaintenance.isNotEmpty ||
                  soonMaintenance.isNotEmpty)) ...[
            SizedBox(height: tokens.spaceLg),
            _TodayMaintenanceCard(
              overdue: overdueMaintenance,
              soon: soonMaintenance,
            ),
          ],
          if (onThisDayEnabled && onThisDayGroups.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            OnThisDayCard(
              groups: onThisDayGroups,
              onSelectDate: (iso) {
                final parsed = LogicalDate.tryParse(iso);
                if (parsed != null) {
                  _selectDate(parsed, scrollToTop: true);
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateHeader({
    required LifeOsTokens tokens,
    required LogicalDate selectedDate,
    required bool isViewingToday,
    required String? relativeLabel,
    required String? subtitleLine,
    required bool isBirthday,
    required bool isBirthDayExact,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous day',
              visualDensity: VisualDensity.compact,
              onPressed: () =>
                  ref.read(journalDateSelectionProvider.notifier).stepDays(-1),
              icon: Icon(Icons.chevron_left, color: tokens.inkSecondary),
            ),
            Expanded(
              child: Material(
                color: tokens.surfaceSubtle,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(tokens.radiusMd),
                  side: BorderSide(
                    color: tokens.hairline,
                    width: tokens.borderWidth,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('journal_date_navigator_button'),
                  onTap: () => unawaited(_openDateNavigator(selectedDate)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spaceMd,
                      vertical: tokens.spaceSm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: tokens.spaceSm,
                            runSpacing: tokens.spaceXs / 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                JournalDateFormatter.formatFullDate(selectedDate),
                                style: tokens.cardTitle,
                              ),
                              if (isBirthDayExact)
                                const AtlasBadge(
                                  label: 'Birth Day',
                                  icon: Icons.auto_awesome_outlined,
                                  highlighted: true,
                                )
                              else if (isBirthday)
                                const AtlasBadge(
                                  label: 'Birthday',
                                  icon: Icons.cake_outlined,
                                  highlighted: true,
                                )
                              else if (relativeLabel != null)
                                AtlasBadge(
                                  label: relativeLabel,
                                  muted: true,
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                          color: tokens.inkSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next day',
              visualDensity: VisualDensity.compact,
              onPressed: () =>
                  ref.read(journalDateSelectionProvider.notifier).stepDays(1),
              icon: Icon(Icons.chevron_right, color: tokens.inkSecondary),
            ),
          ],
        ),
        if (subtitleLine != null || !isViewingToday) ...[
          SizedBox(height: tokens.spaceXs),
          Row(
            children: [
              if (subtitleLine != null)
                Expanded(
                  child: Text(
                    subtitleLine,
                    style: tokens.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                const Spacer(),
              if (!isViewingToday)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                  ),
                  onPressed: () =>
                      ref.read(journalDateSelectionProvider.notifier).goToToday(),
                  icon: const Icon(Icons.today_outlined, size: 15),
                  label: const Text('Return to Today'),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildActivityItem(LifeOsTokens tokens, _TodayActivityItem item) {
    return switch (item) {
      _LogActivityItem(:final view) => LogNodeCard(
          view: view,
          onTap: () => unawaited(
            LogNodeEditorSheet.show(
              context,
              schemaId: view.node.schemaId,
              existingNodeId: view.node.id,
            ),
          ),
          onComplete: view.nodeKind == LogNodeKind.appointment &&
                  view.status == LogNodeStatus.scheduled
              ? () => unawaited(
                    ref.read(logNodeRepositoryProvider).setLogNodeStatus(
                          view.node.id,
                          LogNodeStatus.completed,
                        ),
                  )
              : null,
        ),
      _TaskActivityItem(:final taskView) => PaperCard(
          subtle: true,
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spaceMd,
            vertical: tokens.spaceSm,
          ),
          onTap: () => unawaited(
            TaskEditorSheet.show(
              context,
              existingTaskId: taskView.task.id,
            ),
          ),
          child: Row(
            children: [
              Tooltip(
                message: taskView.status == TaskStatus.done
                    ? 'Reopen task'
                    : 'Complete task',
                child: InkResponse(
                  key: Key('today_task_checkbox_${taskView.task.id}'),
                  radius: 18,
                  onTap: () => unawaited(
                    ref.read(planRepositoryProvider).toggleTaskCompleted(
                          taskView.task.id,
                          completed: taskView.status != TaskStatus.done,
                        ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(right: tokens.spaceSm),
                    child: Icon(
                      taskView.status == TaskStatus.done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: taskView.status == TaskStatus.done
                          ? tokens.accent
                          : tokens.inkMuted,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      taskView.task.title,
                      style: taskView.status == TaskStatus.done
                          ? tokens.body.copyWith(
                              color: tokens.inkMuted,
                              decoration: TextDecoration.lineThrough,
                            )
                          : tokens.body,
                    ),
                  ],
                ),
              ),
              if (taskView.kind == TaskKind.maintenance) ...[
                SizedBox(width: tokens.spaceXs),
                const AtlasBadge(label: 'Maintenance', muted: true),
              ] else if (taskView.isOverdue) ...[
                SizedBox(width: tokens.spaceXs),
                AtlasBadge(
                  label: taskView.overdueDays > 0
                      ? 'Overdue · ${taskView.overdueDays}d'
                      : 'Overdue',
                  highlighted: true,
                ),
              ] else ...[
                SizedBox(width: tokens.spaceXs),
                const AtlasBadge(label: 'Task', muted: true),
              ],
            ],
          ),
        ),
      _MilestoneActivityItem(:final milestone, :final goal) => PaperCard(
          subtle: true,
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spaceMd,
            vertical: tokens.spaceSm,
          ),
          onTap: () => unawaited(
            GoalDetailPage.push(context, goalId: milestone.goalId),
          ),
          child: Row(
            children: [
              Icon(
                milestone.completedAtUtc != null
                    ? Icons.flag
                    : Icons.flag_outlined,
                size: 18,
                color: milestone.completedAtUtc != null
                    ? tokens.accent
                    : tokens.inkSecondary,
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(milestone.title, style: tokens.body),
                    if (goal != null) Text(goal.title, style: tokens.caption),
                  ],
                ),
              ),
              const AtlasBadge(label: 'Milestone', muted: true),
              SizedBox(width: tokens.spaceXs),
              Icon(Icons.chevron_right, size: 16, color: tokens.inkMuted),
            ],
          ),
        ),
    };
  }
}

/// Discreet collapsible card shown on Today (collapsed by default) only when
/// one or more Maintenance timers are Overdue or in their To-Do Soon window.
class _TodayMaintenanceCard extends ConsumerStatefulWidget {
  const _TodayMaintenanceCard({
    required this.overdue,
    required this.soon,
  });

  final List<TaskView> overdue;
  final List<TaskView> soon;

  @override
  ConsumerState<_TodayMaintenanceCard> createState() =>
      _TodayMaintenanceCardState();
}

class _TodayMaintenanceCardState extends ConsumerState<_TodayMaintenanceCard> {
  bool _expanded = false;

  Future<void> _completeItem(TaskView view) async {
    final repo = ref.read(planRepositoryProvider);
    final spawned = await repo.toggleTaskCompleted(
      view.task.id,
      completed: true,
    );
    if (!mounted || spawned == null) {
      return;
    }
    final intervalDays = view.maintenance?.intervalDays ??
        view.task.maintenanceIntervalDays ??
        30;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Reset "${view.task.title}" · next up in ${intervalDays}d',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => unawaited(
              repo.undoSpawnedCompletion(
                completedTaskId: view.task.id,
                spawnedTaskId: spawned.id,
              ),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final items = [...widget.overdue, ...widget.soon];

    return PaperCard(
      key: const Key('today_maintenance_card'),
      subtle: true,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const Key('today_maintenance_toggle'),
            borderRadius: BorderRadius.circular(tokens.radiusSm),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.spaceXs / 2),
              child: Row(
                children: [
                  Icon(
                    Icons.timelapse_outlined,
                    size: 16,
                    color: tokens.inkMuted,
                  ),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: Text('Maintenance', style: tokens.label),
                  ),
                  if (widget.overdue.isNotEmpty) ...[
                    AtlasBadge(
                      label: '${widget.overdue.length} overdue',
                      highlighted: true,
                    ),
                    SizedBox(width: tokens.spaceXs),
                  ],
                  if (widget.soon.isNotEmpty) ...[
                    AtlasBadge(
                      label: '${widget.soon.length} soon',
                      muted: true,
                    ),
                    SizedBox(width: tokens.spaceXs),
                  ],
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: tokens.inkMuted,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            SizedBox(height: tokens.spaceXs),
            Divider(height: 1, color: tokens.hairline),
            for (final view in items) ...[
              InkWell(
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                onTap: () => unawaited(
                  TaskEditorSheet.show(context, existingTaskId: view.task.id),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
                  child: Row(
                    children: [
                      Tooltip(
                        message: 'Mark done & reset timer',
                        child: InkResponse(
                          key: Key('today_maintenance_checkbox_${view.task.id}'),
                          radius: 18,
                          onTap: () => unawaited(_completeItem(view)),
                          child: Padding(
                            padding: EdgeInsets.only(right: tokens.spaceSm),
                            child: Icon(
                              Icons.radio_button_unchecked,
                              size: 18,
                              color: view.isOverdue
                                  ? tokens.accent
                                  : tokens.inkMuted,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          view.task.title,
                          style: tokens.bodySecondary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (view.maintenance != null) ...[
                        SizedBox(width: tokens.spaceXs),
                        AtlasBadge(
                          label: view.maintenance!.statusBadgeLabel,
                          highlighted: view.isOverdue,
                          muted: !view.isOverdue,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                ),
                onPressed: () {
                  ref
                      .read(planTaskFilterProvider.notifier)
                      .select(PlanTaskFilter.maintenance);
                  ref
                      .read(planSubViewProvider.notifier)
                      .select(PlanSubView.tasks);
                  ref
                      .read(selectedTabProvider.notifier)
                      .select(LifeOsTab.plan);
                },
                child: const Text('All timers'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
