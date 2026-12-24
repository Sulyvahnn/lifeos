import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/atlas_tables.dart';
import '../tables/log_node_tables.dart';
import '../tables/system_tables.dart';

part 'log_node_dao.g.dart';

@DriftAccessor(
  tables: [
    LogSchemas,
    LogSchemaVersions,
    LogNodes,
    EntityLinks,
    AtlasGoals,
    AtlasMilestones,
  ],
)
class LogNodeDao extends DatabaseAccessor<AppDatabase> with _$LogNodeDaoMixin {
  LogNodeDao(super.db);

  // ---------------------------------------------------------------------------
  // Schemas
  // ---------------------------------------------------------------------------

  Stream<List<LogSchema>> watchSchemas({bool includeArchived = false}) {
    final query = select(logSchemas)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return includeArchived ? live : (live & t.archivedAtUtc.isNull());
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.pinnedQuickAdd),
        (t) => OrderingTerm.asc(t.quickAddOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch();
  }

  Stream<List<LogSchema>> watchPinnedQuickAddSchemas() {
    final query = select(logSchemas)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.archivedAtUtc.isNull() &
            t.pinnedQuickAdd.equals(true),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.quickAddOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch();
  }

  Future<List<LogSchema>> getSchemas({bool includeArchived = false}) {
    final query = select(logSchemas)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return includeArchived ? live : (live & t.archivedAtUtc.isNull());
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.pinnedQuickAdd),
        (t) => OrderingTerm.asc(t.quickAddOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.get();
  }

  Stream<LogSchema?> watchSchemaById(String id) {
    final query = select(logSchemas)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.watchSingleOrNull();
  }

  Future<LogSchema?> getSchemaById(String id) {
    final query = select(logSchemas)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<LogSchema?> getSchemaBySlug(
    String slug, {
    bool includeDeleted = false,
  }) {
    final query = select(logSchemas)
      ..where(
        (t) => includeDeleted
            ? t.slug.equals(slug)
            : (t.slug.equals(slug) & t.deletedAtUtc.isNull()),
      );
    return query.getSingleOrNull();
  }

  Future<void> upsertSchema(LogSchemasCompanion entry) {
    return into(logSchemas).insertOnConflictUpdate(entry);
  }

  Future<int> updateSchemaFields(String id, LogSchemasCompanion entry) {
    return (update(logSchemas)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<int> nextQuickAddOrder() async {
    final maxExpr = logSchemas.quickAddOrder.max();
    final query = selectOnly(logSchemas)
      ..addColumns([maxExpr])
      ..where(logSchemas.deletedAtUtc.isNull());
    final row = await query.getSingle();
    final currentMax = row.read(maxExpr);
    return currentMax == null ? 0 : currentMax + 1;
  }

  // ---------------------------------------------------------------------------
  // Schema Versions
  // ---------------------------------------------------------------------------

  Stream<List<LogSchemaVersion>> watchAllSchemaVersions() {
    return select(logSchemaVersions).watch();
  }

  Stream<List<LogSchemaVersion>> watchVersionsForSchema(String schemaId) {
    final query = select(logSchemaVersions)
      ..where((t) => t.schemaId.equals(schemaId))
      ..orderBy([(t) => OrderingTerm.desc(t.version)]);
    return query.watch();
  }

  Future<LogSchemaVersion?> getSchemaVersion(String schemaId, int version) {
    final query = select(logSchemaVersions)
      ..where((t) => t.schemaId.equals(schemaId) & t.version.equals(version));
    return query.getSingleOrNull();
  }

  Future<LogSchemaVersion?> getLatestSchemaVersion(String schemaId) {
    final query = select(logSchemaVersions)
      ..where((t) => t.schemaId.equals(schemaId))
      ..orderBy([(t) => OrderingTerm.desc(t.version)])
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<void> upsertSchemaVersion(LogSchemaVersionsCompanion entry) {
    return into(logSchemaVersions).insertOnConflictUpdate(entry);
  }

  // ---------------------------------------------------------------------------
  // Log Nodes
  // ---------------------------------------------------------------------------

  Stream<List<LogNode>> watchLogNodesForDate(String logicalDate) {
    final query = select(logNodes)
      ..where(
        (t) => t.deletedAtUtc.isNull() & t.logicalDate.equals(logicalDate),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAtUtc),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch();
  }

  Stream<List<LogNode>> watchRecentLogNodes({int limit = 30}) {
    final query = select(logNodes)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.logicalDate),
        (t) => OrderingTerm.desc(t.occurredAtUtc),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(limit);
    return query.watch();
  }

  Stream<List<LogNode>> watchUpcomingAppointments(
    String fromLogicalDate, {
    int limit = 20,
  }) {
    final query = select(logNodes)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.nodeKind.equals('appointment') &
            t.status.equals('scheduled') &
            t.logicalDate.isBiggerOrEqualValue(fromLogicalDate),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.logicalDate),
        (t) => OrderingTerm.asc(t.occurredAtUtc),
      ])
      ..limit(limit);
    return query.watch();
  }

