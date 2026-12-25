import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/features/journal/application/journal_repository.dart';

void main() {
  late AppDatabase db;
  late int nowMs;
  late HlcClock clock;
  late UuidV7 uuid;
  late JournalRepository repo;

  setUp(() async {
    nowMs = DateTime.utc(2026, 12, 24, 12).millisecondsSinceEpoch;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(nodeId: 'test-device', nowMs: () => nowMs);
    uuid = UuidV7(nowMs: () => nowMs);
    repo = JournalRepository(
      db: db,
      changeLogWriter: ChangeLogWriter(
        dao: db.changeLogDao,
        clock: clock,
        uuidV7: uuid,
      ),
      uuidV7: uuid,
      nowMs: () => nowMs,
    );

    final hlc = clock.tick().serialize();
    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'reg-1',
            name: 'Fitness',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-1',
            regionId: 'reg-1',
            title: 'Run Marathon',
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
  });

  tearDown(() async {
    await db.close();
  });

  test('enforces sparse-on-demand invariant, no-op deduplication, soft-delete, and clean restore', () async {
    // Saving empty/whitespace body never creates a row.
    expect(await repo.saveJournalDay(logicalDate: '2001-06-14', bodyMd: '   \n  '), isNull);
    expect(await db.journalDao.getJournalDay('2001-06-14', includeDeleted: true), isNull);

    // Toggling privacy on a virtual day is also a no-op.
    await repo.setJournalPrivate(logicalDate: '2001-06-14', isPrivate: true);
    expect(await db.journalDao.getJournalDay('2001-06-14', includeDeleted: true), isNull);

    // Saving real prose creates row + change_log upsert.
    final created = await repo.saveJournalDay(
      logicalDate: '2026-12-24',
      bodyMd: 'Morning run along the river.',
    );
    expect(created, isNotNull);
    expect(created!.wordCount, 5);
    final logCountAfterCreate = (await db.changeLogDao.getUnsynced()).length;
    expect(logCountAfterCreate, 1);

    // Re-saving identical content is a no-op (no duplicate change_log).
    await repo.saveJournalDay(
      logicalDate: '2026-12-24',
      bodyMd: 'Morning run along the river.',
    );
    expect((await db.changeLogDao.getUnsynced()).length, logCountAfterCreate);

    // Clearing prose soft-deletes row.
    expect(await repo.saveJournalDay(logicalDate: '2026-12-24', bodyMd: '  '), isNull);
    expect(await db.journalDao.getJournalDay('2026-12-24'), isNull);
    final tombstoned = await db.journalDao.getJournalDay(
      '2026-12-24',
      includeDeleted: true,
    );
    expect(tombstoned?.deletedAtUtc, isNotNull);

    // Restoring same date works cleanly without PK conflicts.
    nowMs += 60000;
    final restored = await repo.saveJournalDay(
      logicalDate: '2026-12-24',
      bodyMd: 'Restored note.',
    );
    expect(restored, isNotNull);
    expect(restored!.deletedAtUtc, isNull);
    expect(restored.bodyMd, 'Restored note.');
  });

  test('reconciles inline_mention entity_links, skips missing IDs, and preserves manual links', () async {
    // Seed a manual link for the same day.
    await db.journalDao.upsertEntityLink(
      EntityLinksCompanion.insert(
        id: 'manual-link-1',
        sourceType: 'journal_day',
        sourceId: '2026-12-24',
        targetType: 'goal',
        targetId: 'goal-1',
        linkKind: const Value('manual'),
        createdAtUtc: nowMs,
        updatedHlc: clock.tick().serialize(),
      ),
    );

    await repo.saveJournalDay(
      logicalDate: '2026-12-24',
      bodyMd: 'Hit @[Run Marathon](goal:goal-1), #[First 10K](milestone:ms-1), '
          'and ignored @[Ghost](goal:missing-id).',
    );

    var liveLinks = await db.journalDao.getAllLiveLinksForDay('2026-12-24');
    expect(liveLinks.length, 3); // 1 manual + 2 inline_mention
    final inlineTargets = liveLinks
        .where((l) => l.linkKind == 'inline_mention')
        .map((l) => '${l.targetType}:${l.targetId}')
        .toSet();
    expect(inlineTargets, {'goal:goal-1', 'milestone:ms-1'});

    // Removing goal-1 mention soft-deletes inline_mention link while keeping manual link & milestone link.
    await repo.saveJournalDay(
      logicalDate: '2026-12-24',
      bodyMd: 'Just celebrating #[First 10K](milestone:ms-1).',
    );
    liveLinks = await db.journalDao.getAllLiveLinksForDay('2026-12-24');
    expect(
      liveLinks.map((l) => '${l.linkKind}:${l.targetType}:${l.targetId}').toSet(),
      {'manual:goal:goal-1', 'inline_mention:milestone:ms-1'},
    );
  });

  test('appendSnippet records append_delta in change_log and respects privacy in FTS5', () async {
    await repo.appendSnippet(
      logicalDate: '2026-12-24',
      snippetMd: 'First evening note about cedar.',
    );
    final appended = await repo.appendSnippet(
      logicalDate: '2026-12-24',
      snippetMd: 'Second note mentioning @[Run Marathon](goal:goal-1).',
      isPrivate: true,
    );

    expect(appended!.bodyMd, contains('First evening note about cedar.\n\nSecond note'));
    expect(appended.isPrivate, isTrue);

    final latestJournalChange = (await db.changeLogDao.getUnsynced())
        .where((e) => e.entityType == 'journal_day')
        .last;
    final deltas =
        jsonDecode(latestJournalChange.fieldDeltasJson) as Map<String, Object?>;
    expect(
      deltas['append_delta'],
      'Second note mentioning @[Run Marathon](goal:goal-1).',
    );

    expect(await db.searchDao.search('cedar', includePrivate: false), isEmpty);
    expect(await db.searchDao.search('cedar', includePrivate: true), isNotEmpty);
  });

  test('watchOnThisDayJournals includes Feb 29 memories on non-leap Feb 28', () async {
    await repo.saveJournalDay(
      logicalDate: '2024-02-29',
      bodyMd: 'Leap day reflection.',
    );
    await repo.saveJournalDay(
      logicalDate: '2025-02-28',
      bodyMd: 'Standard Feb 28 note.',
    );
    await repo.saveJournalDay(
      logicalDate: '2026-02-28',
      bodyMd: 'Today note should not echo itself.',
    );

    final echoes = await db.journalDao
        .watchOnThisDayJournals(
          currentLogicalDate: '2026-02-28',
          monthDaySuffixes: const ['02-28', '02-29'],
        )
        .first;
    expect(echoes.map((e) => e.logicalDate), ['2025-02-28', '2024-02-29']);
  });

  test('resolveConflict marks conflict resolved and applies merged prose', () async {
    await repo.saveJournalDay(
      logicalDate: '2026-12-24',
      bodyMd: 'Current device prose.',
    );
    await db.into(db.journalConflicts).insert(
          JournalConflictsCompanion.insert(
            id: 'conflict-1',
            logicalDate: '2026-12-24',
            conflictingBodyMd: 'Alternate note for @[Run Marathon](goal:goal-1).',
            sourceDevice: 'desktop',
            sourceHlc: clock.tick().serialize(),
          ),
        );

    final before = await db.journalDao.watchUnresolvedConflicts('2026-12-24').first;
    expect(before.length, 1);

    await repo.resolveConflict(
      conflictId: 'conflict-1',
      mergedBodyMd: 'Current device prose.\n\n---\n\nAlternate note for @[Run Marathon](goal:goal-1).',
    );

    final after = await db.journalDao.watchUnresolvedConflicts('2026-12-24').first;
    expect(after, isEmpty);
    final links = await db.journalDao.getInlineMentionLinksForDay('2026-12-24');
    expect(links.length, 1);
    expect(links.single.targetId, 'goal-1');
  });
}
