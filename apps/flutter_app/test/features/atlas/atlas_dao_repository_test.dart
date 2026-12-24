import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/atlas/application/atlas_repository.dart';
import 'package:lifeos_app/features/atlas/domain/atlas_models.dart';
import 'package:lifeos_app/features/atlas/domain/goal_progress_engine.dart';

void main() {
  late AppDatabase db;
  late HlcClock clock;
  late UuidV7 uuid;
  late ChangeLogWriter writer;
  late AtlasRepository repo;
  late int fakeNow;

  setUp(() {
    fakeNow = DateTime.utc(2026, 12, 24, 12).millisecondsSinceEpoch;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(nodeId: 'test-device', nowMs: () => fakeNow);
    uuid = UuidV7(nowMs: () => fakeNow);
    writer = ChangeLogWriter(dao: db.changeLogDao, clock: clock, uuidV7: uuid);
    repo = AtlasRepository(
      db: db,
      changeLogWriter: writer,
      uuidV7: uuid,
      nowMs: () => fakeNow,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('region CRUD, reorder, archive, starter seeding idempotency, and change_log', () async {
    final seededCount = await repo.seedStarterRegions();
    expect(seededCount, 4);
    // Calling again is a no-op when live regions exist.
    expect(await repo.seedStarterRegions(), 0);

    final starters = await db.atlasDao.getRegions();
    expect(starters.map((r) => r.name), ['Health', 'Craft', 'Relationships', 'Growth']);

    final custom = await repo.createRegion(
      name: 'Adventure',
      description: 'Mountains and trails',
      iconKey: 'hiking',
      accentToken: 'accent',
    );
    expect(UuidV7.isValid(custom.id), isTrue);
    expect(custom.sortOrder, 4);

    await repo.updateRegion(
      id: custom.id,
      name: 'Outdoors',
      description: 'Backcountry travel',
      iconKey: 'hiking',
      accentToken: 'muted',
    );
    final updated = await db.atlasDao.getRegionById(custom.id);
    expect(updated!.name, 'Outdoors');
    expect(updated.accentToken, 'muted');

    // Reorder puts Outdoors first.
    await repo.reorderRegions([
      custom.id,
      ...starters.map((r) => r.id),
    ]);
    final reordered = await db.atlasDao.getRegions();
    expect(reordered.first.id, custom.id);
    expect(reordered.first.sortOrder, 0);

    // Archive hides from default getRegions, visible when includeArchived = true.
    await repo.setRegionArchived(custom.id, archived: true);
    expect((await db.atlasDao.getRegions()).any((r) => r.id == custom.id), isFalse);
    expect(
      (await db.atlasDao.getRegions(includeArchived: true))
          .any((r) => r.id == custom.id),
      isTrue,
    );

    // Verify change_log entries carry valid UUIDv7 IDs and strictly ordered HLCs.
    final changes = await db.changeLogDao.getUnsynced(limit: 100);
    expect(changes.length, greaterThanOrEqualTo(10));
    for (var i = 0; i < changes.length; i++) {
      expect(UuidV7.isValid(changes[i].changeId), isTrue);
      expect(changes[i].entityType, 'atlas_region');
      if (i > 0) {
        expect(changes[i].hlc.compareTo(changes[i - 1].hlc), greaterThan(0));
      }
    }
    final updateEntry = changes.firstWhere(
      (c) => c.entityId == custom.id && c.previousSnapshotJson != null,
    );
    expect(updateEntry.fieldDeltasJson, contains('Outdoors'));
  });

  test('softDeleteRegion cascades to goals, milestones, links, eras, and FTS5', () async {
    final region = await repo.createRegion(name: 'Health');
    final era = await repo.createEra(
      title: 'Marathon Season',
      startDate: '2026-06-01',
      regionId: region.id,
    );
    final goal = await repo.createGoal(
      regionId: region.id,
      title: 'Run Alpine Marathon',
      progressMode: GoalProgressMode.milestones,
    );
    final milestone = await repo.createMilestone(
      goalId: goal.id,
      title: 'Half Marathon Tune-Up',
    );
    final hlc = clock.tick().serialize();
    await db.into(db.journalDays).insert(
          JournalDaysCompanion.insert(
            logicalDate: '2026-12-20',
            bodyMd: const Value('Long trail run'),
            createdAtUtc: fakeNow,
            updatedAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'journal_day',
            sourceId: '2026-12-20',
            targetType: 'goal',
            targetId: goal.id,
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );

    expect(await db.searchDao.search('Alpine'), isNotEmpty);
    expect(await db.searchDao.search('Tune-Up'), isNotEmpty);

    await repo.softDeleteRegion(region.id);

    expect(await db.atlasDao.getRegionById(region.id), isNull);
    expect(await db.atlasDao.getGoalById(goal.id), isNull);
    expect(await db.atlasDao.getMilestoneById(milestone.id), isNull);
    expect((await db.atlasDao.getEraById(era.id))!.regionId, isNull);
    expect(
      await db.atlasDao.getActiveEntityLinksForTargets(
        targetType: 'goal',
        targetIds: [goal.id],
      ),
      isEmpty,
    );
    // FTS5 is completely cleaned of both deleted goal and milestone.
    expect(await db.searchDao.search('Alpine'), isEmpty);
    expect(await db.searchDao.search('Tune-Up'), isEmpty);
  });

  test('goal status transitions, privacy cascade, milestone ops, and softDeleteGoal', () async {
    final region = await repo.createRegion(name: 'Craft');
    final goal = await repo.createGoal(
      regionId: region.id,
      title: 'Ship Personal App',
      progressMode: GoalProgressMode.manual,
      manualProgressPct: 25,
    );
    final m1 = await repo.createMilestone(goalId: goal.id, title: 'Design Spec');
    final m2 = await repo.createMilestone(goalId: goal.id, title: 'Beta Launch');

    await repo.toggleMilestoneCompleted(m1.id, completed: true);
    expect((await db.atlasDao.getMilestoneById(m1.id))!.completedAtUtc, fakeNow);

    await repo.reorderMilestones(goal.id, [m2.id, m1.id]);
    final ordered = await db.atlasDao.getMilestonesForGoal(goal.id);
    expect(ordered.map((m) => m.id), [m2.id, m1.id]);

    await repo.updateManualProgress(goal.id, 130);
    expect((await db.atlasDao.getGoalById(goal.id))!.manualProgressPct, 100.0);

    await repo.setGoalStatus(goal.id, GoalStatus.achieved);
    expect((await db.atlasDao.getGoalById(goal.id))!.achievedAtUtc, fakeNow);

    await repo.setGoalStatus(goal.id, GoalStatus.active);
    expect((await db.atlasDao.getGoalById(goal.id))!.achievedAtUtc, isNull);

    // Privacy flips cascade to child milestones in FTS5.
    await repo.setGoalPrivate(goal.id, isPrivate: true);
    expect(await db.searchDao.search('Launch', includePrivate: false), isEmpty);
    expect(await db.searchDao.search('Launch', includePrivate: true), isNotEmpty);

    await repo.softDeleteGoal(goal.id);
    expect(await db.searchDao.search('Ship', includePrivate: true), isEmpty);
    expect(await db.searchDao.search('Launch', includePrivate: true), isEmpty);
  });

  test('life era ordering puts ongoing first then startDate DESC and validates dates', () async {
    final pastOld = await repo.createEra(
      title: 'High School',
      startDate: '2012-09-01',
      endDate: '2016-06-30',
    );
    final pastNew = await repo.createEra(
      title: 'University',
      startDate: '2016-09-01',
      endDate: '2020-05-31',
    );
    final ongoing = await repo.createEra(
      title: 'Builder Era',
      startDate: '2021-01-01',
    );

    final eras = await db.atlasDao.watchEras().first;
    expect(eras.map((e) => e.id), [ongoing.id, pastNew.id, pastOld.id]);

    await expectLater(
      () => repo.createEra(
        title: 'Invalid Era',
        startDate: '2026-10-01',
        endDate: '2026-09-01',
      ),
      throwsArgumentError,
    );
  });

  test('watchGoalActivityTimeline merges direct and milestone links, masks encrypted payloads, and updates live', () async {
    final region = await repo.createRegion(name: 'Health');
    final goal = await repo.createGoal(
      regionId: region.id,
      title: 'Run Marathon',
    );
    final milestone = await repo.createMilestone(
      goalId: goal.id,
      title: 'First 10K',
    );
    final hlc = clock.tick().serialize();

    // Seed schema + log nodes + journals + tasks.
    await db.into(db.logSchemas).insert(
          LogSchemasCompanion.insert(
            id: 'schema-run',
            slug: 'run',
            name: 'Run',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.journalDays).insert(
          JournalDaysCompanion.insert(
            logicalDate: '2026-12-22',
            bodyMd: const Value('Felt strong on hills @[Run Marathon]'),
            createdAtUtc: fakeNow,
            updatedAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.journalDays).insert(
          JournalDaysCompanion.insert(
            logicalDate: '2026-12-23',
            bodyMd: const Value('topsecretplaintext'),
            encryptedPayload: const Value('aes-gcm-blob'),
            isPrivate: const Value(true),
            createdAtUtc: fakeNow,
            updatedAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.logNodes).insert(
          LogNodesCompanion.insert(
            id: 'log-1',
            schemaId: 'schema-run',
            schemaVersion: 1,
            logicalDate: '2026-12-21',
            occurredAtUtc: fakeNow - 1000,
            title: const Value('Tempo 10K'),
            notesMd: const Value('Even negative splits'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'task-1',
            title: 'Book race packet pickup',
            scheduledDate: const Value('2026-12-24'),
            status: const Value('done'),
            completedAtUtc: Value(fakeNow),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'task-deleted',
            title: 'Old deleted task',
            scheduledDate: const Value('2026-12-24'),
            deletedAtUtc: Value(fakeNow),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );

    final emissions = <List<GoalActivityItem>>[];
    final sub = db.atlasDao.watchGoalActivityTimeline(goal.id).listen(emissions.add);
    await pumpEventQueue();
    expect(emissions.last, isEmpty);

    // Link journal (direct inline_mention), encrypted journal, log via milestone,
    // duplicate direct link on same log, task (manual), and deleted task.
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'journal_day',
            sourceId: '2026-12-22',
            targetType: 'goal',
            targetId: goal.id,
            linkKind: const Value('inline_mention'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'journal_day',
            sourceId: '2026-12-23',
            targetType: 'goal',
            targetId: goal.id,
            linkKind: const Value('inline_mention'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'log_node',
            sourceId: 'log-1',
            targetType: 'milestone',
            targetId: milestone.id,
            linkKind: const Value('progress_tag'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'task',
            sourceId: 'task-1',
            targetType: 'goal',
            targetId: goal.id,
            linkKind: const Value('manual'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'task',
            sourceId: 'task-deleted',
            targetType: 'goal',
            targetId: goal.id,
            linkKind: const Value('manual'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await pumpEventQueue();

    final timeline = emissions.last;
    expect(timeline.length, 4);
    expect(timeline.map((i) => i.logicalDate), [
      '2026-12-24',
      '2026-12-23',
      '2026-12-22',
      '2026-12-21',
    ]);
    // Encrypted entry is masked.
    expect(timeline[1].isEncrypted, isTrue);
    expect(timeline[1].preview, 'Encrypted private entry');
    expect(timeline[1].preview, isNot(contains('topsecretplaintext')));
    // Milestone-linked log carries viaMilestoneTitle.
    expect(timeline[3].viaMilestoneTitle, 'First 10K');
    expect(timeline[3].linkKind, 'progress_tag');

    // Adding a direct link to log-1 deduplicates cleanly (still 4 items, direct wins).
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'log_node',
            sourceId: 'log-1',
            targetType: 'goal',
            targetId: goal.id,
            linkKind: const Value('manual'),
            createdAtUtc: fakeNow,
            updatedHlc: hlc,
          ),
        );
    await pumpEventQueue();
    final deduped = emissions.last;
    expect(deduped.length, 4);
    expect(deduped[3].linkKind, 'manual');

    await sub.cancel();
  });

  test('completing a rolled-over task uses completedAtUtc as touch date and resets Atlas drift', () async {
    final region = await repo.createRegion(name: 'Health');
    final goal = await repo.createGoal(
      regionId: region.id,
      title: 'Fix Shoulder Mobility',
    );
    final hlc = clock.tick().serialize();
    final today = LogicalDate.fromDateTime(
      DateTime.fromMillisecondsSinceEpoch(fakeNow),
    );
    final thirtyDaysAgo = today.addDays(-30).toIsoString();

    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'rolled-over-task',
            title: 'Book physio check-in',
            scheduledDate: Value(thirtyDaysAgo),
            status: const Value('done'),
            completedAtUtc: Value(fakeNow),
            createdAtUtc: fakeNow - 30 * Duration.millisecondsPerDay,
            updatedHlc: hlc,
          ),
        );
    await db.into(db.entityLinks).insert(
          EntityLinksCompanion.insert(
            id: uuid.generate(),
            sourceType: 'task',
            sourceId: 'rolled-over-task',
            targetType: 'goal',
            targetId: goal.id,
            linkKind: const Value('manual'),
            createdAtUtc: fakeNow - 30 * Duration.millisecondsPerDay,
            updatedHlc: hlc,
          ),
        );

    final signals = await db.atlasDao.watchAllGoalTouchSignals().first;
    final goalSignals = signals.where((s) => s.goalId == goal.id).toList();
    expect(goalSignals.length, 1);
    expect(goalSignals.single.logicalDate, today.toIsoString());

    final drift = computeGoalDrift(
      goal: goal,
      today: today,
      activityDates: goalSignals.map((s) => LogicalDate.parse(s.logicalDate)),
    )!;
    expect(drift.untouchedDays, 0);
    expect(drift.isDrifting, isFalse);
  });
}
