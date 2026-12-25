import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../app/widgets/quick_add_sheet.dart';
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
import '../../plan/presentation/sheets/media_store_photo_sheet.dart';
import '../../plan/presentation/sheets/task_editor_sheet.dart';
import '../application/journal_providers.dart';
import '../domain/journal_date_formatter.dart';
import '../domain/journal_models.dart';
import 'sheets/journal_date_navigator_sheet.dart';
import 'widgets/journal_editor_card.dart';
import 'widgets/on_this_day_card.dart';

/// `Today` tab hosting the sparse birth-to-future Daily Journal, virtual day
/// navigator, age readout, active Life Chapters, contextual tasks/milestones,
/// upcoming appointments, attached Log Nodes, and collapsible "On This Day"
/// echoes.
class TodayTab extends ConsumerStatefulWidget {
  const TodayTab({super.key});

  @override
  ConsumerState<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends ConsumerState<TodayTab> {
  final ScrollController _scrollController = ScrollController();
  bool _contextStripExpanded = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatRolloverHour(int hour) {
    if (hour == 0) {
      return '12:00 AM';
    }
    return '$hour:00 AM';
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
    final identityParts = <String>[
      if (profileName != null && profileName.isNotEmpty) profileName,
      ?ageSummary,
    ];
    final identityLine = identityParts.isEmpty ? null : identityParts.join(' · ');

    final relativeEyebrow = JournalDateFormatter.formatRelativeDayLabel(
      date: selectedDate,
      today: today,
      birthDate: birthDate,
    );
    final isBirthday =
        birthDate != null && JournalDateFormatter.isBirthday(selectedDate, birthDate);
    final isBirthDayExact = birthDate != null && selectedDate == birthDate;

    final activeEras = ref.watch(dayActiveErasProvider(selectedIso));
    final journalDay = ref.watch(journalDayStreamProvider(selectedIso)).value;
    final conflicts =
        ref.watch(journalConflictsStreamProvider(selectedIso)).value ??
            const <JournalConflict>[];
    final mentionContext = ref.watch(journalMentionContextProvider);
    final dayTasks = ref.watch(dayPlanTaskViewsProvider(selectedIso));
    final dayMilestones = ref.watch(dayMilestonesProvider(selectedIso));

    final onThisDayEnabled = ref.watch(onThisDayEnabledProvider);
    final onThisDayGroups = onThisDayEnabled
        ? (ref.watch(onThisDayGroupsProvider(selectedIso)).value ??
            const <OnThisDayYearGroup>[])
        : const <OnThisDayYearGroup>[];

    final upcomingAppointments = isViewingToday
        ? (ref.watch(upcomingAppointmentViewsProvider).value ??
            const <LogNodeEntryView>[])
        : const <LogNodeEntryView>[];
    final upcomingIds = upcomingAppointments.map((a) => a.node.id).toSet();

    final dayLogs = ref.watch(dayLogNodeViewsProvider(selectedIso)).value ??
        const <LogNodeEntryView>[];
    final todayLogs = isViewingToday
        ? (ref.watch(todayLogNodeViewsProvider).value ??
                const <LogNodeEntryView>[])
            .where((v) => !upcomingIds.contains(v.node.id))
            .toList(growable: false)
        : const <LogNodeEntryView>[];
    final recentLogs = isViewingToday
        ? (ref.watch(recentLogNodeViewsProvider).value ??
                const <LogNodeEntryView>[])
            .where((v) => v.node.logicalDate != today.toIsoString())
            .where((v) => !upcomingIds.contains(v.node.id))
            .take(5)
            .toList(growable: false)
        : const <LogNodeEntryView>[];

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.all(tokens.spaceLg),
      children: [
        _buildDateHeader(
          tokens: tokens,
          relativeEyebrow: relativeEyebrow,
          selectedDate: selectedDate,
          selectedIso: selectedIso,
          isViewingToday: isViewingToday,
          identityLine: identityLine,
          isBirthday: isBirthday,
          isBirthDayExact: isBirthDayExact,
          activeEras: activeEras,
          rolloverHour: rolloverHour,
        ),
        SizedBox(height: tokens.spaceMd),
        JournalEditorCard(
          logicalDate: selectedIso,
          existingDay: journalDay,
          conflicts: conflicts,
          mentionContext: mentionContext,
        ),
        if (dayTasks.isNotEmpty || dayMilestones.isNotEmpty) ...[
          SizedBox(height: tokens.spaceMd),
          _buildDayContextStrip(
            tokens: tokens,
            dayTasks: dayTasks,
            dayMilestones: dayMilestones,
          ),
        ],
        if (isViewingToday) ...[
          if (upcomingAppointments.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child:
                      Text('Upcoming Appointments', style: tokens.sectionTitle),
                ),
                AtlasBadge(label: '${upcomingAppointments.length}'),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
            for (var i = 0; i < upcomingAppointments.length; i++) ...[
              LogNodeCard(
                view: upcomingAppointments[i],
                showDate: true,
                onTap: () => unawaited(
                  LogNodeEditorSheet.show(
                    context,
                    schemaId: upcomingAppointments[i].node.schemaId,
                    existingNodeId: upcomingAppointments[i].node.id,
                  ),
                ),
                onComplete: () => unawaited(
                  ref.read(logNodeRepositoryProvider).setLogNodeStatus(
                        upcomingAppointments[i].node.id,
                        LogNodeStatus.completed,
                      ),
                ),
              ),
              if (i != upcomingAppointments.length - 1)
                SizedBox(height: tokens.spaceSm),
            ],
          ],
          if (todayLogs.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child: Text("Today's Logs", style: tokens.sectionTitle),
                ),
                AtlasBadge(label: '${todayLogs.length}'),
                SizedBox(width: tokens.spaceSm),
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.add, size: 16),
                  label: const Text('Log'),
                  onPressed: () => unawaited(
                    QuickAddSheet.show(context, initialLogicalDate: selectedIso),
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
            for (var i = 0; i < todayLogs.length; i++) ...[
              LogNodeCard(
                view: todayLogs[i],
                onTap: () => unawaited(
                  LogNodeEditorSheet.show(
                    context,
                    schemaId: todayLogs[i].node.schemaId,
                    existingNodeId: todayLogs[i].node.id,
                  ),
                ),
                onComplete: todayLogs[i].nodeKind == LogNodeKind.appointment &&
                        todayLogs[i].status == LogNodeStatus.scheduled
                    ? () => unawaited(
                          ref.read(logNodeRepositoryProvider).setLogNodeStatus(
                                todayLogs[i].node.id,
                                LogNodeStatus.completed,
                              ),
                        )
                    : null,
              ),
              if (i != todayLogs.length - 1) SizedBox(height: tokens.spaceSm),
            ],
          ],
          if (recentLogs.isNotEmpty) ...[
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child: Text('Recent Logs', style: tokens.sectionTitle),
                ),
                AtlasBadge(label: '${recentLogs.length}', muted: true),
              ],
            ),
            SizedBox(height: tokens.spaceSm),
            for (var i = 0; i < recentLogs.length; i++) ...[
              LogNodeCard(
                view: recentLogs[i],
                showDate: true,
                onTap: () => unawaited(
                  LogNodeEditorSheet.show(
                    context,
                    schemaId: recentLogs[i].node.schemaId,
                    existingNodeId: recentLogs[i].node.id,
                  ),
                ),
              ),
              if (i != recentLogs.length - 1) SizedBox(height: tokens.spaceSm),
            ],
          ],
        ] else ...[
          SizedBox(height: tokens.spaceLg),
          Row(
            children: [
              Expanded(
                child: Text('Logs on this day', style: tokens.sectionTitle),
              ),
              if (dayLogs.isNotEmpty) ...[
                AtlasBadge(label: '${dayLogs.length}', muted: true),
                SizedBox(width: tokens.spaceSm),
              ],
              ActionChip(
                visualDensity: VisualDensity.compact,
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Log'),
                onPressed: () => unawaited(
                  QuickAddSheet.show(context, initialLogicalDate: selectedIso),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          if (dayLogs.isEmpty)
            PaperCard(
              subtle: true,
              padding: EdgeInsets.all(tokens.spaceMd),
              child: Text(
                'No log entries recorded on this date.',
                style: tokens.bodySecondary,
              ),
            )
          else
            for (var i = 0; i < dayLogs.length; i++) ...[
              LogNodeCard(
                view: dayLogs[i],
                onTap: () => unawaited(
                  LogNodeEditorSheet.show(
                    context,
                    schemaId: dayLogs[i].node.schemaId,
                    existingNodeId: dayLogs[i].node.id,
                  ),
                ),
                onComplete: dayLogs[i].nodeKind == LogNodeKind.appointment &&
                        dayLogs[i].status == LogNodeStatus.scheduled
                    ? () => unawaited(
                          ref.read(logNodeRepositoryProvider).setLogNodeStatus(
                                dayLogs[i].node.id,
                                LogNodeStatus.completed,
                              ),
                        )
                    : null,
              ),
              if (i != dayLogs.length - 1) SizedBox(height: tokens.spaceSm),
            ],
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
        SizedBox(height: tokens.spaceXl),
      ],
    );
  }

  Widget _buildDateHeader({
    required LifeOsTokens tokens,
    required String relativeEyebrow,
    required LogicalDate selectedDate,
    required String selectedIso,
    required bool isViewingToday,
    required String? identityLine,
    required bool isBirthday,
    required bool isBirthDayExact,
    required List<AtlasEra> activeEras,
    required int rolloverHour,
  }) {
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
                  Text(relativeEyebrow, style: tokens.label),
                  if (isBirthday && !isBirthDayExact)
                    const AtlasBadge(
                      label: 'Birthday',
                      icon: Icons.cake_outlined,
                      highlighted: true,
                    )
                  else if (isBirthDayExact)
                    const AtlasBadge(
                      label: 'Birth Day',
                      icon: Icons.auto_awesome_outlined,
                      highlighted: true,
                    ),
                  if (!isViewingToday)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                      ),
                      onPressed: () {
                        ref
                            .read(journalDateSelectionProvider.notifier)
                            .goToToday();
                      },
                      icon: const Icon(Icons.today_outlined, size: 16),
                      label: const Text('Return to Today'),
                    ),
                ],
              ),
            ),
            IconButton(
              key: const Key('today_see_photos_button'),
              tooltip: "See today's photos",
              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
              padding: EdgeInsets.zero,
              onPressed: () =>
                  unawaited(openPhotosForDate(context, ref, selectedDate)),
              icon: Icon(
                Icons.photo_library_outlined,
                size: 18,
                color: tokens.inkSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceXs / 2),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                JournalDateFormatter.formatFullDate(selectedDate),
                                style: tokens.cardTitle,
                              ),
                              Text(selectedIso, style: tokens.mono),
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
        if (identityLine != null) ...[
          SizedBox(height: tokens.spaceXs),
          Text(identityLine, style: tokens.bodySecondary),
        ],
        if (activeEras.isNotEmpty) ...[
          SizedBox(height: tokens.spaceXs),
          Wrap(
            spacing: tokens.spaceXs,
            runSpacing: tokens.spaceXs,
            children: [
              for (final era in activeEras)
                AtlasBadge(
                  label: era.title,
                  icon: Icons.layers_outlined,
                  muted: true,
                ),
            ],
          ),
        ],
        if (isViewingToday && rolloverHour > 0) ...[
          SizedBox(height: tokens.spaceXs),
          Text(
            'Logical day rolls over at ${_formatRolloverHour(rolloverHour)}',
            style: tokens.caption,
          ),
        ],
      ],
    );
  }

  Widget _buildDayContextStrip({
    required LifeOsTokens tokens,
    required List<TaskView> dayTasks,
    required List<({AtlasMilestone milestone, AtlasGoal? goal})> dayMilestones,
  }) {
    final totalCount = dayTasks.length + dayMilestones.length;
    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () =>
                setState(() => _contextStripExpanded = !_contextStripExpanded),
            borderRadius: BorderRadius.circular(tokens.radiusSm),
            child: Row(
              children: [
                Icon(
                  Icons.checklist_outlined,
                  size: 18,
                  color: tokens.inkSecondary,
                ),
                SizedBox(width: tokens.spaceSm),
                Expanded(
                  child: Text(
                    'Tasks & Milestones on this day',
                    style: tokens.cardTitle,
                  ),
                ),
                AtlasBadge(label: '$totalCount', muted: true),
                SizedBox(width: tokens.spaceXs),
                Icon(
                  _contextStripExpanded
                      ? Icons.expand_less
                      : Icons.expand_more,
                  color: tokens.inkSecondary,
                ),
              ],
            ),
          ),
          if (_contextStripExpanded) ...[
            SizedBox(height: tokens.spaceSm),
            for (final taskView in dayTasks)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.spaceXs),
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
                            size: 18,
                            color: taskView.status == TaskStatus.done
                                ? tokens.accent
                                : tokens.inkMuted,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(tokens.radiusSm),
                        onTap: () => unawaited(
                          TaskEditorSheet.show(
                            context,
                            existingTaskId: taskView.task.id,
                          ),
                        ),
                        child: Wrap(
                          spacing: tokens.spaceXs,
                          runSpacing: tokens.spaceXs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              taskView.task.title,
                              style: taskView.status == TaskStatus.done
                                  ? tokens.bodySecondary.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                    )
                                  : tokens.bodySecondary,
                            ),
                            if (taskView.isRolledOver)
                              const AtlasBadge(
                                label: 'Rolled over',
                                highlighted: true,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            for (final entry in dayMilestones)
              InkWell(
                onTap: () => unawaited(
                  GoalDetailPage.push(context, goalId: entry.milestone.goalId),
                ),
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
                  child: Row(
                    children: [
                      Icon(
                        entry.milestone.completedAtUtc != null
                            ? Icons.flag
                            : Icons.flag_outlined,
                        size: 16,
                        color: entry.milestone.completedAtUtc != null
                            ? tokens.accent
                            : tokens.inkSecondary,
                      ),
                      SizedBox(width: tokens.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.milestone.title,
                              style: tokens.bodySecondary,
                            ),
                            if (entry.goal != null)
                              Text(entry.goal!.title, style: tokens.caption),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: tokens.inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
