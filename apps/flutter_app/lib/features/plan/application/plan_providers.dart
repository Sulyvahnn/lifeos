import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/app_database.dart';
import '../../../core/notifications/notification_engine.dart';
import '../../../core/notifications/notification_models.dart';
import '../../../core/notifications/notification_platform.dart';
import '../../../core/photos/photo_link_provider.dart';
import '../../../core/photos/photo_platform.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import '../domain/task_models.dart';
import 'plan_repository.dart';

enum PlanSubView { calendar, tasks }

enum PlanCalendarMode { month, week, agenda }

enum PlanTaskFilter { inbox, today, upcoming, byGoal }

// -----------------------------------------------------------------------------
// Infrastructure Providers
// -----------------------------------------------------------------------------

final photoPlatformProvider = Provider<PhotoPlatformBridge>(
  (ref) => createPhotoPlatformBridge(),
);

final notificationPlatformProvider = Provider<NotificationPlatformBridge>((ref) {
  final bridge = createNotificationPlatformBridge();
  ref.onDispose(bridge.dispose);
  return bridge;
});

final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  final clock = ref.watch(atlasClockProvider);
  return NotificationEngine(
    db: ref.watch(appDatabaseProvider),
    changeLogWriter: ref.watch(changeLogWriterProvider),
    uuidV7: ref.watch(uuidV7Provider),
    platform: ref.watch(notificationPlatformProvider),
    nowMs: () => clock().millisecondsSinceEpoch,
  );
});

final planRepositoryProvider = Provider<PlanRepository>((ref) {
  final clock = ref.watch(atlasClockProvider);
  return PlanRepository(
    db: ref.watch(appDatabaseProvider),
    changeLogWriter: ref.watch(changeLogWriterProvider),
    uuidV7: ref.watch(uuidV7Provider),
    notificationEngine: ref.watch(notificationEngineProvider),
    nowMs: () => clock().millisecondsSinceEpoch,
    rolloverHour: () => ref.read(dayRolloverHourProvider),
  );
});

// -----------------------------------------------------------------------------
// Persisted Photo & Daily Rhythm Preferences
// -----------------------------------------------------------------------------

class PhotoProviderKindNotifier extends Notifier<PhotoProviderKind> {
  bool _hasLocalOverride = false;

  @override
  PhotoProviderKind build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return PhotoProviderKind.googlePhotos;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefPhotoProvider);
    if (!ref.mounted || _hasLocalOverride || raw == null) {
      return;
    }
    state = PhotoProviderKind.fromDb(raw);
  }

  Future<void> setKind(PhotoProviderKind kind) async {
    _hasLocalOverride = true;
    state = kind;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefPhotoProvider, kind.dbValue);
  }
}

final photoProviderKindProvider =
    NotifierProvider<PhotoProviderKindNotifier, PhotoProviderKind>(
  PhotoProviderKindNotifier.new,
);

class GooglePhotosDateTemplateNotifier extends Notifier<String> {
  bool _hasLocalOverride = false;

  @override
  String build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return kDefaultGooglePhotosDateTemplate;
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefGooglePhotosDateTemplate);
    if (!ref.mounted || _hasLocalOverride || raw == null || raw.trim().isEmpty) {
      return;
    }
    state = raw.trim();
  }

  Future<void> setTemplate(String template) async {
    final trimmed = template.trim().isEmpty
        ? kDefaultGooglePhotosDateTemplate
        : template.trim();
    _hasLocalOverride = true;
    state = trimmed;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefGooglePhotosDateTemplate, trimmed);
  }
}

final googlePhotosDateTemplateProvider =
    NotifierProvider<GooglePhotosDateTemplateNotifier, String>(
  GooglePhotosDateTemplateNotifier.new,
);

final activePhotoLinkProvider = Provider<PhotoLinkProvider>((ref) {
  final kind = ref.watch(photoProviderKindProvider);
  final platform = ref.watch(photoPlatformProvider);
  if (kind == PhotoProviderKind.androidMediaStore &&
      platform.supportsDeviceMediaStore) {
    return AndroidMediaStorePhotoProvider(platform: platform);
  }
  return GooglePhotosLinkProvider(
    dateTemplate: ref.watch(googlePhotosDateTemplateProvider),
    platform: platform,
  );
});

class DailyRhythmConfigNotifier extends Notifier<DailyRhythmConfig> {
  bool _hasLocalOverride = false;

  @override
  DailyRhythmConfig build() {
    _hasLocalOverride = false;
    unawaited(_loadPersisted());
    return const DailyRhythmConfig();
  }

  Future<void> _loadPersisted() async {
    final raw = await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .getValue(kPrefDailyRhythmConfig);
    if (!ref.mounted || _hasLocalOverride || raw == null) {
      return;
    }
    state = DailyRhythmConfig.tryParseJson(raw);
  }

