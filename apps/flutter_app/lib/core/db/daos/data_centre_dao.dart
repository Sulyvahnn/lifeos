import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/atlas_tables.dart';
import '../tables/journal_tables.dart';
import '../tables/log_node_tables.dart';
import '../tables/system_tables.dart';
import '../tables/task_tables.dart';

part 'data_centre_dao.g.dart';

@DriftAccessor(
  tables: [
    SavedViews,
    LogNodes,
    LogSchemas,
    LogSchemaVersions,
    AtlasEras,
    AtlasGoals,
    AtlasMilestones,
    AtlasRegions,
    JournalDays,
    Tasks,
    EntityLinks,
  ],
)
class DataCentreDao extends DatabaseAccessor<AppDatabase>
    with _$DataCentreDaoMixin {
  DataCentreDao(super.db);

  // ---------------------------------------------------------------------------
  // Saved Views
  // ---------------------------------------------------------------------------

  Stream<List<SavedView>> watchSavedViews({String? viewKind}) {
    final query = select(savedViews)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return viewKind == null ? live : (live & t.viewKind.equals(viewKind));
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch();
  }

  Future<List<SavedView>> getSavedViews({String? viewKind}) {
    final query = select(savedViews)
      ..where((t) {
        final live = t.deletedAtUtc.isNull();
        return viewKind == null ? live : (live & t.viewKind.equals(viewKind));
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.get();
  }

  Future<SavedView?> getSavedViewById(String id) {
    final query = select(savedViews)
      ..where((t) => t.id.equals(id) & t.deletedAtUtc.isNull());
    return query.getSingleOrNull();
  }

  Future<void> upsertSavedView(SavedViewsCompanion entry) {
    return into(savedViews).insertOnConflictUpdate(entry);
  }

  Future<int> updateSavedViewFields(String id, SavedViewsCompanion entry) {
    return (update(savedViews)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<int> nextSavedViewSortOrder() async {
    final maxExpr = savedViews.sortOrder.max();
    final query = selectOnly(savedViews)
      ..addColumns([maxExpr])
      ..where(savedViews.deletedAtUtc.isNull());
    final row = await query.getSingle();
    final currentMax = row.read(maxExpr);
    return currentMax == null ? 0 : currentMax + 1;
  }

  // ---------------------------------------------------------------------------
  // Data Centre & Timeline Streams / Batch Helpers
  // ---------------------------------------------------------------------------

  Stream<List<LogNode>> watchAllLiveLogNodes() {
    final query = select(logNodes)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.logicalDate),
        (t) => OrderingTerm.desc(t.occurredAtUtc),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch();
  }

  Stream<List<JournalDay>> watchAllLiveJournalDays() {
    final query = select(journalDays)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.logicalDate)]);
    return query.watch();
  }

  Stream<List<EntityLink>> watchAllLiveLogNodeGoalLinks() {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('log_node') &
            t.targetType.equals('goal'),
      );
    return query.watch();
  }

  Future<List<LogNode>> getLiveLogNodesByIds(List<String> ids) {
    if (ids.isEmpty) {
      return Future<List<LogNode>>.value(const <LogNode>[]);
    }
    final query = select(logNodes)
      ..where((t) => t.deletedAtUtc.isNull() & t.id.isIn(ids));
    return query.get();
  }

  Future<List<EntityLink>> getLiveLinksForLogNodes(List<String> nodeIds) {
    if (nodeIds.isEmpty) {
      return Future<List<EntityLink>>.value(const <EntityLink>[]);
    }
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('log_node') &
            t.sourceId.isIn(nodeIds),
      );
    return query.get();
  }
}
