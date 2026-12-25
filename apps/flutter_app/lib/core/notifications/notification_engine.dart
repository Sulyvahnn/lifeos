import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../sync/change_log_writer.dart';
import '../sync/uuid_v7.dart';
import 'notification_models.dart';
import 'notification_platform.dart';

/// Local exact-alarm notification engine synchronizing Drift `notification_state`
/// rows, HLC `change_log` entries, and Android `AlarmManager` schedules.
class NotificationEngine {
  NotificationEngine({
    required this._db,
    required this._changeLogWriter,
    required this._uuidV7,
    required this._platform,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AppDatabase _db;
  final ChangeLogWriter _changeLogWriter;
  final UuidV7 _uuidV7;
  final NotificationPlatformBridge _platform;
  final int Function() _nowMs;

  NotificationPlatformBridge get platform => _platform;

  /// Reconciles reminder state for a single task. Cancels existing scheduled
  /// alarms when completed, canceled, deleted, or reminder removed/past.
  Future<void> syncTaskReminder(TaskRow task) async {
    final now = _nowMs();
    final existingRows =
        await _db.planDao.getNotificationStatesForEntity('task', task.id);
    final isEligible = task.deletedAtUtc == null &&
        (task.status == 'inbox' || task.status == 'todo') &&
        task.reminderAtUtc != null &&
        task.reminderAtUtc! > now;

    if (!isEligible) {
      for (final row in existingRows) {
        if (row.status == 'scheduled' || row.status == 'snoozed') {
          final nextStatus = task.status == 'done' ? 'completed' : 'dismissed';
          await _setStateStatus(row, nextStatus);
          await _platform.cancelAlarm(stableAlarmIntId(row.id));
        }
      }
      return;
    }

    final fireAt = task.reminderAtUtc!;
    NotificationStateRow? primary;
    for (final row in existingRows) {
      if (row.occurrenceKey == 'default') {
        primary = row;
      } else if (row.status == 'scheduled' || row.status == 'snoozed') {
        await _setStateStatus(row, 'dismissed');
        await _platform.cancelAlarm(stableAlarmIntId(row.id));
      }
    }

    final stateRow = await _upsertScheduledState(
      existing: primary,
      entityType: 'task',
      entityId: task.id,
      occurrenceKey: 'default',
      fireAtUtc: fireAt,
    );

    await _platform.scheduleAlarm(
      ScheduledAlarmPayload(
        notificationId: stableAlarmIntId(stateRow.id),
        stateId: stateRow.id,
        entityType: 'task',
        entityId: task.id,
        title: task.title,
        body: task.notesMd.trim().isNotEmpty
            ? task.notesMd.trim()
            : 'LifeOS task reminder',
        fireAtUtc: fireAt,
      ),
    );
  }

  /// Reconciles reminder lead-time alarms for an Appointment `log_node`.
  Future<void> syncAppointmentReminders(LogNode node) async {
    final now = _nowMs();
    final existingRows =
        await _db.planDao.getNotificationStatesForEntity('log_node', node.id);
    final offsets = _parseOffsets(node.reminderOffsetsJson);
    final isEligible = node.deletedAtUtc == null &&
        node.nodeKind == 'appointment' &&
        node.status == 'scheduled' &&
        offsets.isNotEmpty;

    if (!isEligible) {
      for (final row in existingRows) {
        if (row.status == 'scheduled' || row.status == 'snoozed') {
          final nextStatus =
              node.status == 'completed' ? 'completed' : 'dismissed';
          await _setStateStatus(row, nextStatus);
          await _platform.cancelAlarm(stableAlarmIntId(row.id));
        }
      }
      return;
    }

    final specs = computeAppointmentReminderSpecs(
      occurredAtUtc: node.occurredAtUtc,
      offsetsMinutes: offsets,
    ).where((s) => s.fireAtUtc > now).toList(growable: false);
    final desiredByKey = {for (final s in specs) s.occurrenceKey: s};
    final existingByKey = {for (final r in existingRows) r.occurrenceKey: r};

    for (final row in existingRows) {
      if (!desiredByKey.containsKey(row.occurrenceKey) &&
          (row.status == 'scheduled' || row.status == 'snoozed')) {
        await _setStateStatus(row, 'dismissed');
        await _platform.cancelAlarm(stableAlarmIntId(row.id));
      }
    }

    final displayTitle = (node.title != null && node.title!.trim().isNotEmpty)
        ? node.title!.trim()
        : 'Upcoming appointment';

    for (final spec in specs) {
      final stateRow = await _upsertScheduledState(
        existing: existingByKey[spec.occurrenceKey],
        entityType: 'log_node',
        entityId: node.id,
        occurrenceKey: spec.occurrenceKey,
        fireAtUtc: spec.fireAtUtc,
      );
      final leadLabel = spec.offsetMinutes == 0
          ? 'Starting now'
          : 'In ${-spec.offsetMinutes} min';
      await _platform.scheduleAlarm(
        ScheduledAlarmPayload(
          notificationId: stableAlarmIntId(stateRow.id),
          stateId: stateRow.id,
          entityType: 'log_node',
          entityId: node.id,
          title: displayTitle,
          body: leadLabel,
          fireAtUtc: spec.fireAtUtc,
        ),
      );
    }
  }

  /// Schedules or dismisses morning check-in and evening journal nudges.
  Future<void> syncDailyRhythmNudges(DailyRhythmConfig config) async {
    final nowLocal = DateTime.fromMillisecondsSinceEpoch(_nowMs());

    await _syncSingleRhythm(
      entityId: 'morning_checkin',
      enabled: config.morningEnabled,
      hour: config.morningHour,
      minute: config.morningMinute,
      nowLocal: nowLocal,
      title: 'Morning check-in',
      body: 'Review today’s plan, appointments, and priorities.',
    );

    await _syncSingleRhythm(
      entityId: 'evening_journal',
      enabled: config.eveningEnabled,
      hour: config.eveningHour,
      minute: config.eveningMinute,
      nowLocal: nowLocal,
      title: 'Evening journal',
      body: 'Capture a quiet reflection on today before turning in.',
    );
  }

  Future<void> _syncSingleRhythm({
    required String entityId,
    required bool enabled,
    required int hour,
    required int minute,
    required DateTime nowLocal,
    required String title,
    required String body,
  }) async {
    final existingRows = await _db.planDao
        .getNotificationStatesForEntity('daily_rhythm', entityId);
    final existing = existingRows.isNotEmpty ? existingRows.first : null;

    if (!enabled) {
      for (final row in existingRows) {
        if (row.status == 'scheduled' || row.status == 'snoozed') {
          await _setStateStatus(row, 'dismissed');
          await _platform.cancelAlarm(stableAlarmIntId(row.id));
        }
      }
      return;
    }

    final fireAtUtc = computeNextDailyRhythmFireUtc(
      nowLocal: nowLocal,
      hour: hour,
      minute: minute,
    );
    final stateRow = await _upsertScheduledState(
      existing: existing,
      entityType: 'daily_rhythm',
      entityId: entityId,
      occurrenceKey: 'daily',
      fireAtUtc: fireAtUtc,
    );
    await _platform.scheduleAlarm(
      ScheduledAlarmPayload(
        notificationId: stableAlarmIntId(stateRow.id),
        stateId: stateRow.id,
        entityType: 'daily_rhythm',
        entityId: entityId,
        title: title,
        body: body,
        fireAtUtc: fireAtUtc,
        channelId: 'lifeos_rhythm',
      ),
    );
  }

  /// Re-pushes every future `scheduled`/`snoozed` row to the platform scheduler.
  Future<void> rescheduleAllActiveAlarms() async {
    final now = _nowMs();
    final active = await _db.planDao.getActiveNotificationStates();
    for (final row in active) {
      final fireAt = row.status == 'snoozed' && row.snoozedUntilUtc != null
          ? row.snoozedUntilUtc!
          : row.fireAtUtc;
      if (fireAt <= now) {
        continue;
      }
      String title = 'LifeOS reminder';
      String body = '';
      if (row.entityType == 'task') {
        final task = await _db.planDao.getTaskById(row.entityId);
        if (task == null) {
          continue;
        }
        title = task.title;
        body = task.notesMd.trim().isNotEmpty
            ? task.notesMd.trim()
            : 'LifeOS task reminder';
      } else if (row.entityType == 'log_node') {
        final node = await _db.logNodeDao.getLogNodeById(row.entityId);
        if (node == null) {
          continue;
        }
        title = (node.title != null && node.title!.trim().isNotEmpty)
            ? node.title!.trim()
            : 'Upcoming appointment';
        body = 'Scheduled appointment reminder';
      } else if (row.entityType == 'daily_rhythm') {
        if (row.entityId == 'morning_checkin') {
          title = 'Morning check-in';
          body = 'Review today’s plan, appointments, and priorities.';
        } else {
          title = 'Evening journal';
          body = 'Capture a quiet reflection on today before turning in.';
        }
      }

      await _platform.scheduleAlarm(
        ScheduledAlarmPayload(
          notificationId: stableAlarmIntId(row.id),
          stateId: row.id,
          entityType: row.entityType,
          entityId: row.entityId,
          title: title,
          body: body,
          fireAtUtc: fireAt,
          channelId: row.entityType == 'daily_rhythm'
              ? 'lifeos_rhythm'
              : 'lifeos_reminders',
        ),
      );
    }
  }

  /// Processes a notification shade action (`complete`, `snooze`, `dismiss`).
  Future<void> handleShadeAction({
    required String stateId,
    required String action,
    int? snoozeMinutes,
    Future<void> Function(String taskId)? onCompleteTask,
    Future<void> Function(String nodeId)? onCompleteAppointment,
  }) async {
    final row = await _db.planDao.getNotificationStateById(stateId);
    if (row == null) {
      return;
    }

    switch (action) {
      case 'complete':
        await _setStateStatus(row, 'completed');
        await _platform.cancelAlarm(stableAlarmIntId(row.id));
        if (row.entityType == 'task' && onCompleteTask != null) {
          await onCompleteTask(row.entityId);
        } else if (row.entityType == 'log_node' &&
            onCompleteAppointment != null) {
          await onCompleteAppointment(row.entityId);
        }
      case 'snooze':
        final minutes = (snoozeMinutes ?? 15).clamp(1, 24 * 60);
        final snoozedUntil = _nowMs() + minutes * Duration.millisecondsPerMinute;
        await _setStateStatus(row, 'snoozed', snoozedUntilUtc: snoozedUntil);
        await _platform.scheduleAlarm(
          ScheduledAlarmPayload(
            notificationId: stableAlarmIntId(row.id),
            stateId: row.id,
            entityType: row.entityType,
            entityId: row.entityId,
            title: await _resolveTitle(row),
            body: 'Snoozed reminder',
            fireAtUtc: snoozedUntil,
            channelId: row.entityType == 'daily_rhythm'
                ? 'lifeos_rhythm'
                : 'lifeos_reminders',
          ),
        );
      case 'dismiss':
        await _setStateStatus(row, 'dismissed');
        await _platform.cancelAlarm(stableAlarmIntId(row.id));
    }
  }

  Future<void> drainPendingShadeActions({
    Future<void> Function(String taskId)? onCompleteTask,
    Future<void> Function(String nodeId)? onCompleteAppointment,
  }) async {
    final pending = await _platform.consumePendingActions();
    for (final item in pending) {
      await handleShadeAction(
        stateId: item.stateId,
        action: item.action,
        snoozeMinutes: item.snoozeMinutes,
        onCompleteTask: onCompleteTask,
        onCompleteAppointment: onCompleteAppointment,
      );
    }
  }

  Future<String> _resolveTitle(NotificationStateRow row) async {
    if (row.entityType == 'task') {
      return (await _db.planDao.getTaskById(row.entityId))?.title ??
          'Task reminder';
    }
    if (row.entityType == 'log_node') {
      final t = (await _db.logNodeDao.getLogNodeById(row.entityId))?.title;
      return (t != null && t.trim().isNotEmpty) ? t.trim() : 'Appointment';
    }
    return row.entityId == 'morning_checkin'
        ? 'Morning check-in'
        : 'Evening journal';
  }

  Future<NotificationStateRow> _upsertScheduledState({
    required NotificationStateRow? existing,
    required String entityType,
    required String entityId,
    required String occurrenceKey,
    required int fireAtUtc,
  }) async {
    final id = existing?.id ?? _uuidV7.generate();
    final hlc = await _changeLogWriter.recordUpsert(
      entityType: 'notification_state',
      entityId: id,
      previousSnapshot: existing == null ? null : _snapshot(existing),
      fieldDeltas: <String, Object?>{
        'id': id,
        'entity_type': entityType,
        'entity_id': entityId,
        'occurrence_key': occurrenceKey,
        'fire_at_utc': fireAtUtc,
        'status': 'scheduled',
        'snoozed_until_utc': null,
      },
    );
    final companion = NotificationStatesCompanion.insert(
      id: id,
      entityType: entityType,
      entityId: entityId,
      occurrenceKey: occurrenceKey,
      fireAtUtc: fireAtUtc,
      status: const Value<String>('scheduled'),
      snoozedUntilUtc: const Value<int?>(null),
      updatedHlc: hlc.serialize(),
    );
    await _db.planDao.upsertNotificationState(companion);
    return (await _db.planDao.getNotificationStateById(id))!;
  }

  Future<void> _setStateStatus(
    NotificationStateRow existing,
    String status, {
    int? snoozedUntilUtc,
  }) async {
    final hlc = await _changeLogWriter.recordUpsert(
      entityType: 'notification_state',
      entityId: existing.id,
      previousSnapshot: _snapshot(existing),
      fieldDeltas: <String, Object?>{
        'status': status,
        'snoozed_until_utc': snoozedUntilUtc,
      },
    );
    await _db.planDao.updateNotificationStateFields(
      existing.id,
      NotificationStatesCompanion(
        status: Value<String>(status),
        snoozedUntilUtc: Value<int?>(snoozedUntilUtc),
        updatedHlc: Value<String>(hlc.serialize()),
      ),
    );
  }

  List<int> _parseOffsets(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const <int>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <int>[];
      }
      return decoded.whereType<int>().toList(growable: false);
    } on FormatException {
      return const <int>[];
    }
  }

  Map<String, Object?> _snapshot(NotificationStateRow row) => <String, Object?>{
        'id': row.id,
        'entity_type': row.entityType,
        'entity_id': row.entityId,
        'occurrence_key': row.occurrenceKey,
        'fire_at_utc': row.fireAtUtc,
        'status': row.status,
        'snoozed_until_utc': row.snoozedUntilUtc,
        'updated_hlc': row.updatedHlc,
      };
}