  Stream<List<LogNode>> watchLogNodesBySchema(String schemaId) {
    final query = select(logNodes)
      ..where((t) => t.deletedAtUtc.isNull() & t.schemaId.equals(schemaId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.logicalDate),
        (t) => OrderingTerm.desc(t.occurredAtUtc),
      ]);
    return query.watch();
  }

  Future<LogNode?> getLatestLogNodeForSchema(String schemaId) {
    final query = select(logNodes)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.schemaId.equals(schemaId) &
            t.encryptedPayload.isNull() &
            t.status.isNotValue('canceled'),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAtUtc),
        (t) => OrderingTerm.desc(t.createdAtUtc),
        (t) => OrderingTerm.desc(t.id),
      ])
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<List<String>> getRecentPayloadsForSchema(
    String schemaId, {
    int limit = 40,
  }) async {
    final query = selectOnly(logNodes)
      ..addColumns([logNodes.payloadJson])
      ..where(
        logNodes.deletedAtUtc.isNull() &
            logNodes.schemaId.equals(schemaId) &
            logNodes.encryptedPayload.isNull() &
            logNodes.status.isNotValue('canceled'),
      )
      ..orderBy([OrderingTerm.desc(logNodes.occurredAtUtc)])
      ..limit(limit);
    final rows = await query.get();
    return rows
        .map((row) => row.read(logNodes.payloadJson))
        .whereType<String>()
        .toList(growable: false);
  }

  Future<LogNode?> getLogNodeById(String id) {
    final query = select(logNodes)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Stream<LogNode?> watchLogNodeById(String id) {
    final query = select(logNodes)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.watchSingleOrNull();
  }

  Future<void> upsertLogNode(LogNodesCompanion entry) {
    return into(logNodes).insertOnConflictUpdate(entry);
  }

  Future<int> updateLogNodeFields(String id, LogNodesCompanion entry) {
    return (update(logNodes)..where((t) => t.id.equals(id))).write(entry);
  }

  // ---------------------------------------------------------------------------
  // Entity Links
  // ---------------------------------------------------------------------------

  Stream<List<EntityLink>> watchLinksForLogNode(String logNodeId) {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('log_node') &
            t.sourceId.equals(logNodeId),
      );
    return query.watch();
  }

  Future<List<EntityLink>> getLinksForLogNode(String logNodeId) {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('log_node') &
            t.sourceId.equals(logNodeId),
      );
    return query.get();
  }

  Future<void> upsertEntityLink(EntityLinksCompanion entry) {
    return into(entityLinks).insertOnConflictUpdate(entry);
  }

  Future<int> updateEntityLinkFields(String id, EntityLinksCompanion entry) {
    return (update(entityLinks)..where((t) => t.id.equals(id))).write(entry);
  }
}