  Future<void> updateConfig(DailyRhythmConfig next) async {
    _hasLocalOverride = true;
    state = next;
    await ref
        .read(appDatabaseProvider)
        .preferencesDao
        .setValue(kPrefDailyRhythmConfig, next.toJsonString());
    await ref.read(notificationEngineProvider).syncDailyRhythmNudges(next);
  }
}

final dailyRhythmConfigProvider =
    NotifierProvider<DailyRhythmConfigNotifier, DailyRhythmConfig>(
  DailyRhythmConfigNotifier.new,
);

// -----------------------------------------------------------------------------
// Plan UI Navigation State
// -----------------------------------------------------------------------------

class PlanSubViewNotifier extends Notifier<PlanSubView> {
  @override
  PlanSubView build() => PlanSubView.calendar;

  void select(PlanSubView view) => state = view;
}

final planSubViewProvider = NotifierProvider<PlanSubViewNotifier, PlanSubView>(
  PlanSubViewNotifier.new,
);

class PlanCalendarModeNotifier extends Notifier<PlanCalendarMode> {
  @override
  PlanCalendarMode build() => PlanCalendarMode.month;

  void select(PlanCalendarMode mode) => state = mode;
}

final planCalendarModeProvider =
    NotifierProvider<PlanCalendarModeNotifier, PlanCalendarMode>(
  PlanCalendarModeNotifier.new,
);

class PlanCalendarSelectedDateNotifier extends Notifier<LogicalDate?> {
  @override
  LogicalDate? build() => null;

  void selectDate(LogicalDate date) {
    final today = LogicalDate.today(
      rolloverHour: ref.read(dayRolloverHourProvider),
      clock: ref.read(atlasClockProvider),
    );
    state = date == today ? null : date;
  }

  void goToToday() => state = null;
}

final planCalendarSelectedDateProvider =
    NotifierProvider<PlanCalendarSelectedDateNotifier, LogicalDate?>(
  PlanCalendarSelectedDateNotifier.new,
);

final activePlanCalendarDateProvider = Provider<LogicalDate>((ref) {
  return ref.watch(planCalendarSelectedDateProvider) ??
      LogicalDate.today(
        rolloverHour: ref.watch(dayRolloverHourProvider),
        clock: ref.watch(atlasClockProvider),
      );
});

class PlanTaskFilterNotifier extends Notifier<PlanTaskFilter> {
  @override
  PlanTaskFilter build() => PlanTaskFilter.today;

  void select(PlanTaskFilter filter) => state = filter;
}

final planTaskFilterProvider =
    NotifierProvider<PlanTaskFilterNotifier, PlanTaskFilter>(
  PlanTaskFilterNotifier.new,
);

class PlanShowCompletedTasksNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setShow(bool show) => state = show;
}

final planShowCompletedTasksProvider =
    NotifierProvider<PlanShowCompletedTasksNotifier, bool>(
  PlanShowCompletedTasksNotifier.new,
);

// -----------------------------------------------------------------------------
// Raw Streams & Computed View Models
// -----------------------------------------------------------------------------

final allLiveTasksStreamProvider = StreamProvider<List<TaskRow>>((ref) {
  return ref.watch(appDatabaseProvider).planDao.watchAllLiveTasks();
});

final allTaskLinksStreamProvider = StreamProvider<List<EntityLink>>((ref) {
  return ref.watch(appDatabaseProvider).planDao.watchAllTaskLinks();
});

final allLiveAppointmentsStreamProvider = StreamProvider<List<LogNode>>((ref) {
  return ref.watch(appDatabaseProvider).planDao.watchAllLiveAppointments();
});

final activeNotificationStatesStreamProvider =
    StreamProvider<List<NotificationStateRow>>((ref) {
  return ref
      .watch(appDatabaseProvider)
      .planDao
      .watchActiveNotificationStates();
});

final allAppointmentViewsProvider =
    Provider<AsyncValue<List<LogNodeEntryView>>>((ref) {
  return buildLogNodeEntryViews(
    nodesAsync: ref.watch(allLiveAppointmentsStreamProvider),
    bundlesAsync: ref.watch(allLogSchemaBundlesProvider),
  );
});

