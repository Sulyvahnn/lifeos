import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/atlas_tables.dart';
import '../tables/log_node_tables.dart';
import '../tables/system_tables.dart';
import '../tables/task_tables.dart';

part 'plan_dao.g.dart';

@DriftAccessor(
  tables: [
    Tasks,
    NotificationStates,
    EntityLinks,
    LogNodes,
    LogSchemas,
    AtlasGoals,
    AtlasMilestones,
  ],
)
class PlanDao extends DatabaseAccessor<AppDatabase> with _$PlanDaoMixin {
  PlanDao(super.db);

  // ---------------------------------------------------------------------------
  // Tasks
  // ---------------------------------------------------------------------------

  Stream<List<TaskRow>> watchAllLiveTasks() {
    final query = select(tasks)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.status),
        (t) => OrderingTerm.desc(t.priority),
        (t) => OrderingTerm.asc(t.scheduledDate),
        (t) => OrderingTerm.asc(t.dueDate),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch();
  }

  Future<List<TaskRow>> getAllLiveTasks() {
    final query = select(tasks)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.status),
        (t) => OrderingTerm.desc(t.priority),
        (t) => OrderingTerm.asc(t.scheduledDate),
        (t) => OrderingTerm.asc(t.dueDate),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.get();
  }

  Future<TaskRow?> getTaskById(String id) {
    final query = select(tasks)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<void> upsertTask(TasksCompanion entry) {
    return into(tasks).insertOnConflictUpdate(entry);
  }

  Future<int> updateTaskFields(String id, TasksCompanion entry) {
    return (update(tasks)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<List<EntityLink>> getLinksForTask(String taskId) {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('task') &
            t.sourceId.equals(taskId),
      );
    return query.get();
  }

  Stream<List<EntityLink>> watchAllTaskLinks() {
    final query = select(entityLinks)
      ..where(
        (t) => t.deletedAtUtc.isNull() & t.sourceType.equals('task'),
      );
    return query.watch();
  }

  Future<void> upsertEntityLink(EntityLinksCompanion entry) {
    return into(entityLinks).insertOnConflictUpdate(entry);
  }

  Future<int> updateEntityLinkFields(String id, EntityLinksCompanion entry) {
    return (update(entityLinks)..where((t) => t.id.equals(id))).write(entry);
  }

  // ---------------------------------------------------------------------------
  // Calendar Appointments
  // ---------------------------------------------------------------------------

  Stream<List<LogNode>> watchAppointmentsInRange(
    String startIso,
    String endIso,
  ) {
    final query = select(logNodes)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.nodeKind.equals('appointment') &
            t.logicalDate.isBiggerOrEqualValue(startIso) &
            t.logicalDate.isSmallerOrEqualValue(endIso),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.logicalDate),
        (t) => OrderingTerm.asc(t.occurredAtUtc),
      ]);
    return query.watch();
  }

  Stream<List<LogNode>> watchAllLiveAppointments() {
    final query = select(logNodes)
      ..where(
        (t) => t.deletedAtUtc.isNull() & t.nodeKind.equals('appointment'),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.logicalDate),
        (t) => OrderingTerm.asc(t.occurredAtUtc),
      ]);
    return query.watch();
  }

  // ---------------------------------------------------------------------------
  // Notification State
  // ---------------------------------------------------------------------------

  Stream<List<NotificationStateRow>> watchActiveNotificationStates() {
    final query = select(notificationStates)
      ..where((t) => t.status.isIn(const <String>['scheduled', 'snoozed']))
      ..orderBy([(t) => OrderingTerm.asc(t.fireAtUtc)]);
    return query.watch();
  }

  Future<List<NotificationStateRow>> getActiveNotificationStates() {
    final query = select(notificationStates)
      ..where((t) => t.status.isIn(const <String>['scheduled', 'snoozed']))
      ..orderBy([(t) => OrderingTerm.asc(t.fireAtUtc)]);
    return query.get();
  }

  Future<NotificationStateRow?> getNotificationStateById(String id) {
    final query = select(notificationStates)..where((t) => t.id.equals(id));
    return query.getSingleOrNull();
  }

  Future<List<NotificationStateRow>> getNotificationStatesForEntity(
    String entityType,
    String entityId,
  ) {
    final query = select(notificationStates)
      ..where(
        (t) => t.entityType.equals(entityType) & t.entityId.equals(entityId),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.fireAtUtc)]);
    return query.get();
  }

  Future<void> upsertNotificationState(NotificationStatesCompanion entry) {
    return into(notificationStates).insertOnConflictUpdate(entry);
  }

  Future<int> updateNotificationStateFields(
    String id,
    NotificationStatesCompanion entry,
  ) {
    return (update(notificationStates)..where((t) => t.id.equals(id)))
        .write(entry);
  }
}
