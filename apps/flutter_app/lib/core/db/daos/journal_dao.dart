import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/atlas_tables.dart';
import '../tables/journal_tables.dart';
import '../tables/log_node_tables.dart';
import '../tables/system_tables.dart';
import '../tables/task_tables.dart';

part 'journal_dao.g.dart';

@DriftAccessor(
  tables: [
    JournalDays,
    JournalConflicts,
    EntityLinks,
    LogNodes,
    LogSchemas,
    AtlasGoals,
    AtlasMilestones,
    AtlasEras,
    Tasks,
  ],
)
class JournalDao extends DatabaseAccessor<AppDatabase> with _$JournalDaoMixin {
  JournalDao(super.db);

  // ---------------------------------------------------------------------------
  // Journal Days (Sparse-on-Demand)
  // ---------------------------------------------------------------------------

  Stream<JournalDay?> watchJournalDay(String logicalDate) {
    final query = select(journalDays)
      ..where(
        (t) => t.logicalDate.equals(logicalDate) & t.deletedAtUtc.isNull(),
      );
    return query.watchSingleOrNull();
  }

  Future<JournalDay?> getJournalDay(
    String logicalDate, {
    bool includeDeleted = false,
  }) {
    final query = select(journalDays)
      ..where(
        (t) => includeDeleted
            ? t.logicalDate.equals(logicalDate)
            : (t.logicalDate.equals(logicalDate) & t.deletedAtUtc.isNull()),
      );
    return query.getSingleOrNull();
  }

  Future<void> upsertJournalDay(JournalDaysCompanion entry) {
    return into(journalDays).insertOnConflictUpdate(entry);
  }

  Future<int> updateJournalDayFields(
    String logicalDate,
    JournalDaysCompanion entry,
  ) {
    return (update(journalDays)..where((t) => t.logicalDate.equals(logicalDate)))
        .write(entry);
  }