final allTaskViewsProvider = Provider<AsyncValue<List<TaskView>>>((ref) {
  final tasksAsync = ref.watch(allLiveTasksStreamProvider);
  final linksAsync = ref.watch(allTaskLinksStreamProvider);
  final goals =
      ref.watch(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
  final milestones = ref.watch(atlasMilestonesStreamProvider).value ??
      const <AtlasMilestone>[];
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );

  if (tasksAsync.hasError) {
    return AsyncValue.error(tasksAsync.error!, tasksAsync.stackTrace!);
  }
  if (linksAsync.hasError) {
    return AsyncValue.error(linksAsync.error!, linksAsync.stackTrace!);
  }
  if (!tasksAsync.hasValue || !linksAsync.hasValue) {
    return const AsyncValue.loading();
  }

  final goalTitles = <String, String>{for (final g in goals) g.id: g.title};
  final milestoneById = <String, AtlasMilestone>{
    for (final m in milestones) m.id: m,
  };

  final linksByTask = <String, List<TaskGoalLinkRef>>{};
  for (final link in linksAsync.requireValue) {
    if (link.targetType == 'goal') {
      final title = goalTitles[link.targetId];
      if (title != null) {
        linksByTask
            .putIfAbsent(link.sourceId, () => <TaskGoalLinkRef>[])
            .add(
              TaskGoalLinkRef(
                targetType: 'goal',
                targetId: link.targetId,
                title: title,
                goalId: link.targetId,
              ),
            );
      }
    } else if (link.targetType == 'milestone') {
      final ms = milestoneById[link.targetId];
      if (ms != null) {
        linksByTask
            .putIfAbsent(link.sourceId, () => <TaskGoalLinkRef>[])
            .add(
              TaskGoalLinkRef(
                targetType: 'milestone',
                targetId: ms.id,
                title: ms.title,
                goalId: ms.goalId,
              ),
            );
      }
    }
  }

  final views = tasksAsync.requireValue
      .map(
        (task) => buildTaskView(
          task: task,
          today: today,
          links: linksByTask[task.id] ?? const <TaskGoalLinkRef>[],
        ),
      )
      .toList(growable: false);
  return AsyncValue.data(views);
});

final inboxTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  return all
      .where((v) => v.isActive && v.task.scheduledDate == null)
      .toList(growable: false);
});

final todayTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final todayIso = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();

  final matches = all.where((v) {
    if (!v.isActive) {
      return false;
    }
    if (v.task.scheduledDate == todayIso || v.task.dueDate == todayIso) {
      return true;
    }
    return v.isRolledOver;
  }).toList();

  matches.sort((a, b) {
    final prioCmp = b.priority.dbValue.compareTo(a.priority.dbValue);
    if (prioCmp != 0) {
      return prioCmp;
    }
    if (a.isRolledOver != b.isRolledOver) {
      return a.isRolledOver ? -1 : 1;
    }
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  });
  return matches;
});

final completedTodayTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final todayIso = LogicalDate.today(
    rolloverHour: rolloverHour,
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();

  return all.where((v) {
    if (v.status != TaskStatus.done) {
      return false;
    }
    if (v.task.scheduledDate == todayIso) {
      return true;
    }
    final completedMs = v.task.completedAtUtc;
    if (completedMs == null) {
      return false;
    }
    final completedIso = LogicalDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(completedMs),
      rolloverHour: rolloverHour,
    ).toIsoString();
    return completedIso == todayIso;
  }).toList(growable: false);
});

final upcomingTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final todayIso = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();

  final upcoming = all.where((v) {
    if (!v.isActive) {
      return false;
    }
    final sched = v.task.scheduledDate;
    final due = v.task.dueDate;
    return (sched != null && sched.compareTo(todayIso) > 0) ||
        (due != null && due.compareTo(todayIso) > 0);
  }).toList();

  upcoming.sort((a, b) {
    final dateA = a.task.scheduledDate ?? a.task.dueDate ?? '';
    final dateB = b.task.scheduledDate ?? b.task.dueDate ?? '';
    final cmp = dateA.compareTo(dateB);
    if (cmp != 0) {
      return cmp;
    }
    return b.priority.dbValue.compareTo(a.priority.dbValue);
  });
  return upcoming;
});

final tasksGroupedByGoalProvider =
    Provider<List<({AtlasGoal? goal, List<TaskView> tasks})>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final showCompleted = ref.watch(planShowCompletedTasksProvider);
  final goals =
      ref.watch(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
  final goalById = <String, AtlasGoal>{for (final g in goals) g.id: g};

  final grouped = <String, List<TaskView>>{};
  final unlinked = <TaskView>[];

  for (final view in all) {
    if (!showCompleted && !view.isActive) {
      continue;
    }
    final goalIds = view.linkedGoals
        .map((l) => l.goalId)
        .whereType<String>()
        .toSet();
    if (goalIds.isEmpty) {
      unlinked.add(view);
      continue;
    }
    for (final gid in goalIds) {
      grouped.putIfAbsent(gid, () => <TaskView>[]).add(view);
    }
  }

  final result = <({AtlasGoal? goal, List<TaskView> tasks})>[];
  final sortedGoalIds = grouped.keys.toList()
    ..sort((a, b) {
      final titleA = goalById[a]?.title.toLowerCase() ?? a;
      final titleB = goalById[b]?.title.toLowerCase() ?? b;
      return titleA.compareTo(titleB);
    });
  for (final gid in sortedGoalIds) {
    result.add((goal: goalById[gid], tasks: grouped[gid]!));
  }
  if (unlinked.isNotEmpty) {
    result.add((goal: null, tasks: unlinked));
  }
  return result;
});

