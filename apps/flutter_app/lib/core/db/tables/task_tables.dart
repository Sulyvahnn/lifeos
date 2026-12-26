import 'package:drift/drift.dart';

@DataClassName('TaskRow')
@TableIndex(name: 'idx_tasks_status_scheduled', columns: {#status, #scheduledDate})
@TableIndex(name: 'idx_tasks_due_date', columns: {#dueDate})
@TableIndex(name: 'idx_tasks_kind_status', columns: {#taskKind, #status})
class Tasks extends Table {
  @override
  String get tableName => 'tasks';

  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get notesMd => text().named('notes_md').withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant('inbox'))();
  TextColumn get taskKind =>
      text().named('task_kind').withDefault(const Constant('dated'))();
  TextColumn get scheduledDate => text().named('scheduled_date').nullable()();
  TextColumn get originalScheduledDate =>
      text().named('original_scheduled_date').nullable()();
  TextColumn get dueDate => text().named('due_date').nullable()();
  IntColumn get dueTimeUtc => integer().named('due_time_utc').nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get checklistJson =>
      text().named('checklist_json').withDefault(const Constant('[]'))();
  TextColumn get recurrenceRrule => text().named('recurrence_rrule').nullable()();
  IntColumn get maintenanceIntervalDays =>
      integer().named('maintenance_interval_days').nullable()();
  IntColumn get maintenanceLeadDays =>
      integer().named('maintenance_lead_days').nullable()();
  TextColumn get lastCompletedDate =>
      text().named('last_completed_date').nullable()();
  BoolColumn get autoRollover =>
      boolean().named('auto_rollover').withDefault(const Constant(true))();
  IntColumn get reminderAtUtc => integer().named('reminder_at_utc').nullable()();
  IntColumn get completedAtUtc => integer().named('completed_at_utc').nullable()();
  BoolColumn get isPrivate =>
      boolean().named('is_private').withDefault(const Constant(false))();
  TextColumn get source => text().withDefault(const Constant('flutter-android'))();
  IntColumn get createdAtUtc => integer().named('created_at_utc')();
  TextColumn get updatedHlc => text().named('updated_hlc')();
  IntColumn get deletedAtUtc => integer().named('deleted_at_utc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
