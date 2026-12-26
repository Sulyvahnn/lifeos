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
import '../domain/maintenance_engine.dart';
import '../domain/task_models.dart';
import 'plan_repository.dart';

enum PlanSubView { calendar, tasks }

enum PlanCalendarMode { month, week, agenda }

enum PlanTaskFilter { todo, upcoming, anytime, maintenance, byGoal }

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
  PlanTaskFilter build() => PlanTaskFilter.todo;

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

final anytimeTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final matches = all
      .where((v) => v.isActive && v.kind == TaskKind.anytime)
      .toList();
  matches.sort((a, b) {
    final prioCmp = b.priority.dbValue.compareTo(a.priority.dbValue);
    if (prioCmp != 0) {
      return prioCmp;
    }
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  });
  return matches;
});

final dueAndOverdueDatedTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );

  final matches = all.where((v) {
    if (!v.isActive || v.kind != TaskKind.dated) {
      return false;
    }
    final date = v.effectiveDate;
    return date != null && date <= today;
  }).toList();

  matches.sort((a, b) {
    if (a.isOverdue != b.isOverdue) {
      return a.isOverdue ? -1 : 1;
    }
    if (a.isOverdue && b.isOverdue) {
      final dateCmp = a.effectiveDateIso!.compareTo(b.effectiveDateIso!);
      if (dateCmp != 0) {
        return dateCmp;
      }
    }
    final prioCmp = b.priority.dbValue.compareTo(a.priority.dbValue);
    if (prioCmp != 0) {
      return prioCmp;
    }
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  });
  return matches;
});

final maintenanceOverdueTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final matches = all.where((v) {
    return v.isActive &&
        v.kind == TaskKind.maintenance &&
        v.maintenance?.status == MaintenanceStatus.overdue;
  }).toList();

  matches.sort((a, b) {
    final mA = a.maintenance!;
    final mB = b.maintenance!;
    final ratioCmp = mB.overdueSortRatio.compareTo(mA.overdueSortRatio);
    if (ratioCmp != 0) {
      return ratioCmp;
    }
    final overdueCmp = mB.daysOverdue.compareTo(mA.daysOverdue);
    if (overdueCmp != 0) {
      return overdueCmp;
    }
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  });
  return matches;
});

final maintenanceSoonTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final matches = all.where((v) {
    return v.isActive &&
        v.kind == TaskKind.maintenance &&
        v.maintenance?.status == MaintenanceStatus.soon;
  }).toList();

  matches.sort((a, b) {
    final remA = a.maintenance?.daysRemaining ?? 0;
    final remB = b.maintenance?.daysRemaining ?? 0;
    final remCmp = remA.compareTo(remB);
    if (remCmp != 0) {
      return remCmp;
    }
    final prioCmp = b.priority.dbValue.compareTo(a.priority.dbValue);
    if (prioCmp != 0) {
      return prioCmp;
    }
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  });
  return matches;
});

final maintenanceFreshTaskViewsProvider = Provider<List<TaskView>>((ref) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final matches = all.where((v) {
    return v.isActive &&
        v.kind == TaskKind.maintenance &&
        v.maintenance?.status == MaintenanceStatus.fresh;
  }).toList();

  matches.sort((a, b) {
    final remA = a.maintenance?.daysRemaining ?? 0;
    final remB = b.maintenance?.daysRemaining ?? 0;
    final remCmp = remA.compareTo(remB);
    if (remCmp != 0) {
      return remCmp;
    }
    return a.task.title.toLowerCase().compareTo(b.task.title.toLowerCase());
  });
  return matches;
});

final allActiveMaintenanceTaskViewsProvider = Provider<List<TaskView>>((ref) {
  return [
    ...ref.watch(maintenanceOverdueTaskViewsProvider),
    ...ref.watch(maintenanceSoonTaskViewsProvider),
    ...ref.watch(maintenanceFreshTaskViewsProvider),
  ];
});

final todoActionCountProvider = Provider<int>((ref) {
  return ref.watch(dueAndOverdueDatedTaskViewsProvider).length +
      ref.watch(maintenanceOverdueTaskViewsProvider).length +
      ref.watch(maintenanceSoonTaskViewsProvider).length;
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
    if (v.effectiveDateIso == todayIso) {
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
  final today = LogicalDate.today(
    rolloverHour: ref.watch(dayRolloverHourProvider),
    clock: ref.watch(atlasClockProvider),
  );

  final upcoming = all.where((v) {
    if (!v.isActive || v.kind != TaskKind.dated) {
      return false;
    }
    final date = v.effectiveDate;
    return date != null && date > today;
  }).toList();

  upcoming.sort((a, b) {
    final cmp = (a.effectiveDateIso ?? '').compareTo(b.effectiveDateIso ?? '');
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

/// Contextual tasks for `TodayTab` (`dateIso`):
/// - Dated tasks due on `dateIso`, overdue Dated tasks when viewing today, and
///   Dated tasks completed on `dateIso`.
/// - Anytime & Maintenance tasks ONLY when completed on `dateIso` (active
///   Maintenance reminders live in Today's discreet collapsible card).
final dayPlanTaskViewsProvider =
    Provider.family<List<TaskView>, String>((ref, dateIso) {
  final all = ref.watch(allTaskViewsProvider).value ?? const <TaskView>[];
  final rolloverHour = ref.watch(dayRolloverHourProvider);
  final todayIso = LogicalDate.today(
    rolloverHour: rolloverHour,
    clock: ref.watch(atlasClockProvider),
  ).toIsoString();
  final isToday = dateIso == todayIso;

  bool completedOnDate(TaskView v) {
    if (v.status != TaskStatus.done) {
      return false;
    }
    final completedMs = v.task.completedAtUtc;
    if (completedMs == null) {
      return false;
    }
    return LogicalDate.fromDateTime(
          DateTime.fromMillisecondsSinceEpoch(completedMs),
          rolloverHour: rolloverHour,
        ).toIsoString() ==
        dateIso;
  }

  return all.where((v) {
    if (v.kind == TaskKind.dated) {
      if (v.effectiveDateIso == dateIso) {
        return true;
      }
      if (isToday && v.isOverdue) {
        return true;
      }
      return completedOnDate(v);
    }
    return completedOnDate(v);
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
    if (t.kind == TaskKind.dated && t.isActive && inRange(t.effectiveDateIso)) {
      taskDates.add(t.effectiveDateIso!);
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