/// Contextual tasks for `TodayTab` (`dateIso`): when viewing today, includes
/// auto-rolled-over overdue tasks too.
final dayPlanTaskViewsProvider =
    Provider.family<List<TaskView>, String>((ref, dateIso) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final todayIso = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();
  final isToday = dateIso == todayIso;

  return all.where((v) {
    if (v.task.scheduledDate == dateIso || v.task.dueDate == dateIso) {
      return true;
    }
    if (isToday && v.isRolledOver) {
      return true;
    }
    return false;
  }).toList(growable: false);
});

final calendarDayBundleProvider =
    Provider.family<CalendarDayBundle, String>((ref, isoDate) {
  final date = LogicalDate.tryParse(isoDate) ??
      LogicalDate.today(
        rolloverHour: ref.watch(dayRolloverHourProvider),
        clock: ref.watch(atlasClockProvider),
      );
  final appointments = (ref.watch(allAppointmentViewsProvider).value ??
          const <LogNodeEntryView>[])
      .where((v) => v.node.logicalDate == isoDate)
      .toList(growable: false);
  final tasks = ref.watch(dayPlanTaskViewsProvider(isoDate));
  final milestones = ref.watch(atlasMilestonesStreamProvider).value ??
      const <AtlasMilestone>[];
  final goals =
      ref.watch(atlasGoalsStreamProvider).value ?? const <AtlasGoal>[];
  final goalById = <String, AtlasGoal>{for (final g in goals) g.id: g};
  final rolloverHour = ref.watch(dayRolloverHourProvider);

  final dayMilestones = <({AtlasMilestone milestone, AtlasGoal? goal})>[];
  for (final m in milestones) {
    final completedIso = m.completedAtUtc == null
        ? null
        : LogicalDate.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(m.completedAtUtc!),
            rolloverHour: rolloverHour,
          ).toIsoString();
    if (m.targetDate == isoDate || completedIso == isoDate) {
      dayMilestones.add((milestone: m, goal: goalById[m.goalId]));
    }
  }

  return CalendarDayBundle(
    date: date,
    appointments: appointments,
    tasks: tasks,
    milestones: dayMilestones,
  );
});

typedef CalendarDateMarkers = ({
  Set<String> appointmentDates,
  Set<String> taskDates,
  Set<String> milestoneDates,
});

final calendarMonthMarkersProvider =
    Provider.family<CalendarDateMarkers, ({int year, int month})>((ref, ym) {
  final start = LogicalDate(ym.year, ym.month, 1).toIsoString();
  final end = LogicalDate(
    ym.year,
    ym.month,
    LogicalDate.daysIn(ym.year, ym.month),
  ).toIsoString();
  bool inRange(String? iso) =>
      iso != null && iso.compareTo(start) >= 0 && iso.compareTo(end) <= 0;

  final apptDates = <String>{};
  for (final a in ref.watch(allAppointmentViewsProvider).value ??
      const <LogNodeEntryView>[]) {
    if (inRange(a.node.logicalDate)) {
      apptDates.add(a.node.logicalDate);
    }
  }

  final taskDates = <String>{};
  for (final t in ref.watch(allTaskViewsProvider).value ?? const <TaskView>[]) {
    if (t.isActive) {
      if (inRange(t.task.scheduledDate)) {
        taskDates.add(t.task.scheduledDate!);
      }
      if (inRange(t.task.dueDate)) {
        taskDates.add(t.task.dueDate!);
      }
    }
  }

  final milestoneDates = <String>{};
  for (final m in ref.watch(atlasMilestonesStreamProvider).value ??
      const <AtlasMilestone>[]) {
    if (inRange(m.targetDate)) {
      milestoneDates.add(m.targetDate!);
    }
  }

  return (
    appointmentDates: apptDates,
    taskDates: taskDates,
    milestoneDates: milestoneDates,
  );
});

final agendaBundlesProvider = Provider<List<CalendarDayBundle>>((ref) {
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );
  final bundles = <CalendarDayBundle>[];
  for (var offset = 0; offset < 30; offset++) {
    final date = today.addDays(offset);
    final bundle = ref.watch(calendarDayBundleProvider(date.toIsoString()));
    if (!bundle.isEmpty) {
      bundles.add(bundle);
    }
  }
  return bundles;
});
