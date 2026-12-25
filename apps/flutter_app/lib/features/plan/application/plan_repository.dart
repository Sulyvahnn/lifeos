import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/notifications/notification_engine.dart';
import '../../../core/sync/change_log_writer.dart';
import '../../../core/sync/uuid_v7.dart';
import '../../../core/time/logical_date.dart';
import '../domain/recurrence_engine.dart';
import '../domain/task_models.dart';

/// Transactional repository managing clean To-Do Tasks (Inbox, Scheduled, Due,
/// Priority, Checklists, Auto-Rollover, deterministic RFC-5545 Recurrence),
/// Atlas goal links, local notification sync, and HLC `change_log` entries.
class PlanRepository {
  PlanRepository({
    required this._db,
    required this._changeLogWriter,
    required this._uuidV7,
    required this._notificationEngine,
    int Function()? nowMs,
    int Function()? rolloverHour,
  })  : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
        _rolloverHour = rolloverHour ?? (() => 0);

  final AppDatabase _db;
  final ChangeLogWriter _changeLogWriter;
  final UuidV7 _uuidV7;
  final NotificationEngine _notificationEngine;
  final int Function() _nowMs;
  final int Function() _rolloverHour;

  String get _source => _changeLogWriter.defaultSource;

  LogicalDate get _today => LogicalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(_nowMs()),
        rolloverHour: _rolloverHour(),
      );

  // ---------------------------------------------------------------------------
  // Create & Update
  // ---------------------------------------------------------------------------

  Future<TaskRow> createTask({
    required String title,
    String notesMd = '',
    String? scheduledDate,
    String? dueDate,
    int? dueTimeUtc,
    TaskPriority priority = TaskPriority.none,
    List<TaskChecklistItem> checklist = const <TaskChecklistItem>[],
    String? recurrenceRrule,
    bool autoRollover = true,
    int? reminderAtUtc,
    bool isPrivate = false,
    Set<String> linkedGoalIds = const <String>{},
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title is required.');
    }
    final normalizedScheduled = _normalizeOptionalDate(scheduledDate);
    final normalizedDue = _normalizeOptionalDate(dueDate);
    final canonicalRule = _normalizeRecurrence(recurrenceRrule);
    final status =
        normalizedScheduled == null ? TaskStatus.inbox : TaskStatus.todo;
    final checklistJson = encodeChecklistJson(checklist);
    final trimmedNotes = notesMd.trim();
    final now = _nowMs();
    final batchId = _uuidV7.generate();
    final id = _uuidV7.generate();

    final created = await _db.transaction(() async {
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'task',
        entityId: id,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': id,
          'title': trimmedTitle,
          'notes_md': trimmedNotes,
          'status': status.dbValue,
          'scheduled_date': normalizedScheduled,
          'original_scheduled_date': null,
          'due_date': normalizedDue,
          'due_time_utc': dueTimeUtc,
          'priority': priority.dbValue,
          'checklist_json': checklistJson,
          'recurrence_rrule': canonicalRule,
          'auto_rollover': autoRollover,
          'reminder_at_utc': reminderAtUtc,
          'completed_at_utc': null,
          'is_private': isPrivate,
          'source': _source,
          'created_at_utc': now,
          'deleted_at_utc': null,
        },
      );
      await _db.planDao.upsertTask(
        TasksCompanion.insert(
          id: id,
          title: trimmedTitle,
          notesMd: Value<String>(trimmedNotes),
          status: Value<String>(status.dbValue),
          scheduledDate: Value<String?>(normalizedScheduled),
          originalScheduledDate: const Value<String?>(null),
          dueDate: Value<String?>(normalizedDue),
          dueTimeUtc: Value<int?>(dueTimeUtc),
          priority: Value<int>(priority.dbValue),
          checklistJson: Value<String>(checklistJson),
          recurrenceRrule: Value<String?>(canonicalRule),
          autoRollover: Value<bool>(autoRollover),
          reminderAtUtc: Value<int?>(reminderAtUtc),
          completedAtUtc: const Value<int?>(null),
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          createdAtUtc: now,
          updatedHlc: hlc.serialize(),
        ),
      );

      await _reconcileGoalLinksInTx(
        taskId: id,
        desiredGoalIds: linkedGoalIds,
        now: now,
        batchId: batchId,
      );

      return (await _db.planDao.getTaskById(id))!;
    });

    await _notificationEngine.syncTaskReminder(created);
    return created;
  }

  Future<TaskRow> updateTask({
    required String id,
    required String title,
    String notesMd = '',
    String? scheduledDate,
    String? dueDate,
    int? dueTimeUtc,
    TaskPriority priority = TaskPriority.none,
    List<TaskChecklistItem> checklist = const <TaskChecklistItem>[],
    String? recurrenceRrule,
    bool autoRollover = true,
    int? reminderAtUtc,
    bool isPrivate = false,
    Set<String> linkedGoalIds = const <String>{},
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title is required.');
    }
    final normalizedScheduled = _normalizeOptionalDate(scheduledDate);
    final normalizedDue = _normalizeOptionalDate(dueDate);
    final canonicalRule = _normalizeRecurrence(recurrenceRrule);
    final checklistJson = encodeChecklistJson(checklist);
    final trimmedNotes = notesMd.trim();
    final now = _nowMs();
    final batchId = _uuidV7.generate();

    final updated = await _db.transaction(() async {
      final existing = await _db.planDao.getTaskById(id);
      if (existing == null) {
        throw StateError('Task not found: $id');
      }

      var nextOriginal = existing.originalScheduledDate;
      if (existing.scheduledDate != null &&
          normalizedScheduled != null &&
          normalizedScheduled.compareTo(existing.scheduledDate!) > 0) {
        nextOriginal ??= existing.scheduledDate;
      }

      final currentStatus = TaskStatus.fromDb(existing.status);
      final nextStatus = (currentStatus == TaskStatus.done ||
              currentStatus == TaskStatus.canceled)
          ? currentStatus
          : (normalizedScheduled == null ? TaskStatus.inbox : TaskStatus.todo);

      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'task',
        entityId: id,
        batchId: batchId,
        previousSnapshot: _taskSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'title': trimmedTitle,
          'notes_md': trimmedNotes,
          'status': nextStatus.dbValue,
          'scheduled_date': normalizedScheduled,
          'original_scheduled_date': nextOriginal,
          'due_date': normalizedDue,
          'due_time_utc': dueTimeUtc,
          'priority': priority.dbValue,
          'checklist_json': checklistJson,
          'recurrence_rrule': canonicalRule,
          'auto_rollover': autoRollover,
          'reminder_at_utc': reminderAtUtc,
          'is_private': isPrivate,
          'source': _source,
        },
      );

      await _db.planDao.updateTaskFields(
        id,
        TasksCompanion(
          title: Value<String>(trimmedTitle),
          notesMd: Value<String>(trimmedNotes),
          status: Value<String>(nextStatus.dbValue),
          scheduledDate: Value<String?>(normalizedScheduled),
          originalScheduledDate: Value<String?>(nextOriginal),
          dueDate: Value<String?>(normalizedDue),
          dueTimeUtc: Value<int?>(dueTimeUtc),
          priority: Value<int>(priority.dbValue),
          checklistJson: Value<String>(checklistJson),
          recurrenceRrule: Value<String?>(canonicalRule),
          autoRollover: Value<bool>(autoRollover),
          reminderAtUtc: Value<int?>(reminderAtUtc),
          isPrivate: Value<bool>(isPrivate),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );

      await _reconcileGoalLinksInTx(
        taskId: id,
        desiredGoalIds: linkedGoalIds,
        now: now,
        batchId: batchId,
      );

      return (await _db.planDao.getTaskById(id))!;
    });

    await _notificationEngine.syncTaskReminder(updated);
    return updated;
  }

  // ---------------------------------------------------------------------------
  // Completion, Recurrence Spawning, Checklists & Rollover
  // ---------------------------------------------------------------------------

  /// Marks [taskId] completed or reopened. When completing a recurring task,
  /// deterministically spawns and returns the next occurrence under the same
  /// `batchId` with reset checklist items, copied links, and shifted dates.
  Future<TaskRow?> toggleTaskCompleted(
    String taskId, {
    required bool completed,
  }) async {
    final now = _nowMs();
    final batchId = _uuidV7.generate();
    TaskRow? updatedTask;
    TaskRow? spawnedTask;

    await _db.transaction(() async {
      final existing = await _db.planDao.getTaskById(taskId);
      if (existing == null) {
        return;
      }
      final nextStatus = completed
          ? TaskStatus.done
          : (existing.scheduledDate == null ? TaskStatus.inbox : TaskStatus.todo);
      final completedAt = completed ? now : null;

      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'task',
        entityId: taskId,
        batchId: batchId,
        previousSnapshot: _taskSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'status': nextStatus.dbValue,
          'completed_at_utc': completedAt,
          'source': _source,
        },
      );
      await _db.planDao.updateTaskFields(
        taskId,
        TasksCompanion(
          status: Value<String>(nextStatus.dbValue),
          completedAtUtc: Value<int?>(completedAt),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
      updatedTask = await _db.planDao.getTaskById(taskId);

      if (completed) {
        final rule = RecurrenceRule.tryParse(existing.recurrenceRrule);
        if (rule != null) {
          spawnedTask = await _spawnNextRecurrenceInTx(
            completedTask: existing,
            rule: rule,
            now: now,
            batchId: batchId,
          );
        }
      }
    });

    if (updatedTask != null) {
      await _notificationEngine.syncTaskReminder(updatedTask!);
    }
    if (spawnedTask != null) {
      await _notificationEngine.syncTaskReminder(spawnedTask!);
    }
    return spawnedTask;
  }

  Future<TaskRow> _spawnNextRecurrenceInTx({
    required TaskRow completedTask,
    required RecurrenceRule rule,
    required int now,
    required String batchId,
  }) async {
    final anchor = (completedTask.scheduledDate == null
            ? null
            : LogicalDate.tryParse(completedTask.scheduledDate!)) ??
        (completedTask.dueDate == null
            ? null
            : LogicalDate.tryParse(completedTask.dueDate!)) ??
        _today;
    final nextScheduled = rule.nextOccurrence(anchor);
    final dayDelta = anchor.daysUntil(nextScheduled);

    String? nextDue;
    if (completedTask.dueDate != null) {
      final parsedDue = LogicalDate.tryParse(completedTask.dueDate!);
      if (parsedDue != null) {
        nextDue = parsedDue.addDays(dayDelta).toIsoString();
      }
    }
    final nextDueTimeUtc = completedTask.dueTimeUtc == null
        ? null
        : completedTask.dueTimeUtc! + dayDelta * Duration.millisecondsPerDay;
    final nextReminderUtc = completedTask.reminderAtUtc == null
        ? null
        : completedTask.reminderAtUtc! + dayDelta * Duration.millisecondsPerDay;

    final resetChecklist = parseChecklistJson(completedTask.checklistJson)
        .map((item) => item.copyWith(done: false))
        .toList(growable: false);
    final checklistJson = encodeChecklistJson(resetChecklist);
    final nextId = _uuidV7.generate();
    final canonicalRule = rule.toRruleString();

    final hlc = await _changeLogWriter.recordUpsert(
      entityType: 'task',
      entityId: nextId,
      batchId: batchId,
      fieldDeltas: <String, Object?>{
        'id': nextId,
        'title': completedTask.title,
        'notes_md': completedTask.notesMd,
        'status': 'todo',
        'scheduled_date': nextScheduled.toIsoString(),
        'original_scheduled_date': null,
        'due_date': nextDue,
        'due_time_utc': nextDueTimeUtc,
        'priority': completedTask.priority,
        'checklist_json': checklistJson,
        'recurrence_rrule': canonicalRule,
        'auto_rollover': completedTask.autoRollover,
        'reminder_at_utc': nextReminderUtc,
        'completed_at_utc': null,
        'is_private': completedTask.isPrivate,
        'source': _source,
        'created_at_utc': now,
        'deleted_at_utc': null,
      },
    );
    await _db.planDao.upsertTask(
      TasksCompanion.insert(
        id: nextId,
        title: completedTask.title,
        notesMd: Value<String>(completedTask.notesMd),
        status: const Value<String>('todo'),
        scheduledDate: Value<String?>(nextScheduled.toIsoString()),
        originalScheduledDate: const Value<String?>(null),
        dueDate: Value<String?>(nextDue),
        dueTimeUtc: Value<int?>(nextDueTimeUtc),
        priority: Value<int>(completedTask.priority),
        checklistJson: Value<String>(checklistJson),
        recurrenceRrule: Value<String?>(canonicalRule),
        autoRollover: Value<bool>(completedTask.autoRollover),
        reminderAtUtc: Value<int?>(nextReminderUtc),
        completedAtUtc: const Value<int?>(null),
        isPrivate: Value<bool>(completedTask.isPrivate),
        source: Value<String>(_source),
        createdAtUtc: now,
        updatedHlc: hlc.serialize(),
      ),
    );

    final existingLinks = await _db.planDao.getLinksForTask(completedTask.id);
    for (final link in existingLinks) {
      final linkId = _uuidV7.generate();
      final linkHlc = await _changeLogWriter.recordUpsert(
        entityType: 'entity_link',
        entityId: linkId,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': linkId,
          'source_type': 'task',
          'source_id': nextId,
          'target_type': link.targetType,
          'target_id': link.targetId,
          'link_kind': link.linkKind,
          'created_at_utc': now,
          'deleted_at_utc': null,
        },
      );
      await _db.planDao.upsertEntityLink(
        EntityLinksCompanion.insert(
          id: linkId,
          sourceType: 'task',
          sourceId: nextId,
          targetType: link.targetType,
          targetId: link.targetId,
          linkKind: Value<String>(link.linkKind),
          createdAtUtc: now,
          updatedHlc: linkHlc.serialize(),
        ),
      );
    }

    return (await _db.planDao.getTaskById(nextId))!;
  }

  Future<void> toggleChecklistItem(
    String taskId,
    String itemId, {
    required bool done,
  }) async {
    await _db.transaction(() async {
      final existing = await _db.planDao.getTaskById(taskId);
      if (existing == null) {
        return;
      }
      final updatedList = parseChecklistJson(existing.checklistJson)
          .map((item) => item.id == itemId ? item.copyWith(done: done) : item)
          .toList(growable: false);
      final encoded = encodeChecklistJson(updatedList);
      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'task',
        entityId: taskId,
        previousSnapshot: _taskSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'checklist_json': encoded,
          'source': _source,
        },
      );
      await _db.planDao.updateTaskFields(
        taskId,
        TasksCompanion(
          checklistJson: Value<String>(encoded),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
    });
  }

  Future<void> rescheduleTask(String taskId, String? nextScheduledDate) async {
    final normalizedNext = _normalizeOptionalDate(nextScheduledDate);
    TaskRow? updatedTask;

    await _db.transaction(() async {
      final existing = await _db.planDao.getTaskById(taskId);
      if (existing == null) {
        return;
      }
      var nextOriginal = existing.originalScheduledDate;
      if (existing.scheduledDate != null &&
          normalizedNext != null &&
          normalizedNext.compareTo(existing.scheduledDate!) > 0) {
        nextOriginal ??= existing.scheduledDate;
      }
      final currentStatus = TaskStatus.fromDb(existing.status);
      final nextStatus = (currentStatus == TaskStatus.done ||
              currentStatus == TaskStatus.canceled)
          ? currentStatus
          : (normalizedNext == null ? TaskStatus.inbox : TaskStatus.todo);

      final hlc = await _changeLogWriter.recordUpsert(
        entityType: 'task',
        entityId: taskId,
        previousSnapshot: _taskSnapshot(existing),
        fieldDeltas: <String, Object?>{
          'scheduled_date': normalizedNext,
          'original_scheduled_date': nextOriginal,
          'status': nextStatus.dbValue,
          'source': _source,
        },
      );
      await _db.planDao.updateTaskFields(
        taskId,
        TasksCompanion(
          scheduledDate: Value<String?>(normalizedNext),
          originalScheduledDate: Value<String?>(nextOriginal),
          status: Value<String>(nextStatus.dbValue),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
      updatedTask = await _db.planDao.getTaskById(taskId);
    });

    if (updatedTask != null) {
      await _notificationEngine.syncTaskReminder(updatedTask!);
    }
  }

  /// Explicitly materializes overdue `auto_rollover` tasks onto [today],
  /// preserving their original `scheduled_date` in `original_scheduled_date`.
  Future<int> rollOverOverdueTasksToDate(LogicalDate today) async {
    final todayIso = today.toIsoString();
    final batchId = _uuidV7.generate();
    var count = 0;

    await _db.transaction(() async {
      final all = await _db.planDao.getAllLiveTasks();
      for (final task in all) {
        if (!task.autoRollover) {
          continue;
        }
        if (task.status != 'inbox' && task.status != 'todo') {
          continue;
        }
        final sched = task.scheduledDate;
        if (sched == null || sched.compareTo(todayIso) >= 0) {
          continue;
        }
        final original = task.originalScheduledDate ?? sched;
        final hlc = await _changeLogWriter.recordUpsert(
          entityType: 'task',
          entityId: task.id,
          batchId: batchId,
          previousSnapshot: _taskSnapshot(task),
          fieldDeltas: <String, Object?>{
            'scheduled_date': todayIso,
            'original_scheduled_date': original,
            'status': 'todo',
            'source': _source,
          },
        );
        await _db.planDao.updateTaskFields(
          task.id,
          TasksCompanion(
            scheduledDate: Value<String?>(todayIso),
            originalScheduledDate: Value<String?>(original),
            status: const Value<String>('todo'),
            source: Value<String>(_source),
            updatedHlc: Value<String>(hlc.serialize()),
          ),
        );
        count += 1;
      }
    });
    return count;
  }

  Future<void> softDeleteTask(String taskId) async {
    final now = _nowMs();
    final batchId = _uuidV7.generate();
    TaskRow? deletedTask;

    await _db.transaction(() async {
      final existing = await _db.planDao.getTaskById(taskId);
      if (existing == null) {
        return;
      }
      final links = await _db.planDao.getLinksForTask(taskId);
      for (final link in links) {
        final linkHlc = await _changeLogWriter.recordDelete(
          entityType: 'entity_link',
          entityId: link.id,
          batchId: batchId,
          previousSnapshot: _entityLinkSnapshot(link),
        );
        await _db.planDao.updateEntityLinkFields(
          link.id,
          EntityLinksCompanion(
            deletedAtUtc: Value<int?>(now),
            updatedHlc: Value<String>(linkHlc.serialize()),
          ),
        );
      }

      final hlc = await _changeLogWriter.recordDelete(
        entityType: 'task',
        entityId: taskId,
        batchId: batchId,
        previousSnapshot: _taskSnapshot(existing),
      );
      await _db.planDao.updateTaskFields(
        taskId,
        TasksCompanion(
          deletedAtUtc: Value<int?>(now),
          source: Value<String>(_source),
          updatedHlc: Value<String>(hlc.serialize()),
        ),
      );
      deletedTask = existing.copyWith(deletedAtUtc: Value<int?>(now));
    });

    if (deletedTask != null) {
      await _notificationEngine.syncTaskReminder(deletedTask!);
    }
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Future<void> _reconcileGoalLinksInTx({
    required String taskId,
    required Set<String> desiredGoalIds,
    required int now,
    required String batchId,
  }) async {
    final existingLinks = await _db.planDao.getLinksForTask(taskId);
    final existingGoalLinks = <String, EntityLink>{
      for (final link in existingLinks)
        if (link.targetType == 'goal') link.targetId: link,
    };

    for (final entry in existingGoalLinks.entries) {
      if (!desiredGoalIds.contains(entry.key)) {
        final delHlc = await _changeLogWriter.recordDelete(
          entityType: 'entity_link',
          entityId: entry.value.id,
          batchId: batchId,
          previousSnapshot: _entityLinkSnapshot(entry.value),
        );
        await _db.planDao.updateEntityLinkFields(
          entry.value.id,
          EntityLinksCompanion(
            deletedAtUtc: Value<int?>(now),
            updatedHlc: Value<String>(delHlc.serialize()),
          ),
        );
      }
    }

    for (final goalId in desiredGoalIds) {
      if (existingGoalLinks.containsKey(goalId)) {
        continue;
      }
      final linkId = _uuidV7.generate();
      final linkHlc = await _changeLogWriter.recordUpsert(
        entityType: 'entity_link',
        entityId: linkId,
        batchId: batchId,
        fieldDeltas: <String, Object?>{
          'id': linkId,
          'source_type': 'task',
          'source_id': taskId,
          'target_type': 'goal',
          'target_id': goalId,
          'link_kind': 'manual',
          'created_at_utc': now,
          'deleted_at_utc': null,
        },
      );
      await _db.planDao.upsertEntityLink(
        EntityLinksCompanion.insert(
          id: linkId,
          sourceType: 'task',
          sourceId: taskId,
          targetType: 'goal',
          targetId: goalId,
          linkKind: const Value<String>('manual'),
          createdAtUtc: now,
          updatedHlc: linkHlc.serialize(),
        ),
      );
    }
  }

  String? _normalizeOptionalDate(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return LogicalDate.parse(trimmed).toIsoString();
  }

  String? _normalizeRecurrence(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final parsed = RecurrenceRule.tryParse(raw);
    if (parsed == null) {
      throw ArgumentError.value(
        raw,
        'recurrenceRrule',
        'Invalid recurrence rule.',
      );
    }
    return parsed.toRruleString();
  }

  Map<String, Object?> _taskSnapshot(TaskRow row) => <String, Object?>{
        'id': row.id,
        'title': row.title,
        'notes_md': row.notesMd,
        'status': row.status,
        'scheduled_date': row.scheduledDate,
        'original_scheduled_date': row.originalScheduledDate,
        'due_date': row.dueDate,
        'due_time_utc': row.dueTimeUtc,
        'priority': row.priority,
        'checklist_json': row.checklistJson,
        'recurrence_rrule': row.recurrenceRrule,
        'auto_rollover': row.autoRollover,
        'reminder_at_utc': row.reminderAtUtc,
        'completed_at_utc': row.completedAtUtc,
        'is_private': row.isPrivate,
        'source': row.source,
        'created_at_utc': row.createdAtUtc,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };

  Map<String, Object?> _entityLinkSnapshot(EntityLink row) => <String, Object?>{
        'id': row.id,
        'source_type': row.sourceType,
        'source_id': row.sourceId,
        'target_type': row.targetType,
        'target_id': row.targetId,
        'link_kind': row.linkKind,
        'created_at_utc': row.createdAtUtc,
        'updated_hlc': row.updatedHlc,
        'deleted_at_utc': row.deletedAtUtc,
      };
}
