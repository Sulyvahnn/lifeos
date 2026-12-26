import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/notifications/notification_engine.dart';
import 'package:lifeos_app/core/notifications/notification_models.dart';
import 'package:lifeos_app/core/notifications/notification_platform.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/plan/application/plan_repository.dart';
import 'package:lifeos_app/features/plan/domain/task_models.dart';

class _FakeNotificationPlatform implements NotificationPlatformBridge {
  final List<ScheduledAlarmPayload> scheduled = <ScheduledAlarmPayload>[];
  final List<int> canceled = <int>[];
  final List<PendingNotificationAction> pending = <PendingNotificationAction>[];

  @override
  bool get isSupported => true;

  @override
  Future<bool> hasNotificationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<bool> openExactAlarmSettings() async => true;

  @override
  Future<bool> scheduleAlarm(ScheduledAlarmPayload payload) async {
    scheduled.add(payload);
    return true;
  }

  @override
  Future<void> cancelAlarm(int notificationId) async {
    canceled.add(notificationId);
  }

  @override
  Future<List<PendingNotificationAction>> consumePendingActions() async {
    final copy = List<PendingNotificationAction>.from(pending);
    pending.clear();
    return copy;
  }

  @override
  void listenForActions(void Function(PendingNotificationAction action) onAction) {}

  @override
  void dispose() {}
}