  Stream<List<JournalDay>> watchRecentJournalDays({int limit = 12}) {
    final query = select(journalDays)
      ..where((t) => t.deletedAtUtc.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.logicalDate)])
      ..limit(limit);
    return query.watch();
  }

  Stream<List<String>> watchJournalDatesInRange(
    String startIso,
    String endIso,
  ) {
    final query = selectOnly(journalDays)
      ..addColumns([journalDays.logicalDate])
      ..where(
        journalDays.deletedAtUtc.isNull() &
            journalDays.logicalDate.isBiggerOrEqualValue(startIso) &
            journalDays.logicalDate.isSmallerOrEqualValue(endIso),
      )
      ..orderBy([OrderingTerm.asc(journalDays.logicalDate)]);
    return query.watch().map(
          (rows) => rows
              .map((row) => row.read(journalDays.logicalDate))
              .whereType<String>()
              .toList(growable: false),
        );
  }

  Stream<List<String>> watchLogDatesInRange(
    String startIso,
    String endIso,
  ) {
    final query = selectOnly(logNodes, distinct: true)
      ..addColumns([logNodes.logicalDate])
      ..where(
        logNodes.deletedAtUtc.isNull() &
            logNodes.logicalDate.isBiggerOrEqualValue(startIso) &
            logNodes.logicalDate.isSmallerOrEqualValue(endIso),
      )
      ..orderBy([OrderingTerm.asc(logNodes.logicalDate)]);
    return query.watch().map(
          (rows) => rows
              .map((row) => row.read(logNodes.logicalDate))
              .whereType<String>()
              .toList(growable: false),
        );
  }

  // ---------------------------------------------------------------------------
  // Offline Prose Conflicts
  // ---------------------------------------------------------------------------

  Stream<List<JournalConflict>> watchUnresolvedConflicts(String logicalDate) {
    final query = select(journalConflicts)
      ..where(
        (t) => t.logicalDate.equals(logicalDate) & t.resolvedAtUtc.isNull(),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.sourceHlc)]);
    return query.watch();
  }

  Future<JournalConflict?> getConflictById(String id) {
    final query = select(journalConflicts)..where((t) => t.id.equals(id));
    return query.getSingleOrNull();
  }

  Future<int> markConflictResolved(String id, int resolvedAtUtc) {
    return (update(journalConflicts)..where((t) => t.id.equals(id))).write(
      JournalConflictsCompanion(
        resolvedAtUtc: Value<int?>(resolvedAtUtc),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Entity Links & Target Validation
  // ---------------------------------------------------------------------------

  Future<List<EntityLink>> getInlineMentionLinksForDay(String logicalDate) {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('journal_day') &
            t.sourceId.equals(logicalDate) &
            t.linkKind.equals('inline_mention'),
      );
    return query.get();
  }

  Future<List<EntityLink>> getAllLiveLinksForDay(String logicalDate) {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('journal_day') &
            t.sourceId.equals(logicalDate),
      );
    return query.get();
  }

  Stream<List<EntityLink>> watchLinksForDay(String logicalDate) {
    final query = select(entityLinks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.sourceType.equals('journal_day') &
            t.sourceId.equals(logicalDate),
      );
    return query.watch();
  }

  Future<void> upsertEntityLink(EntityLinksCompanion entry) {
    return into(entityLinks).insertOnConflictUpdate(entry);
  }

  Future<int> updateEntityLinkFields(String id, EntityLinksCompanion entry) {
    return (update(entityLinks)..where((t) => t.id.equals(id))).write(entry);
  }

  Future<Set<String>> getExistingLiveGoalIds(Iterable<String> ids) async {
    final idList = ids.toSet().toList(growable: false);
    if (idList.isEmpty) {
      return const <String>{};
    }
    final query = selectOnly(atlasGoals)
      ..addColumns([atlasGoals.id])
      ..where(atlasGoals.deletedAtUtc.isNull() & atlasGoals.id.isIn(idList));
    final rows = await query.get();
    return rows.map((row) => row.read(atlasGoals.id)).whereType<String>().toSet();
  }

  Future<Set<String>> getExistingLiveMilestoneIds(Iterable<String> ids) async {
    final idList = ids.toSet().toList(growable: false);
    if (idList.isEmpty) {
      return const <String>{};
    }
    final query = selectOnly(atlasMilestones)
      ..addColumns([atlasMilestones.id])
      ..where(
        atlasMilestones.deletedAtUtc.isNull() & atlasMilestones.id.isIn(idList),
      );
    final rows = await query.get();
    return rows
        .map((row) => row.read(atlasMilestones.id))
        .whereType<String>()
        .toSet();
  }

  // ---------------------------------------------------------------------------
  // Day Context: Tasks & On This Day Echoes
  // ---------------------------------------------------------------------------

  Stream<List<TaskRow>> watchTasksForDate(String logicalDate) {
    final query = select(tasks)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            (t.scheduledDate.equals(logicalDate) |
                t.dueDate.equals(logicalDate)),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.status),
        (t) => OrderingTerm.desc(t.priority),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch();
  }

  Stream<List<JournalDay>> watchOnThisDayJournals({
    required String currentLogicalDate,
    required List<String> monthDaySuffixes,
  }) {
    if (monthDaySuffixes.isEmpty) {
      return Stream<List<JournalDay>>.value(const <JournalDay>[]);
    }
    final query = select(journalDays)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.logicalDate.isSmallerThanValue(currentLogicalDate) &
            const CustomExpression<String>('SUBSTR(logical_date, 6, 5)')
                .isIn(monthDaySuffixes),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.logicalDate)]);
    return query.watch();
  }

  Stream<List<LogNode>> watchOnThisDayLogNodes({
    required String currentLogicalDate,
    required List<String> monthDaySuffixes,
  }) {
    if (monthDaySuffixes.isEmpty) {
      return Stream<List<LogNode>>.value(const <LogNode>[]);
    }
    final query = select(logNodes)
      ..where(
        (t) =>
            t.deletedAtUtc.isNull() &
            t.status.isNotValue('canceled') &
            t.logicalDate.isSmallerThanValue(currentLogicalDate) &
            const CustomExpression<String>('SUBSTR(logical_date, 6, 5)')
                .isIn(monthDaySuffixes),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.logicalDate),
        (t) => OrderingTerm.desc(t.occurredAtUtc),
      ]);
    return query.watch();
  }
}
