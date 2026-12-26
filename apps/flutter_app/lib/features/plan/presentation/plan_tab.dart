import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/db/app_database.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../atlas/presentation/goal_detail_page.dart';
import '../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../journal/application/journal_providers.dart';
import '../../journal/domain/journal_date_formatter.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../../log_nodes/presentation/sheets/log_node_editor_sheet.dart';
import '../../log_nodes/presentation/widgets/log_node_card.dart';
import '../application/plan_providers.dart';
import '../domain/task_models.dart';
import 'sheets/media_store_photo_sheet.dart';
import 'sheets/task_editor_sheet.dart';
import 'widgets/task_card.dart';

/// `Plan` tab combining the native Month/Week/Agenda Calendar (appointments,
/// milestones, tasks, and zero-storage photo deep-links) with the clean
/// Inbox / Today / Upcoming / By Goal Task workspace.
class PlanTab extends ConsumerStatefulWidget {
  const PlanTab({super.key});

  @override
  ConsumerState<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends ConsumerState<PlanTab> {
  static const List<String> _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final TextEditingController _anytimeQuickAddController =
      TextEditingController();
  ({int year, int month})? _displayedMonthOverride;

  @override
  void dispose() {
    _anytimeQuickAddController.dispose();
    super.dispose();
  }

  ({int year, int month}) _activeMonth(LogicalDate selectedDate) {
    return _displayedMonthOverride ??
        (year: selectedDate.year, month: selectedDate.month);
  }

  void _shiftMonth(LogicalDate selectedDate, int delta) {
    final current = _activeMonth(selectedDate);
    final total = current.year * 12 + (current.month - 1) + delta;
    setState(() {
      _displayedMonthOverride = (year: total ~/ 12, month: (total % 12) + 1);
    });
  }

  void _selectDate(LogicalDate date) {
    ref.read(planCalendarSelectedDateProvider.notifier).selectDate(date);
    setState(() {
      _displayedMonthOverride = (year: date.year, month: date.month);
    });
  }

  Future<void> _submitAnytimeQuickAdd() async {
    final title = _anytimeQuickAddController.text.trim();
    if (title.isEmpty) {
      return;
    }
    _anytimeQuickAddController.clear();
    await ref.read(planRepositoryProvider).createTask(
          title: title,
          kind: TaskKind.anytime,
        );
  }

  void _openJournalForDate(String isoDate) {
    ref.read(journalDateSelectionProvider.notifier).selectIsoDate(isoDate);
    ref.read(selectedTabProvider.notifier).select(LifeOsTab.today);
  }

  Future<void> _confirmDeleteTask(String taskId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text(
          'This removes the task and cancels any active reminder.',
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
      await ref.read(planRepositoryProvider).softDeleteTask(taskId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final subView = ref.watch(planSubViewProvider);
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final clock = ref.watch(atlasClockProvider);
    final today = LogicalDate.today(rolloverHour: rolloverHour, clock: clock);
    final selectedDate = ref.watch(activePlanCalendarDateProvider);

    return ListView(
      key: ValueKey<PlanSubView>(subView),
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceSm,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      children: [
        if (subView == PlanSubView.calendar)
          ..._buildCalendarSection(
            tokens: tokens,
            today: today,
            selectedDate: selectedDate,
          )
        else
          ..._buildTasksSection(
            tokens: tokens,
            today: today,
          ),
      ],
    );
  }

  List<Widget> _buildCalendarSection({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required LogicalDate selectedDate,
  }) {
    final mode = ref.watch(planCalendarModeProvider);
    final selectedIso = selectedDate.toIsoString();

    return [
      Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: tokens.spaceXs,
              runSpacing: tokens.spaceXs,
              children: [
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: const Text('Month'),
                  selected: mode == PlanCalendarMode.month,
                  onSelected: (_) => ref
                      .read(planCalendarModeProvider.notifier)
                      .select(PlanCalendarMode.month),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: const Text('Week'),
                  selected: mode == PlanCalendarMode.week,
                  onSelected: (_) => ref
                      .read(planCalendarModeProvider.notifier)
                      .select(PlanCalendarMode.week),
                ),
                ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: const Text('Agenda'),
                  selected: mode == PlanCalendarMode.agenda,
                  onSelected: (_) => ref
                      .read(planCalendarModeProvider.notifier)
                      .select(PlanCalendarMode.agenda),
                ),
              ],
            ),
          ),
          if (selectedDate != today && mode != PlanCalendarMode.agenda)
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () {
                ref
                    .read(planCalendarSelectedDateProvider.notifier)
                    .goToToday();
                setState(() => _displayedMonthOverride = null);
              },
              child: const Text('Today'),
            ),
        ],
      ),
      SizedBox(height: tokens.spaceMd),
      if (mode == PlanCalendarMode.month) ...[
        _buildMonthGrid(tokens, today, selectedDate),
        SizedBox(height: tokens.spaceMd),
        _buildDayPanel(
          tokens,
          today,
          ref.watch(calendarDayBundleProvider(selectedIso)),
        ),
      ] else if (mode == PlanCalendarMode.week) ...[
        _buildWeekStrip(tokens, today, selectedDate),
        SizedBox(height: tokens.spaceMd),
        _buildDayPanel(
          tokens,
          today,
          ref.watch(calendarDayBundleProvider(selectedIso)),
        ),
      ] else
        ..._buildAgendaView(tokens, today),
    ];
  }

  Widget _buildMonthGrid(
    LifeOsTokens tokens,
    LogicalDate today,
    LogicalDate selectedDate,
  ) {
    final activeYm = _activeMonth(selectedDate);
    final markers = ref.watch(calendarMonthMarkersProvider(activeYm));
    final firstOfMonth = LogicalDate(activeYm.year, activeYm.month, 1);
    final leadingEmpty = firstOfMonth.weekday - 1;
    final daysInMonth = LogicalDate.daysIn(activeYm.year, activeYm.month);
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;
    final gridStart = firstOfMonth.addDays(-leadingEmpty);

    return PaperCard(
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(selectedDate, -1),
                icon: Icon(Icons.chevron_left, color: tokens.inkSecondary),
              ),
              Expanded(
                child: Text(
                  '${_monthNames[activeYm.month - 1]} ${activeYm.year}',
                  textAlign: TextAlign.center,
                  style: tokens.cardTitle,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(selectedDate, 1),
                icon: Icon(Icons.chevron_right, color: tokens.inkSecondary),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Row(
            children: [
              for (final label in _weekdayLabels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: tokens.caption,
                  ),
                ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          for (var row = 0; row < totalCells ~/ 7; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildCalendarCell(
                      tokens: tokens,
                      date: gridStart.addDays(row * 7 + col),
                      inCurrentMonth:
                          gridStart.addDays(row * 7 + col).month ==
                              activeYm.month,
                      isToday: gridStart.addDays(row * 7 + col) == today,
                      isSelected:
                          gridStart.addDays(row * 7 + col) == selectedDate,
                      hasAppt: markers.appointmentDates.contains(
                        gridStart.addDays(row * 7 + col).toIsoString(),
                      ),
                      hasTask: markers.taskDates.contains(
                        gridStart.addDays(row * 7 + col).toIsoString(),
                      ),
                      hasMilestone: markers.milestoneDates.contains(
                        gridStart.addDays(row * 7 + col).toIsoString(),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip(
    LifeOsTokens tokens,
    LogicalDate today,
    LogicalDate selectedDate,
  ) {
    final weekStart = selectedDate.addDays(-(selectedDate.weekday - 1));
    final weekEnd = weekStart.addDays(6);
    final markers = ref.watch(
      calendarMonthMarkersProvider(
        (year: selectedDate.year, month: selectedDate.month),
      ),
    );
    final endMarkers = weekEnd.month == selectedDate.month
        ? markers
        : ref.watch(
            calendarMonthMarkersProvider(
              (year: weekEnd.year, month: weekEnd.month),
            ),
          );

    return PaperCard(
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous week',
                visualDensity: VisualDensity.compact,
                onPressed: () => _selectDate(selectedDate.addDays(-7)),
                icon: Icon(Icons.chevron_left, color: tokens.inkSecondary),
              ),
              Expanded(
                child: Text(
                  '${weekStart.toIsoString()} – ${weekEnd.toIsoString()}',
                  textAlign: TextAlign.center,
                  style: tokens.caption,
                ),
              ),
              IconButton(
                tooltip: 'Next week',
                visualDensity: VisualDensity.compact,
                onPressed: () => _selectDate(selectedDate.addDays(7)),
                icon: Icon(Icons.chevron_right, color: tokens.inkSecondary),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final day = weekStart.addDays(i);
                      final iso = day.toIsoString();
                      final m = day.month == selectedDate.month
                          ? markers
                          : endMarkers;
                      return Column(
                        children: [
                          Text(_weekdayLabels[i], style: tokens.caption),
                          _buildCalendarCell(
                            tokens: tokens,
                            date: day,
                            inCurrentMonth: true,
                            isToday: day == today,
                            isSelected: day == selectedDate,
                            hasAppt: m.appointmentDates.contains(iso),
                            hasTask: m.taskDates.contains(iso),
                            hasMilestone: m.milestoneDates.contains(iso),
                          ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarCell({
    required LifeOsTokens tokens,
    required LogicalDate date,
    required bool inCurrentMonth,
    required bool isToday,
    required bool isSelected,
    required bool hasAppt,
    required bool hasTask,
    required bool hasMilestone,
  }) {
    final bgColor = isSelected ? tokens.accent : null;
    final borderColor =
        isToday && !isSelected ? tokens.accent : Colors.transparent;
    final textColor = isSelected
        ? tokens.accentOnColor
        : (inCurrentMonth ? tokens.inkPrimary : tokens.inkMuted);

    return InkWell(
      key: Key('plan_day_${date.toIsoString()}'),
      borderRadius: BorderRadius.circular(tokens.radiusSm),
      onTap: () => _selectDate(date),
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          border: Border.all(
            color: borderColor,
            width: isToday && !isSelected ? 1.2 : 0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${date.day}',
              style: tokens.body.copyWith(
                color: textColor,
                fontSize: 13,
                fontWeight: isSelected || isToday
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (hasAppt)
                    _CalendarDot(
                      color: isSelected ? tokens.accentOnColor : tokens.accent,
                    ),
                  if (hasTask)
                    _CalendarDot(
                      color: isSelected
                          ? tokens.accentOnColor
                          : tokens.inkPrimary,
                    ),
                  if (hasMilestone)
                    _CalendarDot(
                      color:
                          isSelected ? tokens.accentOnColor : tokens.inkMuted,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayPanel(
    LifeOsTokens tokens,
    LogicalDate today,
    CalendarDayBundle bundle,
  ) {
    final iso = bundle.date.toIsoString();
    final rel = JournalDateFormatter.formatRelativeDayLabel(
      date: bundle.date,
      today: today,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: tokens.spaceSm,
                runSpacing: tokens.spaceXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    JournalDateFormatter.formatFullDate(bundle.date),
                    style: tokens.sectionTitle,
                  ),
                  AtlasBadge(label: rel, muted: true),
                ],
              ),
            ),
            IconButton(
              key: const Key('plan_see_photos_button'),
              tooltip: 'See photos',
              visualDensity: VisualDensity.compact,
              onPressed: () =>
                  unawaited(openPhotosForDate(context, ref, bundle.date)),
              icon: Icon(
                Icons.photo_library_outlined,
                size: 20,
                color: tokens.inkSecondary,
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
              ),
              onPressed: () => _openJournalForDate(iso),
              child: const Text('Open Journal'),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        if (bundle.isEmpty)
          PaperCard(
            subtle: true,
            padding: EdgeInsets.all(tokens.spaceMd),
            child: Text(
              'Nothing scheduled for $iso.',
              style: tokens.bodySecondary,
            ),
          )
        else ...[
          if (bundle.appointments.isNotEmpty) ...[
            Text('Appointments', style: tokens.label),
            SizedBox(height: tokens.spaceXs),
            for (var i = 0; i < bundle.appointments.length; i++) ...[
              LogNodeCard(
                view: bundle.appointments[i],
                onTap: () => unawaited(
                  LogNodeEditorSheet.show(
                    context,
                    schemaId: bundle.appointments[i].node.schemaId,
                    existingNodeId: bundle.appointments[i].node.id,
                  ),
                ),
                onComplete:
                    bundle.appointments[i].status == LogNodeStatus.scheduled
                        ? () => unawaited(
                              ref
                                  .read(logNodeRepositoryProvider)
                                  .setLogNodeStatus(
                                    bundle.appointments[i].node.id,
                                    LogNodeStatus.completed,
                                  ),
                            )
                        : null,
              ),
              SizedBox(height: tokens.spaceSm),
            ],
          ],
          if (bundle.milestones.isNotEmpty) ...[
            Text('Milestones', style: tokens.label),
            SizedBox(height: tokens.spaceXs),
            for (final entry in bundle.milestones) ...[
              PaperCard(
                subtle: true,
                padding: EdgeInsets.all(tokens.spaceMd),
                onTap: () => unawaited(
                  GoalDetailPage.push(context, goalId: entry.milestone.goalId),
                ),
                child: Row(
                  children: [
                    Icon(
                      entry.milestone.completedAtUtc != null
                          ? Icons.flag
                          : Icons.flag_outlined,
                      size: 18,
                      color: entry.milestone.completedAtUtc != null
                          ? tokens.accent
                          : tokens.inkSecondary,
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.milestone.title, style: tokens.cardTitle),
                          if (entry.goal != null)
                            Text(entry.goal!.title, style: tokens.caption),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: tokens.inkMuted),
                  ],
                ),
              ),
              SizedBox(height: tokens.spaceSm),
            ],
          ],
          if (bundle.tasks.isNotEmpty) ...[
            Text('Tasks', style: tokens.label),
            SizedBox(height: tokens.spaceXs),
            for (final taskView in bundle.tasks) ...[
              _buildTaskCard(taskView, today, showDate: false),
              SizedBox(height: tokens.spaceSm),
            ],
          ],
        ],
      ],
    );
  }

  List<Widget> _buildAgendaView(LifeOsTokens tokens, LogicalDate today) {
    final bundles = ref.watch(agendaBundlesProvider);
    if (bundles.isEmpty) {
      return [
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Text(
            'Nothing on your calendar for the next 30 days.',
            style: tokens.bodySecondary,
          ),
        ),
      ];
    }

    return [
      for (var i = 0; i < bundles.length; i++) ...[
        _buildDayPanel(tokens, today, bundles[i]),
        if (i != bundles.length - 1) ...[
          SizedBox(height: tokens.spaceMd),
          Divider(height: 1, color: tokens.hairline),
          SizedBox(height: tokens.spaceMd),
        ],
      ],
    ];
  }

  List<Widget> _buildTasksSection({
    required LifeOsTokens tokens,
    required LogicalDate today,
  }) {
    final filter = ref.watch(planTaskFilterProvider);
    final showCompleted = ref.watch(planShowCompletedTasksProvider);
    final allViews =
        ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
    final dueAndOverdueDated = ref.watch(dueAndOverdueDatedTaskViewsProvider);
    final overdueMaintenance = ref.watch(maintenanceOverdueTaskViewsProvider);
    final soonMaintenance = ref.watch(maintenanceSoonTaskViewsProvider);
    final freshMaintenance = ref.watch(maintenanceFreshTaskViewsProvider);
    final allMaintenance = ref.watch(allActiveMaintenanceTaskViewsProvider);
    final todoCount = ref.watch(todoActionCountProvider);
    final completedTodayTasks = ref.watch(completedTodayTaskViewsProvider);
    final upcomingTasks = ref.watch(upcomingTaskViewsProvider);
    final anytimeTasks = ref.watch(anytimeTaskViewsProvider);
    final byGoalGroups = ref.watch(tasksGroupedByGoalProvider);

    final completedAnytime = showCompleted
        ? allViews
            .where((v) =>
                v.status == TaskStatus.done && v.kind == TaskKind.anytime)
            .toList(growable: false)
        : const <TaskView>[];

    final completedMaintenance = showCompleted
        ? allViews
            .where((v) =>
                v.status == TaskStatus.done && v.kind == TaskKind.maintenance)
            .toList(growable: false)
        : const <TaskView>[];

    return [
      Wrap(
        spacing: tokens.spaceXs,
        runSpacing: tokens.spaceXs,
        children: [
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            label: Text('To-Do ($todoCount)'),
            selected: filter == PlanTaskFilter.todo,
            onSelected: (_) => ref
                .read(planTaskFilterProvider.notifier)
                .select(PlanTaskFilter.todo),
          ),
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            label: Text('Upcoming (${upcomingTasks.length})'),
            selected: filter == PlanTaskFilter.upcoming,
            onSelected: (_) => ref
                .read(planTaskFilterProvider.notifier)
                .select(PlanTaskFilter.upcoming),
          ),
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            label: Text('Anytime (${anytimeTasks.length})'),
            selected: filter == PlanTaskFilter.anytime,
            onSelected: (_) => ref
                .read(planTaskFilterProvider.notifier)
                .select(PlanTaskFilter.anytime),
          ),
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            label: Text('Maintenance (${allMaintenance.length})'),
            selected: filter == PlanTaskFilter.maintenance,
            onSelected: (_) => ref
                .read(planTaskFilterProvider.notifier)
                .select(PlanTaskFilter.maintenance),
          ),
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            label: const Text('By Goal'),
            selected: filter == PlanTaskFilter.byGoal,
            onSelected: (_) => ref
                .read(planTaskFilterProvider.notifier)
                .select(PlanTaskFilter.byGoal),
          ),
        ],
      ),
      if (filter == PlanTaskFilter.anytime) ...[
        SizedBox(height: tokens.spaceMd),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('anytime_quick_add_field'),
                controller: _anytimeQuickAddController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_submitAnytimeQuickAdd()),
                decoration: const InputDecoration(
                  hintText: 'Add an anytime task…',
                  prefixIcon: Icon(Icons.playlist_add_outlined),
                ),
              ),
            ),
            SizedBox(width: tokens.spaceXs),
            FilledButton(
              key: const Key('anytime_quick_add_button'),
              onPressed: () => unawaited(_submitAnytimeQuickAdd()),
              child: const Icon(Icons.add),
            ),
          ],
        ),
      ],
      SizedBox(height: tokens.spaceMd),
      ...switch (filter) {
        PlanTaskFilter.todo => _buildTodoSections(
            tokens: tokens,
            today: today,
            dueAndOverdueDated: dueAndOverdueDated,
            overdueMaintenance: overdueMaintenance,
            soonMaintenance: soonMaintenance,
            completedToday: showCompleted ? completedTodayTasks : const [],
          ),
        PlanTaskFilter.upcoming => _buildTaskList(
            tokens: tokens,
            today: today,
            tasks: upcomingTasks,
            emptyMessage: 'No upcoming dated tasks scheduled yet.',
            showDate: true,
          ),
        PlanTaskFilter.anytime => _buildTaskList(
            tokens: tokens,
            today: today,
            tasks: [...anytimeTasks, ...completedAnytime],
            emptyMessage: 'No anytime tasks yet. Capture one above.',
            showDate: false,
          ),
        PlanTaskFilter.maintenance => _buildMaintenanceSections(
            tokens: tokens,
            today: today,
            overdue: overdueMaintenance,
            soon: soonMaintenance,
            fresh: freshMaintenance,
            completed: completedMaintenance,
          ),
        PlanTaskFilter.byGoal => _buildByGoalList(
            tokens: tokens,
            today: today,
            groups: byGoalGroups,
          ),
      },
    ];
  }

  List<Widget> _buildTodoSections({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required List<TaskView> dueAndOverdueDated,
    required List<TaskView> overdueMaintenance,
    required List<TaskView> soonMaintenance,
    required List<TaskView> completedToday,
  }) {
    if (dueAndOverdueDated.isEmpty &&
        overdueMaintenance.isEmpty &&
        soonMaintenance.isEmpty &&
        completedToday.isEmpty) {
      return [
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Text('All caught up for now.', style: tokens.bodySecondary),
        ),
      ];
    }

    final sections = <({String title, List<TaskView> tasks})>[
      if (dueAndOverdueDated.isNotEmpty)
        (title: 'Due & Overdue', tasks: dueAndOverdueDated),
      if (overdueMaintenance.isNotEmpty)
        (title: 'Maintenance Overdue', tasks: overdueMaintenance),
      if (soonMaintenance.isNotEmpty)
        (title: 'To-Do Soon', tasks: soonMaintenance),
      if (completedToday.isNotEmpty)
        (title: 'Completed Today', tasks: completedToday),
    ];

    return _buildSectionedTaskLists(
      tokens: tokens,
      today: today,
      sections: sections,
    );
  }

  List<Widget> _buildMaintenanceSections({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required List<TaskView> overdue,
    required List<TaskView> soon,
    required List<TaskView> fresh,
    required List<TaskView> completed,
  }) {
    if (overdue.isEmpty && soon.isEmpty && fresh.isEmpty && completed.isEmpty) {
      return [
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Text(
            'No maintenance timers yet. Add one with + to track chores, check-ins, or routines.',
            style: tokens.bodySecondary,
          ),
        ),
      ];
    }

    final sections = <({String title, List<TaskView> tasks})>[
      if (overdue.isNotEmpty) (title: 'Maintenance Overdue', tasks: overdue),
      if (soon.isNotEmpty) (title: 'To-Do Soon', tasks: soon),
      if (fresh.isNotEmpty) (title: 'On Track', tasks: fresh),
      if (completed.isNotEmpty) (title: 'Completed', tasks: completed),
    ];

    return _buildSectionedTaskLists(
      tokens: tokens,
      today: today,
      sections: sections,
    );
  }

  List<Widget> _buildSectionedTaskLists({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required List<({String title, List<TaskView> tasks})> sections,
  }) {
    final widgets = <Widget>[];
    for (var s = 0; s < sections.length; s++) {
      final section = sections[s];
      widgets.add(
        Padding(
          padding: EdgeInsets.only(bottom: tokens.spaceXs),
          child: Row(
            children: [
              Expanded(child: Text(section.title, style: tokens.label)),
              AtlasBadge(label: '${section.tasks.length}', muted: true),
            ],
          ),
        ),
      );
      for (var i = 0; i < section.tasks.length; i++) {
        widgets.add(_buildTaskCard(section.tasks[i], today, showDate: false));
        if (i != section.tasks.length - 1) {
          widgets.add(SizedBox(height: tokens.spaceSm));
        }
      }
      if (s != sections.length - 1) {
        widgets.add(SizedBox(height: tokens.spaceLg));
      }
    }
    return widgets;
  }

  List<Widget> _buildTaskList({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required List<TaskView> tasks,
    required String emptyMessage,
    required bool showDate,
  }) {
    if (tasks.isEmpty) {
      return [
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Text(emptyMessage, style: tokens.bodySecondary),
        ),
      ];
    }
    return [
      for (var i = 0; i < tasks.length; i++) ...[
        _buildTaskCard(tasks[i], today, showDate: showDate),
        if (i != tasks.length - 1) SizedBox(height: tokens.spaceSm),
      ],
    ];
  }

  List<Widget> _buildByGoalList({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required List<({AtlasGoal? goal, List<TaskView> tasks})> groups,
  }) {
    if (groups.isEmpty) {
      return [
        PaperCard(
          subtle: true,
          padding: EdgeInsets.all(tokens.spaceMd),
          child: Text(
            'No active tasks linked to goals yet.',
            style: tokens.bodySecondary,
          ),
        ),
      ];
    }
    final widgets = <Widget>[];
    for (final group in groups) {
      final goal = group.goal;
      widgets.add(
        Padding(
          padding: EdgeInsets.only(bottom: tokens.spaceXs),
          child: InkWell(
            borderRadius: BorderRadius.circular(tokens.radiusSm),
            onTap: goal == null
                ? null
                : () => unawaited(
                      GoalDetailPage.push(context, goalId: goal.id),
                    ),
            child: Row(
              children: [
                Icon(
                  goal == null ? Icons.label_outline : Icons.explore_outlined,
                  size: 16,
                  color: tokens.inkSecondary,
                ),
                SizedBox(width: tokens.spaceXs),
                Expanded(
                  child: Text(
                    goal == null ? 'Unlinked' : goal.title,
                    style: tokens.label,
                  ),
                ),
                AtlasBadge(label: '${group.tasks.length}', muted: true),
              ],
            ),
          ),
        ),
      );
      for (final taskView in group.tasks) {
        widgets.add(_buildTaskCard(taskView, today, showDate: true));
        widgets.add(SizedBox(height: tokens.spaceSm));
      }
      widgets.add(SizedBox(height: tokens.spaceSm));
    }
    return widgets;
  }

  Future<void> _handleToggleTaskComplete(TaskView view, bool done) async {
    final repo = ref.read(planRepositoryProvider);
    final spawned = await repo.toggleTaskCompleted(
      view.task.id,
      completed: done,
    );
    if (!mounted) {
      return;
    }
    if (view.kind == TaskKind.maintenance && done && spawned != null) {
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
  }

  Widget _buildTaskCard(
    TaskView view,
    LogicalDate today, {
    required bool showDate,
  }) {
    return TaskCard(
      view: view,
      today: today,
      showDate: showDate,
      onTap: () => unawaited(
        TaskEditorSheet.show(context, existingTaskId: view.task.id),
      ),
      onToggleComplete: (done) =>
          unawaited(_handleToggleTaskComplete(view, done)),
      onToggleChecklistItem: (itemId, done) => unawaited(
        ref.read(planRepositoryProvider).toggleChecklistItem(
              view.task.id,
              itemId,
              done: done,
            ),
      ),
      onReschedule: view.kind == TaskKind.maintenance
          ? null
          : (nextDate) => unawaited(
                ref
                    .read(planRepositoryProvider)
                    .rescheduleTask(view.task.id, nextDate),
              ),
      onDelete: () => unawaited(_confirmDeleteTask(view.task.id)),
    );
  }
}

class _CalendarDot extends StatelessWidget {
  const _CalendarDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Modal filter sheet for `Plan → Tasks` launched from the top ribbon Filter
/// icon. Controls visibility of completed tasks.
class PlanTaskFilterSheet extends ConsumerWidget {
  const PlanTaskFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const PlanTaskFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final showCompleted = ref.watch(planShowCompletedTasksProvider);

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
          Text('Filter Tasks', style: tokens.sectionTitle),
          SizedBox(height: tokens.spaceMd),
          PaperCard(
            subtle: true,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Show completed', style: tokens.cardTitle),
              subtitle: Text(
                'Include finished tasks across task lists.',
                style: tokens.caption,
              ),
              value: showCompleted,
              onChanged: (selected) => ref
                  .read(planShowCompletedTasksProvider.notifier)
                  .setShow(selected),
            ),
          ),
        ],
      ),
    );
  }
}
