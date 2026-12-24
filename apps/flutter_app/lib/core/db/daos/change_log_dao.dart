import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/system_tables.dart';

part 'change_log_dao.g.dart';

@DriftAccessor(tables: [ChangeLogEntries])
class ChangeLogDao extends DatabaseAccessor<AppDatabase>
    with _$ChangeLogDaoMixin {
  ChangeLogDao(super.db);

  /// Inserts a change-log entry and returns its monotonic local `seq`.
  Future<int> appendEntry(ChangeLogEntriesCompanion entry) {
    return into(changeLogEntries).insert(entry);
  }

  /// Fetches unsynced entries in monotonic sequence order.
  Future<List<ChangeLogEntry>> getUnsynced({int limit = 200}) {
    final query = select(changeLogEntries)
      ..where((row) => row.syncedAtUtc.isNull())
      ..orderBy([(row) => OrderingTerm.asc(row.seq)])
      ..limit(limit);
    return query.get();
  }

  /// Emits the live count of unsynced change-log rows.
  Stream<int> watchUnsyncedCount() {
    final countExpr = changeLogEntries.seq.count();
    final query = selectOnly(changeLogEntries)
      ..addColumns([countExpr])
      ..where(changeLogEntries.syncedAtUtc.isNull());
    return query.watchSingle().map((row) => row.read(countExpr) ?? 0);
  }

  /// Marks the given change-log sequence IDs as synced at [syncedAtUtc].
  Future<int> markSynced(List<int> seqs, int syncedAtUtc) {
    if (seqs.isEmpty) {
      return Future<int>.value(0);
    }
    return (update(changeLogEntries)..where((row) => row.seq.isIn(seqs))).write(
      ChangeLogEntriesCompanion(syncedAtUtc: Value<int?>(syncedAtUtc)),
    );
  }

  /// Returns all entries sharing [batchId] in sequence order (for batch Undo).
  Future<List<ChangeLogEntry>> getByBatchId(String batchId) {
    final query = select(changeLogEntries)
      ..where((row) => row.batchId.equals(batchId))
      ..orderBy([(row) => OrderingTerm.asc(row.seq)]);
    return query.get();
  }
}
