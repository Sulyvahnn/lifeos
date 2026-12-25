import 'dart:convert';

import 'package:meta/meta.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/logical_date.dart';
import '../../log_nodes/domain/log_schema_models.dart';
import 'recurrence_engine.dart';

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
    required this.status,
    required this.priority,
    required this.checklist,
    required this.recurrence,
    required this.linkedGoals,
    required this.isRolledOver,
    required this.rolledOverDays,
    this.rolloverOriginDate,
    required this.isOverdueDue,
  });

  final TaskRow task;
  final TaskStatus status;
  final TaskPriority priority;
  final List<TaskChecklistItem> checklist;
  final RecurrenceRule? recurrence;
  final List<TaskGoalLinkRef> linkedGoals;
  final bool isRolledOver;
  final int rolledOverDays;
  final String? rolloverOriginDate;
  final bool isOverdueDue;

  bool get isActive => status == TaskStatus.inbox || status == TaskStatus.todo;

  int get completedChecklistCount => checklist.where((c) => c.done).length;
}

TaskView buildTaskView({
  required TaskRow task,
  required LogicalDate today,
  required List<TaskGoalLinkRef> links,
}) {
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

  final isRolledOver = isActive &&
      task.autoRollover &&
      ((scheduled != null && scheduled < today) ||
          (original != null &&
              original < (scheduled ?? today)));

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

  final isOverdueDue = isActive && due != null && due < today;

  return TaskView(
    task: task,
    status: status,
    priority: priority,
    checklist: parseChecklistJson(task.checklistJson),
    recurrence: RecurrenceRule.tryParse(task.recurrenceRrule),
    linkedGoals: links,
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
