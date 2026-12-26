import 'dart:convert';

import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import 'maintenance_engine.dart';
import 'recurrence_engine.dart';

/// Distinct lifecycle category for LifeOS tasks.
enum TaskKind {
  anytime('anytime', 'Anytime'),
  dated('dated', 'Dated'),
  maintenance('maintenance', 'Maintenance');

  const TaskKind(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static TaskKind fromDb(String raw) {
    return switch (raw) {
      'anytime' => TaskKind.anytime,
      'maintenance' => TaskKind.maintenance,
      _ => TaskKind.dated,
    };
  }

  /// Resolves the effective [TaskKind] for [row], falling back to
  /// [TaskKind.anytime] when a legacy or raw insert has no dates.
  static TaskKind resolveForRow(TaskRow row) {
    return switch (row.taskKind) {
      'maintenance' => TaskKind.maintenance,
      'anytime' => TaskKind.anytime,
      _ => (row.scheduledDate == null && row.dueDate == null)
          ? TaskKind.anytime
          : TaskKind.dated,
    };
  }
}

enum TaskStatus {
  inbox('inbox', 'Inbox'),
  todo('todo', 'To-Do'),
  done('done', 'Done'),
  canceled('canceled', 'Canceled');

  const TaskStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static TaskStatus fromDb(String raw) {
    return switch (raw) {
      'inbox' => TaskStatus.inbox,
      'todo' => TaskStatus.todo,
      'done' => TaskStatus.done,
      'canceled' => TaskStatus.canceled,
      _ => TaskStatus.todo,
    };
  }
}

enum TaskPriority {
  none(0, 'None'),
  low(1, 'Low'),
  medium(2, 'Medium'),
  high(3, 'High');

  const TaskPriority(this.dbValue, this.label);

  final int dbValue;
  final String label;

  static TaskPriority fromDb(int raw) {
    return switch (raw) {
      1 => TaskPriority.low,
      2 => TaskPriority.medium,
      3 => TaskPriority.high,
      _ => TaskPriority.none,
    };
  }
}

@immutable
class TaskChecklistItem {
  const TaskChecklistItem({
    required this.id,
    required this.text,
    this.done = false,
  });

  final String id;
  final String text;
  final bool done;

  TaskChecklistItem copyWith({
    String? id,
    String? text,
    bool? done,
  }) {
    return TaskChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      done: done ?? this.done,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'text': text,
        'done': done,
      };
}

List<TaskChecklistItem> parseChecklistJson(String raw) {
  if (raw.trim().isEmpty) {
    return const <TaskChecklistItem>[];
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return const <TaskChecklistItem>[];
    }
    final items = <TaskChecklistItem>[];
    for (final entry in decoded) {
      if (entry is! Map) {
        continue;
      }
      final id = entry['id'];
      final text = entry['text'];
      final done = entry['done'];
      if (id is String && text is String && text.trim().isNotEmpty) {
        items.add(
          TaskChecklistItem(
            id: id,
            text: text.trim(),
            done: done == true,
          ),
        );
      }
    }
    return items;
  } on FormatException {
    return const <TaskChecklistItem>[];
  }
}

String encodeChecklistJson(List<TaskChecklistItem> items) {
  return jsonEncode(items.map((e) => e.toJson()).toList(growable: false));
}

@immutable
class TaskGoalLinkRef {
  const TaskGoalLinkRef({
    required this.targetType,
    required this.targetId,
    required this.title,
    this.goalId,
  });

  final String targetType; // 'goal' | 'milestone'
  final String targetId;
  final String title;
  final String? goalId;
}

@immutable
class TaskView {
  const TaskView({
    required this.task,
    required this.kind,
    required this.status,
    required this.priority,
    required this.checklist,
    required this.recurrence,
    required this.linkedGoals,
    required this.effectiveDate,
    required this.isOverdue,
    required this.overdueDays,
    required this.isDueToday,
    required this.maintenance,
    required this.isRolledOver,
    required this.rolledOverDays,
    this.rolloverOriginDate,
    required this.isOverdueDue,
  });

