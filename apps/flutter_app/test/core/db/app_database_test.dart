import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/db/daos/search_dao.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';

void main() {
  late AppDatabase db;
  late HlcClock clock;
  late UuidV7 uuid;
  late ChangeLogWriter writer;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(nodeId: 'test-device', nowMs: () => 1766581200000);
    uuid = UuidV7(nowMs: () => 1766581200000);
    writer = ChangeLogWriter(dao: db.changeLogDao, clock: clock, uuidV7: uuid);
  });

  tearDown(() async {
    await db.close();
  });

  test('creates all 16 tables, fts_search virtual table, and enables foreign keys', () async {
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    final tableRows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        )
        .get();
    final names = tableRows.map((row) => row.read<String>('name')).toSet();

    const expectedTables = <String>{
      'atlas_regions',
      'atlas_eras',
      'atlas_goals',
      'atlas_milestones',
      'journal_days',
      'journal_conflicts',
      'log_schemas',
      'log_schema_versions',
      'log_nodes',
      'tasks',
      'entity_links',
      'change_log',
      'mcp_staged_proposals',
      'notification_state',
      'saved_views',
      'app_preferences',
      'fts_search',
    };
    expect(names.containsAll(expectedTables), isTrue);
  });

  test('supports CRUD round-trips across all table groups and enforces FKs', () async {
    final hlc = clock.tick().serialize();
    const now = 1766581200000;

    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'region-1',
            name: 'Health',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasEras).insert(
          AtlasErasCompanion.insert(
            id: 'era-1',
            title: 'Builder Era',
            startDate: '2026-01-01',
            regionId: const Value('region-1'),
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-1',
            regionId: 'region-1',
            title: 'Run a Marathon',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasMilestones).insert(
          AtlasMilestonesCompanion.insert(
            id: 'ms-1',
            goalId: 'goal-1',
            title: 'First 10K',
            updatedHlc: hlc,
          ),
        );

    await db.into(db.journalDays).insert(
          JournalDaysCompanion.insert(
            logicalDate: '2026-12-24',
            bodyMd: const Value('Steady progress toward my marathon.'),
            createdAtUtc: now,
            updatedAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.journalConflicts).insert(
          JournalConflictsCompanion.insert(
            id: 'conflict-1',
            logicalDate: '2026-12-24',
            conflictingBodyMd: 'Offline alternate draft',
            sourceDevice: 'other-device',
            sourceHlc: hlc,
          ),
        );

    await db.into(db.logSchemas).insert(
          LogSchemasCompanion.insert(
            id: 'schema-sleep',
            slug: 'sleep',
            name: 'Sleep',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.logSchemaVersions).insert(
          LogSchemaVersionsCompanion.insert(
            schemaId: 'schema-sleep',
            version: 1,
            definitionJson: '{"fields":[]}',
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.logNodes).insert(
          LogNodesCompanion.insert(
            id: 'node-1',
            schemaId: 'schema-sleep',
            schemaVersion: 1,
            logicalDate: '2026-12-24',
            occurredAtUtc: now,
            title: const Value('Morning Sleep Log'),
            payloadJson: const Value('{"duration_hrs":7.5,"note":"refreshed"}'),
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );

    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'task-1',
            title: 'Buy running shoes',
            scheduledDate: const Value('2026-12-24'),
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );

    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: 'link-1',
            sourceType: 'journal_day',
            sourceId: '2026-12-24',
            targetType: 'goal',
            targetId: 'goal-1',
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.mcpStagedProposals).insert(
          McpStagedProposalsCompanion.insert(
            id: 'prop-1',
            batchId: 'batch-1',
            actionType: 'update',
            entityType: 'atlas_goal',
            entityId: const Value('goal-1'),
            proposedPayloadJson: '{"status":"achieved"}',
            diffSummary: 'Mark marathon achieved',
            createdAtUtc: now,
          ),
        );
    await db.into(db.notificationStates).insert(
          NotificationStatesCompanion.insert(
            id: 'notif-1',
            entityType: 'task',
            entityId: 'task-1',
            occurrenceKey: 'default',
            fireAtUtc: now + 60000,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.savedViews).insert(
          SavedViewsCompanion.insert(
            id: 'view-1',
            name: 'Sleep Trends',
            viewKind: 'chart',
            configJson: '{"schema":"sleep"}',
            updatedHlc: hlc,
          ),
        );

    expect((await db.select(db.atlasRegions).get()).length, 1);
    expect((await db.select(db.atlasGoals).get()).length, 1);
    expect((await db.select(db.journalDays).get()).length, 1);
    expect((await db.select(db.logNodes).get()).length, 1);
    expect((await db.select(db.tasks).get()).length, 1);
    expect((await db.select(db.savedViews).get()).length, 1);

    // Foreign key constraint rejects orphaned goal.
    await expectLater(
      () => db.into(db.atlasGoals).insert(
            AtlasGoalsCompanion.insert(
              id: 'goal-bad',
              regionId: 'missing-region',
              title: 'Invalid',
              updatedHlc: hlc,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('FTS5 triggers sync insert, update, soft-delete, restore, and delete across all 5 tables', () async {
    final hlc = clock.tick().serialize();
    const now = 1766581200000;

    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'region-fts',
            name: 'Growth',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-fts',
            regionId: 'region-fts',
            title: 'Learn Café Espresso',
            descriptionMd: const Value('Master dialing in pour-over and espresso'),
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasMilestones).insert(
          AtlasMilestonesCompanion.insert(
            id: 'ms-fts',
            goalId: 'goal-fts',
            title: 'Calibrate burr grinder',
            description: const Value('Track extraction consistency'),
            updatedHlc: hlc,
          ),
        );
    await db.into(db.journalDays).insert(
          JournalDaysCompanion.insert(
            logicalDate: '2026-12-20',
            bodyMd: const Value('Dialed a balanced cappuccino this morning.'),
            createdAtUtc: now,
            updatedAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.logSchemas).insert(
          LogSchemasCompanion.insert(
            id: 'schema-fts',
            slug: 'coffee',
            name: 'Coffee',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.logNodes).insert(
          LogNodesCompanion.insert(
            id: 'node-fts',
            schemaId: 'schema-fts',
            schemaVersion: 1,
            logicalDate: '2026-12-20',
            occurredAtUtc: now,
            title: const Value('Morning Pour Over'),
            notesMd: const Value('Ethiopian heirloom beans'),
            payloadJson: const Value('{"method":"v60"}'),
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'task-fts',
            title: 'Order paper filters',
            notesMd: const Value('Size 02 unbleached'),
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );

    // Diacritics folding: "cafe" matches "Café".
    final cafeHits = await db.searchDao.search('cafe');
    expect(cafeHits.map((h) => h.entityId), contains('goal-fts'));

    // Punctuation sanitization never throws FTS syntax error.
    expect(SearchDao.buildFtsQuery('  "hello" (OR) AND *foo*  '), '"hello"* "OR"* "AND"* "foo"*');
    final safeHits = await db.searchDao.search('cappuccino!!! "NOT"');
    expect(safeHits, isEmpty);

    // All 5 tables indexed.
    expect((await db.searchDao.search('grinder')).single.entityType, 'atlas_milestone');
    expect((await db.searchDao.search('cappuccino')).single.entityType, 'journal_day');
    expect((await db.searchDao.search('Ethiopian')).single.entityType, 'log_node');
    expect((await db.searchDao.search('unbleached')).single.entityType, 'task');

    // Update reflects immediately.
    await (db.update(db.tasks)..where((t) => t.id.equals('task-fts'))).write(
      const TasksCompanion(notesMd: Value('Chemex bonded squares')),
    );
    expect(await db.searchDao.search('unbleached'), isEmpty);
    expect((await db.searchDao.search('Chemex')).single.entityId, 'task-fts');

    // Soft delete removes from FTS5; restore re-indexes.
    await (db.update(db.tasks)..where((t) => t.id.equals('task-fts'))).write(
      const TasksCompanion(deletedAtUtc: Value(now)),
    );
    expect(await db.searchDao.search('Chemex'), isEmpty);

    await (db.update(db.tasks)..where((t) => t.id.equals('task-fts'))).write(
      const TasksCompanion(deletedAtUtc: Value(null)),
    );
    expect((await db.searchDao.search('Chemex')).single.entityId, 'task-fts');

    // Hard delete removes from FTS5.
    await (db.delete(db.tasks)..where((t) => t.id.equals('task-fts'))).go();
    expect(await db.searchDao.search('Chemex'), isEmpty);

    // Flipping goal is_private cascades to child milestones in FTS5.
    await (db.update(db.atlasGoals)..where((g) => g.id.equals('goal-fts')))
        .write(const AtlasGoalsCompanion(isPrivate: Value(true)));
    expect(await db.searchDao.search('grinder', includePrivate: false), isEmpty);
    expect(
      (await db.searchDao.search('grinder', includePrivate: true)).single.isPrivate,
      isTrue,
    );
    expect(await db.searchDao.search('espresso', includePrivate: false), isEmpty);

    // Entity type filter works.
    final filtered = await db.searchDao.search(
      'morning',
      entityTypes: const {'log_node'},
    );
    expect(filtered.every((h) => h.entityType == 'log_node'), isTrue);

    // Encrypted journal and log node payloads do not leak plaintext into FTS5.
    await db.into(db.journalDays).insert(
          JournalDaysCompanion.insert(
            logicalDate: '2026-12-21',
            bodyMd: const Value('topsecretjournalphrase'),
            encryptedPayload: const Value('ciphertext-blob'),
            isPrivate: const Value(true),
            createdAtUtc: now,
            updatedAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.logNodes).insert(
          LogNodesCompanion.insert(
            id: 'node-enc',
            schemaId: 'schema-fts',
            schemaVersion: 1,
            logicalDate: '2026-12-21',
            occurredAtUtc: now,
            notesMd: const Value('topsecretlogphrase'),
            encryptedPayload: const Value('ciphertext-blob'),
            isPrivate: const Value(true),
            createdAtUtc: now,
            updatedHlc: hlc,
          ),
        );
    expect(await db.searchDao.search('topsecretjournalphrase'), isEmpty);
    expect(await db.searchDao.search('topsecretlogphrase'), isEmpty);

    // Corrupting FTS table manually and calling rebuildIndex restores live state.
    await db.customStatement('DELETE FROM fts_search');
    expect(await db.searchDao.search('cappuccino'), isEmpty);
    await db.searchDao.rebuildIndex();
    expect((await db.searchDao.search('cappuccino')).single.entityId, '2026-12-20');
    expect(await db.searchDao.search('topsecretjournalphrase'), isEmpty);
    expect(await db.searchDao.search('grinder', includePrivate: false), isEmpty);
  });

  test('ChangeLogWriter, ChangeLogDao, and PreferencesDao work end-to-end', () async {
    final counts = <int>[];
    final sub = db.changeLogDao.watchUnsyncedCount().listen(counts.add);
    await pumpEventQueue();

    final hlc1 = await writer.recordUpsert(
      entityType: 'task',
      entityId: 'task-1',
      fieldDeltas: const {'title': 'Read book'},
      batchId: 'batch-a',
    );
    final hlc2 = await writer.recordDelete(
      entityType: 'task',
      entityId: 'task-1',
      previousSnapshot: const {'title': 'Read book'},
      batchId: 'batch-a',
    );
    await pumpEventQueue();

    expect(hlc2 > hlc1, isTrue);
    final unsynced = await db.changeLogDao.getUnsynced();
    expect(unsynced.length, 2);
    expect(unsynced.first.op, 'upsert');
    expect(unsynced.last.op, 'delete');
    expect(UuidV7.isValid(unsynced.first.changeId), isTrue);

    final batch = await db.changeLogDao.getByBatchId('batch-a');
    expect(batch.length, 2);

    await db.changeLogDao.markSynced([unsynced.first.seq], 1766581205000);
    expect((await db.changeLogDao.getUnsynced()).length, 1);

    await sub.cancel();

    // PreferencesDao round-trip.
    expect(await db.preferencesDao.getValue('theme_mode'), isNull);
    await db.preferencesDao.setValue('theme_mode', 'dark', nowMs: 1000);
    expect(await db.preferencesDao.getValue('theme_mode'), 'dark');
    await db.preferencesDao.deleteValue('theme_mode');
    expect(await db.preferencesDao.getValue('theme_mode'), isNull);
  });

  test('migrates tasks schema v1 to v2 with task_kind backfill and scheduled_date normalization', () async {
    final migratedDb = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
CREATE TABLE tasks (
  id TEXT NOT NULL PRIMARY KEY,
  title TEXT NOT NULL,
  notes_md TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'inbox',
  scheduled_date TEXT NULL,
  original_scheduled_date TEXT NULL,
  due_date TEXT NULL,
  due_time_utc INTEGER NULL,
  priority INTEGER NOT NULL DEFAULT 0,
  checklist_json TEXT NOT NULL DEFAULT '[]',
  recurrence_rrule TEXT NULL,
  auto_rollover INTEGER NOT NULL DEFAULT 1,
  reminder_at_utc INTEGER NULL,
  completed_at_utc INTEGER NULL,
  is_private INTEGER NOT NULL DEFAULT 0,
  source TEXT NOT NULL DEFAULT 'flutter-android',
  created_at_utc INTEGER NOT NULL,
  updated_hlc TEXT NOT NULL,
  deleted_at_utc INTEGER NULL
)
''');
          rawDb.execute('''
INSERT INTO tasks (id, title, status, scheduled_date, due_date, created_at_utc, updated_hlc)
VALUES
  ('t-anytime', 'Read article', 'inbox', NULL, NULL, 100, 'hlc-1'),
  ('t-sched', 'Morning run', 'todo', '2026-12-26', NULL, 100, 'hlc-2'),
  ('t-due-only', 'Pay bill', 'todo', NULL, '2026-12-28', 100, 'hlc-3')
''');
          rawDb.execute('PRAGMA user_version = 1');
        },
      ),
    );
    try {
      final rows = await migratedDb.planDao.getAllLiveTasks();
      final byId = {for (final r in rows) r.id: r};

      expect(byId['t-anytime']!.taskKind, 'anytime');
      expect(byId['t-anytime']!.scheduledDate, isNull);
      expect(byId['t-anytime']!.maintenanceIntervalDays, isNull);

      expect(byId['t-sched']!.taskKind, 'dated');
      expect(byId['t-sched']!.scheduledDate, '2026-12-26');

      expect(byId['t-due-only']!.taskKind, 'dated');
      expect(byId['t-due-only']!.scheduledDate, '2026-12-28');
      expect(byId['t-due-only']!.dueDate, '2026-12-28');

      final versionRow =
          await migratedDb.customSelect('PRAGMA user_version').getSingle();
      expect(versionRow.read<int>('user_version'), 2);
    } finally {
      await migratedDb.close();
    }
  });
}