void main() {
  late AppDatabase db;
  late DateTime fixedNow;
  late HlcClock hlcClock;
  late ChangeLogWriter changeLogWriter;
  late UuidV7 uuidV7;
  late _FakeNotificationPlatform notifPlatform;
  late NotificationEngine notifEngine;
  late PlanRepository repo;

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 24, 12, 0);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    hlcClock = HlcClock(
      nodeId: 'test-device',
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    uuidV7 = UuidV7(nowMs: () => fixedNow.millisecondsSinceEpoch);
    changeLogWriter = ChangeLogWriter(
      dao: db.changeLogDao,
      clock: hlcClock,
      uuidV7: uuidV7,
    );
    notifPlatform = _FakeNotificationPlatform();
    notifEngine = NotificationEngine(
      db: db,
      changeLogWriter: changeLogWriter,
      uuidV7: uuidV7,
      platform: notifPlatform,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    repo = PlanRepository(
      db: db,
      changeLogWriter: changeLogWriter,
      uuidV7: uuidV7,
      notificationEngine: notifEngine,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('supports Inbox vs Scheduled CRUD, checklist toggle, FTS privacy, and soft delete', () async {
    final inbox = await repo.createTask(
      title: 'Sketch patio planter',
      notesMd: 'Cedar boxes with drip line',
      isPrivate: true,
    );
    expect(inbox.status, 'inbox');
    expect(inbox.scheduledDate, isNull);

    final reminderMs = fixedNow.add(const Duration(hours: 2)).millisecondsSinceEpoch;
    final scheduled = await repo.createTask(
      title: 'Submit board packet',
      scheduledDate: '2026-12-24',
      priority: TaskPriority.high,
      checklist: const [
        TaskChecklistItem(id: 'c1', text: 'Verify contrast'),
        TaskChecklistItem(id: 'c2', text: 'Export PDF'),
      ],
      reminderAtUtc: reminderMs,
    );
    expect(scheduled.status, 'todo');
    expect(notifPlatform.scheduled.length, 1);

    await repo.toggleChecklistItem(scheduled.id, 'c1', done: true);
    final updated = (await db.planDao.getTaskById(scheduled.id))!;
    final parsedChecklist = parseChecklistJson(updated.checklistJson);
    expect(parsedChecklist[0].done, isTrue);
    expect(parsedChecklist[1].done, isFalse);

    // Privacy filtering in FTS5.
    expect(await db.searchDao.search('planter', includePrivate: false), isEmpty);
    expect(await db.searchDao.search('planter', includePrivate: true), isNotEmpty);

    await repo.softDeleteTask(scheduled.id);
    expect(await db.planDao.getTaskById(scheduled.id), isNull);
    expect(notifPlatform.canceled, isNotEmpty);
    expect(await db.searchDao.search('packet', includePrivate: true), isEmpty);
  });

  test('rollOverOverdueTasksToDate preserves originalScheduledDate and view flags rolled-over status', () async {
    final overdue = await repo.createTask(
      title: 'Mail tax form',
      scheduledDate: '2026-12-22',
      autoRollover: true,
    );
    final viewBefore = buildTaskView(
      task: overdue,
      today: LogicalDate(2026, 12, 24),
      links: const [],
    );
    expect(viewBefore.isRolledOver, isTrue);
    expect(viewBefore.rolledOverDays, 2);

    final count = await repo.rollOverOverdueTasksToDate(LogicalDate(2026, 12, 24));
    expect(count, 1);
    final rolled = (await db.planDao.getTaskById(overdue.id))!;
    expect(rolled.scheduledDate, '2026-12-24');
    expect(rolled.originalScheduledDate, '2026-12-22');
  });

  test('completing a recurring task spawns next occurrence with reset checklist, copied links, and shifted reminder', () async {
    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'reg-fit',
            name: 'Fitness',
            updatedHlc: hlcClock.tick().serialize(),
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-run',
            regionId: 'reg-fit',
            title: 'Run 500 km',
            updatedHlc: hlcClock.tick().serialize(),
          ),
        );

    final reminderMs = fixedNow.add(const Duration(hours: 3)).millisecondsSinceEpoch;
    final original = await repo.createTask(
      title: 'Mobility routine',
      scheduledDate: '2026-12-24', // Thursday
      dueDate: '2026-12-24',
      priority: TaskPriority.medium,
      checklist: const [
        TaskChecklistItem(id: 'm1', text: 'Calves', done: true),
        TaskChecklistItem(id: 'm2', text: 'Hips', done: false),
      ],
      recurrenceRrule: 'FREQ=WEEKLY;BYDAY=TU,TH,SA',
      reminderAtUtc: reminderMs,
      linkedGoalIds: const {'goal-run'},
    );

    notifPlatform.scheduled.clear();
    notifPlatform.canceled.clear();

    final spawned = await repo.toggleTaskCompleted(original.id, completed: true);
    expect(spawned, isNotNull);
    expect(spawned!.scheduledDate, '2026-12-26'); // Saturday (+2 days)
    expect(spawned.dueDate, '2026-12-26');
    expect(
      spawned.reminderAtUtc,
      reminderMs + 2 * Duration.millisecondsPerDay,
    );
    expect(spawned.status, 'todo');

    final resetChecklist = parseChecklistJson(spawned.checklistJson);
    expect(resetChecklist.every((c) => !c.done), isTrue);

    final copiedLinks = await db.planDao.getLinksForTask(spawned.id);
    expect(copiedLinks.map((l) => l.targetId), ['goal-run']);

    // Old reminder canceled, new occurrence scheduled.
    expect(notifPlatform.canceled, isNotEmpty);
    expect(notifPlatform.scheduled.any((s) => s.entityId == spawned.id), isTrue);
  });

  test('NotificationEngine handles appointment reminders and shade Complete/Snooze/Dismiss actions', () async {
    await db.into(db.logSchemas).insert(
          LogSchemasCompanion.insert(
            id: 'schema-appt',
            slug: 'appointment',
            name: 'Appointment',
            nodeKind: const Value('appointment'),
            updatedHlc: hlcClock.tick().serialize(),
          ),
        );
    final apptMs = fixedNow.add(const Duration(days: 2)).millisecondsSinceEpoch;
    await db.into(db.logNodes).insert(
          LogNodesCompanion.insert(
            id: 'appt-1',
            schemaId: 'schema-appt',
            schemaVersion: 1,
            nodeKind: const Value('appointment'),
            logicalDate: '2026-12-26',
            occurredAtUtc: apptMs,
            status: const Value('scheduled'),
            title: const Value('Dentist'),
            reminderOffsetsJson: const Value('[-60,-15]'),
            createdAtUtc: fixedNow.millisecondsSinceEpoch,
            updatedHlc: hlcClock.tick().serialize(),
          ),
        );
    final node = (await db.logNodeDao.getLogNodeById('appt-1'))!;
    await notifEngine.syncAppointmentReminders(node);
    final states = await db.planDao.getNotificationStatesForEntity('log_node', 'appt-1');
    expect(states.length, 2);
    expect(notifPlatform.scheduled.length, 2);

    // Snooze first notification.
    await notifEngine.handleShadeAction(
      stateId: states[0].id,
      action: 'snooze',
      snoozeMinutes: 15,
    );
    final snoozed = (await db.planDao.getNotificationStateById(states[0].id))!;
    expect(snoozed.status, 'snoozed');
    expect(snoozed.snoozedUntilUtc, isNotNull);

    // Dismiss second notification.
    await notifEngine.handleShadeAction(
      stateId: states[1].id,
      action: 'dismiss',
    );
    final dismissed = (await db.planDao.getNotificationStateById(states[1].id))!;
    expect(dismissed.status, 'dismissed');

    // Complete task via drainPendingShadeActions.
    final task = await repo.createTask(
      title: 'Water plants',
      scheduledDate: '2026-12-24',
      reminderAtUtc: fixedNow.add(const Duration(hours: 1)).millisecondsSinceEpoch,
    );
    final taskState =
        (await db.planDao.getNotificationStatesForEntity('task', task.id)).first;
    notifPlatform.pending.add(
      PendingNotificationAction(stateId: taskState.id, action: 'complete'),
    );
    String? completedTaskId;
    await notifEngine.drainPendingShadeActions(
      onCompleteTask: (id) async {
        completedTaskId = id;
        await repo.toggleTaskCompleted(id, completed: true);
      },
    );
    expect(completedTaskId, task.id);
    expect((await db.planDao.getTaskById(task.id))!.status, 'done');
  });

  test('supports Anytime, Dated, and Maintenance CRUD, validation, completion spawning, undo, and reschedule conversion', () async {
    // Maintenance requires interval >= 1.
    await expectLater(
      () => repo.createTask(
        title: 'Bad interval',
        kind: TaskKind.maintenance,
        maintenanceIntervalDays: 0,
      ),
      throwsArgumentError,
    );

    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'reg-home',
            name: 'Home',
            updatedHlc: hlcClock.tick().serialize(),
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-home',
            regionId: 'reg-home',
            title: 'Calm House',
            updatedHlc: hlcClock.tick().serialize(),
          ),
        );

    final maint = await repo.createTask(
      title: 'Catch up with Sam',
      kind: TaskKind.maintenance,
      maintenanceIntervalDays: 21,
      maintenanceLeadDays: 7,
      lastCompletedDate: '2026-12-01', // 23d ago on 2026-12-24 -> 2d overdue
      checklist: const [
        TaskChecklistItem(id: 's1', text: 'Pick cafe', done: true),
      ],
      linkedGoalIds: const {'goal-home'},
    );
    expect(maint.taskKind, 'maintenance');
    expect(maint.status, 'todo');
    expect(maint.scheduledDate, isNull);
    expect(maint.reminderAtUtc, isNull);

    final maintView = buildTaskView(
      task: maint,
      today: LogicalDate(2026, 12, 24),
      links: const [],
    );
    expect(maintView.isOverdue, isTrue);
    expect(maintView.overdueDays, 2);
    expect(maintView.maintenance!.effectiveLeadDays, 7);

    // Completing spawns a fresh active maintenance row reset to today.
    final spawned = await repo.toggleTaskCompleted(maint.id, completed: true);
    expect(spawned, isNotNull);
    expect(spawned!.taskKind, 'maintenance');
    expect(spawned.lastCompletedDate, '2026-12-24');
    expect(spawned.maintenanceIntervalDays, 21);
    expect(spawned.maintenanceLeadDays, 7);
    expect(spawned.status, 'todo');
    expect(parseChecklistJson(spawned.checklistJson).single.done, isFalse);
    expect(
      (await db.planDao.getLinksForTask(spawned.id)).map((l) => l.targetId),
      ['goal-home'],
    );
    expect((await db.planDao.getTaskById(maint.id))!.status, 'done');

    // Undo restores original row and soft-deletes spawned replacement.
    await repo.undoSpawnedCompletion(
      completedTaskId: maint.id,
      spawnedTaskId: spawned.id,
    );
    expect(await db.planDao.getTaskById(spawned.id), isNull);
    final reopened = (await db.planDao.getTaskById(maint.id))!;
    expect(reopened.status, 'todo');
    expect(reopened.completedAtUtc, isNull);
    expect(reopened.lastCompletedDate, '2026-12-01');

    // Reschedule converts Anytime <-> Dated cleanly.
    final anytime = await repo.createTask(
      title: 'Sort old photos',
      kind: TaskKind.anytime,
    );
    expect(anytime.taskKind, 'anytime');
    expect(anytime.status, 'inbox');

    await repo.rescheduleTask(anytime.id, '2026-12-25');
    final nowDated = (await db.planDao.getTaskById(anytime.id))!;
    expect(nowDated.taskKind, 'dated');
    expect(nowDated.status, 'todo');
    expect(nowDated.scheduledDate, '2026-12-25');

    await repo.rescheduleTask(anytime.id, null);
    final backAnytime = (await db.planDao.getTaskById(anytime.id))!;
    expect(backAnytime.taskKind, 'anytime');
    expect(backAnytime.status, 'inbox');
    expect(backAnytime.scheduledDate, isNull);
  });
}