  final TaskRow task;
  final TaskKind kind;
  final TaskStatus status;
  final TaskPriority priority;
  final List<TaskChecklistItem> checklist;
  final RecurrenceRule? recurrence;
  final List<TaskGoalLinkRef> linkedGoals;
  final LogicalDate? effectiveDate;
  final bool isOverdue;
  final int overdueDays;
  final bool isDueToday;
  final MaintenanceState? maintenance;
  final bool isRolledOver;
  final int rolledOverDays;
  final String? rolloverOriginDate;
  final bool isOverdueDue;

  bool get isActive => status == TaskStatus.inbox || status == TaskStatus.todo;

  String? get effectiveDateIso => effectiveDate?.toIsoString();

  int get completedChecklistCount => checklist.where((c) => c.done).length;
}

TaskView buildTaskView({
  required TaskRow task,
  required LogicalDate today,
  required List<TaskGoalLinkRef> links,
}) {
  final kind = TaskKind.resolveForRow(task);
  final status = TaskStatus.fromDb(task.status);
  final priority = TaskPriority.fromDb(task.priority);
  final isActive = status == TaskStatus.inbox || status == TaskStatus.todo;
  final scheduled = task.scheduledDate == null
      ? null
      : LogicalDate.tryParse(task.scheduledDate!);
  final original = task.originalScheduledDate == null
      ? null
      : LogicalDate.tryParse(task.originalScheduledDate!);
  final due = task.dueDate == null ? null : LogicalDate.tryParse(task.dueDate!);

  final effectiveDate = kind == TaskKind.dated ? (scheduled ?? due) : null;
  final isDueToday =
      kind == TaskKind.dated && isActive && effectiveDate == today;

  final MaintenanceState? maintenance;
  if (kind == TaskKind.maintenance) {
    final lastDone = task.lastCompletedDate == null
        ? null
        : LogicalDate.tryParse(task.lastCompletedDate!);
    maintenance = evaluateMaintenance(
      intervalDays: task.maintenanceIntervalDays ?? 30,
      overrideLeadDays: task.maintenanceLeadDays,
      lastCompletedDate: lastDone,
      today: today,
    );
  } else {
    maintenance = null;
  }

  final isRolledOver = kind == TaskKind.dated &&
      isActive &&
      task.autoRollover &&
      ((scheduled != null && scheduled < today) ||
          (original != null && original < (scheduled ?? today)));

  String? rolloverOriginDate;
  var rolledOverDays = 0;
  if (isRolledOver) {
    final origin = original ?? scheduled;
    if (origin != null) {
      rolloverOriginDate = origin.toIsoString();
      final diff = origin.daysUntil(today);
      rolledOverDays = diff > 0 ? diff : 0;
    }
  }

  final isOverdueDue =
      kind == TaskKind.dated && isActive && due != null && due < today;

  final bool isOverdue;
  final int overdueDays;
  switch (kind) {
    case TaskKind.anytime:
      isOverdue = false;
      overdueDays = 0;
    case TaskKind.dated:
      isOverdue = isActive && effectiveDate != null && effectiveDate < today;
      overdueDays = isOverdue ? effectiveDate.daysUntil(today) : 0;
    case TaskKind.maintenance:
      isOverdue =
          isActive && maintenance?.status == MaintenanceStatus.overdue;
      overdueDays = maintenance?.daysOverdue ?? 0;
  }

  return TaskView(
    task: task,
    kind: kind,
    status: status,
    priority: priority,
    checklist: parseChecklistJson(task.checklistJson),
    recurrence: RecurrenceRule.tryParse(task.recurrenceRrule),
    linkedGoals: links,
    effectiveDate: effectiveDate,
    isOverdue: isOverdue,
    overdueDays: overdueDays,
    isDueToday: isDueToday,
    maintenance: maintenance,
    isRolledOver: isRolledOver,
    rolledOverDays: rolledOverDays,
    rolloverOriginDate: rolloverOriginDate,
    isOverdueDue: isOverdueDue,
  );
}

@immutable
class CalendarDayBundle {
  const CalendarDayBundle({
    required this.date,
    required this.appointments,
    required this.tasks,
    required this.milestones,
  });

  final LogicalDate date;
  final List<LogNodeEntryView> appointments;
  final List<TaskView> tasks;
  final List<({AtlasMilestone milestone, AtlasGoal? goal})> milestones;

  bool get isEmpty =>
      appointments.isEmpty && tasks.isEmpty && milestones.isEmpty;
}
