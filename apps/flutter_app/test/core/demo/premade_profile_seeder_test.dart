import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/demo/premade_profile_manifest.dart';
import 'package:lifeos_app/core/demo/premade_profile_seeder.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/atlas/domain/goal_progress_engine.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;
  late HlcClock clock;
  late PremadeProfileSeeder seeder;

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(
      nodeId: 'test-device',
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    seeder = PremadeProfileSeeder(
      db: db,
      clock: clock,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('fillOrUpdate seeds Owen Mercer life with valid UUIDv7s, live metrics, privacy, drift, and timelines', () async {
    expect((await seeder.getStatus()).isLoaded, isFalse);

    final status = await seeder.fillOrUpdate();
    expect(status.isLoaded, isTrue);
    expect(status.installedVersion, kCurrentPremadeProfileVersion);
    expect(status.needsUpdate, isFalse);

    // Profile preferences.
    expect(await db.preferencesDao.getValue(kPrefProfileName), 'Owen Mercer');
    expect(await db.preferencesDao.getValue(kPrefProfileBirthdate), '1991-06-14');
    expect(
      await db.preferencesDao.getValue(kPrefProfileBio),
      contains('Wayfinding'),
    );

    // Regions, goals, milestones, eras.
    final regions = await db.atlasDao.getRegions();
    expect(
      regions.map((r) => r.name),
      ['Family', 'Wayfinding Career', 'Fitness', 'Finances', 'Gaming'],
    );
    for (final r in regions) {
      expect(UuidV7.isValid(r.id), isTrue);
    }

    final goals = await db.atlasDao.watchGoals().first;
    expect(goals.length, 10);
    for (final g in goals) {
      expect(UuidV7.isValid(g.id), isTrue);
    }

    final milestones = await db.atlasDao.watchAllActiveMilestones().first;
    expect(milestones.length, 15);

    final eras = await db.atlasDao.watchEras().first;
    expect(eras.length, 5);
    expect(eras.first.endDate, isNull);
    expect(eras.first.title, 'Fatherhood & Independent Wayfinding Practice');

    // Live log_metric verification.
    final schemas = await db.atlasDao.watchActiveLogSchemas().first;
    final slugMap = <String, String>{for (final s in schemas) s.slug: s.id};
    final logNodes = await db.atlasDao.watchActiveLogNodes().first;
    expect(logNodes.length, 9); // 5 workouts + 4 sleeps

    final runGoal = goals.firstWhere((g) => g.title == 'Run 500 km This Year');
    final runProgress = computeGoalProgress(
      goal: runGoal,
      milestones: const [],
      logNodes: logNodes,
      slugToSchemaId: slugMap,
      linkedLogNodeIds: const {},
    );
    expect(runProgress.currentMetricValue, 142.5);
    expect(runProgress.displayPercent, 28);

    final sleepGoal = goals.firstWhere((g) => g.title == 'Average 7.5h Sleep');
    final sleepProgress = computeGoalProgress(
      goal: sleepGoal,
      milestones: const [],
      logNodes: logNodes,
      slugToSchemaId: slugMap,
      linkedLogNodeIds: const {},
    );
    expect(sleepProgress.currentMetricValue, closeTo(7.1, 1e-6));

    // Drift goal check.
    final driftGoal = goals.firstWhere(
      (g) => g.title == "Rebalance Leo's Education Fund & Will Review",
    );
    final signals = await db.atlasDao.watchAllGoalTouchSignals().first;
    final driftDates = signals
        .where((s) => s.goalId == driftGoal.id)
        .map((s) => LogicalDate.parse(s.logicalDate));
    final drift = computeGoalDrift(
      goal: driftGoal,
      today: LogicalDate(2026, 12, 24),
      activityDates: driftDates,
    )!;
    expect(drift.untouchedDays, 19);
    expect(drift.isDrifting, isTrue);

    // Privacy check in FTS5.
    expect(await db.searchDao.search('Emergency', includePrivate: false), isEmpty);
    expect(await db.searchDao.search('Emergency', includePrivate: true), isNotEmpty);

    // Reverse activity timeline populated on Wayfinding Masterplan.
    final masterplan = goals.firstWhere(
      (g) => g.title == 'Deliver Metro Rail Wayfinding Masterplan',
    );
    final timeline =
        await db.atlasDao.watchGoalActivityTimeline(masterplan.id).first;
    expect(timeline.length, greaterThanOrEqualTo(3));

    // No change_log spam written by demo seeder.
    expect(await db.changeLogDao.getUnsynced(), isEmpty);
  });

  test('fillOrUpdate is idempotent and restores soft-deleted premade rows', () async {
    await seeder.fillOrUpdate();
    final initialGoals = await db.atlasDao.watchGoals().first;
    final target = initialGoals.first;

    // Soft-delete one premade goal.
    await db.atlasDao.updateGoalFields(
      target.id,
      AtlasGoalsCompanion(deletedAtUtc: Value(fixedNow.millisecondsSinceEpoch)),
    );
    expect((await db.atlasDao.watchGoals().first).length, 9);

    // Re-running restores it without duplicates.
    await seeder.fillOrUpdate();
    expect((await db.atlasDao.getRegions()).length, 5);
    expect((await db.atlasDao.watchGoals().first).length, 10);
    expect((await db.atlasDao.watchEras().first).length, 5);
    expect((await db.atlasDao.watchActiveLogNodes().first).length, 9);
  });

  test('clear removes premade data selectively while preserving user data, shared regions, and pre-existing schemas', () async {
    final hlc = clock.tick().serialize();
    final nowMs = fixedNow.millisecondsSinceEpoch;

    // Pre-existing user workout schema before fillOrUpdate.
    await db.into(db.logSchemas).insert(
          LogSchemasCompanion.insert(
            id: 'user-workout-schema',
            slug: 'workout',
            name: 'My Custom Workout',
            updatedHlc: hlc,
          ),
        );

    await seeder.fillOrUpdate();

    // User creates their own region, goal, task, AND a goal inside premade Fitness.
    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'user-region-1',
            name: 'Music',
            updatedHlc: hlc,
          ),
        );
    final fitnessRegion =
        (await db.atlasDao.getRegions()).firstWhere((r) => r.name == 'Fitness');
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'user-goal-1',
            regionId: fitnessRegion.id,
            title: 'User Marathon Goal',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'user-task-1',
            title: 'User personal errand',
            createdAtUtc: nowMs,
            updatedHlc: hlc,
          ),
        );

    final clearResult = await seeder.clear();
    expect(clearResult.removedEntities, greaterThan(0));
    expect(clearResult.preservedRegions, 1);

    // Status reset.
    expect((await seeder.getStatus()).isLoaded, isFalse);
    expect(await db.preferencesDao.getValue(kPrefProfileName), isNull);
    expect(await db.preferencesDao.getValue(kPrefProfileBirthdate), isNull);

    // User data preserved.
    final remainingRegions = await db.atlasDao.getRegions();
    expect(remainingRegions.map((r) => r.name).toSet(), {'Music', 'Fitness'});
    final remainingGoals = await db.atlasDao.watchGoals().first;
    expect(remainingGoals.map((g) => g.id), ['user-goal-1']);
    final remainingTasks = await db.select(db.tasks).get();
    expect(remainingTasks.map((t) => t.id), ['user-task-1']);
    final remainingSchemas = await db.atlasDao.watchActiveLogSchemas().first;
    expect(remainingSchemas.map((s) => s.id), ['user-workout-schema']);

    // Premade FTS5 entries completely purged.
    expect(await db.searchDao.search('Wayfinding', includePrivate: true), isEmpty);
    expect(await db.searchDao.search('coastal', includePrivate: true), isEmpty);
    expect(await db.searchDao.search('errand', includePrivate: true), isNotEmpty);
  });

  test('reports needsUpdate when persisted manifest version is behind current version', () async {
    await seeder.fillOrUpdate();
    final raw = await db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final manifest = PremadeProfileManifest.tryParseJson(raw)!;
    final older = PremadeProfileManifest(
      version: 0,
      personaId: manifest.personaId,
      seededAtUtc: manifest.seededAtUtc,
      entityIds: manifest.entityIds,
    );
    await db.preferencesDao.setValue(
      kPrefPremadeProfileManifest,
      older.toJsonString(),
    );

    final status = await seeder.getStatus();
    expect(status.isLoaded, isTrue);
    expect(status.installedVersion, 0);
    expect(status.needsUpdate, isTrue);
  });
}
