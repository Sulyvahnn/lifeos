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
    expect(schemas.length, 5); // sleep, workout, appointment, life_event, caffeine
    final slugMap = <String, String>{for (final s in schemas) s.slug: s.id};
    final logNodes = await db.atlasDao.watchActiveLogNodes().first;
    expect(logNodes.length, 37); // 17 v4 logs + 8 sleep + 8 caffeine + 3 events + 1 mobility
    expect((await db.select(db.savedViews).get()).length, 4);

    final upcomingAppts =
        await db.logNodeDao.watchUpcomingAppointments('2026-12-24').first;
    expect(upcomingAppts.length, 2);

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
    expect(timeline.length, greaterThanOrEqualTo(4));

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
    expect((await db.atlasDao.watchActiveLogNodes().first).length, 37);
    expect((await db.select(db.savedViews).get()).length, 4);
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
    expect(await db.select(db.savedViews).get(), isEmpty);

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

  test('refresh across advancing timestamps is strictly idempotent, prunes shifted journal dates, restores soft-deleted schema, and clears cleanly', () async {
    // T1: Initial fill.
    final t1 = fixedNow;
    await seeder.fillOrUpdate();

    final initialRegions = await db.atlasDao.getRegions();
    final initialGoals = await db.atlasDao.watchGoals().first;
    final initialMilestones = await db.atlasDao.watchAllActiveMilestones().first;
    final initialEras = await db.atlasDao.watchEras().first;
    final initialLogNodes = await db.atlasDao.watchActiveLogNodes().first;
    final initialTasks = await db.select(db.tasks).get();
    final initialJournals = await db.select(db.journalDays).get();
    final initialLinks = await db.select(db.entityLinks).get();
    final initialSchemas = await db.atlasDao.watchActiveLogSchemas().first;

    expect(initialRegions.length, 5);
    expect(initialGoals.length, 10);
    expect(initialMilestones.length, 15);
    expect(initialEras.length, 5);
    expect(initialLogNodes.length, 37);
    expect(initialTasks.length, 11);
    expect(initialJournals.length, 8);
    expect(initialSchemas.length, 5);
    expect((await db.select(db.notificationStates).get()).length, 2);
    expect((await db.select(db.savedViews).get()).length, 4);

    final initialGoalIds = initialGoals.map((g) => g.id).toSet();
    final initialRegionIds = initialRegions.map((r) => r.id).toSet();
    final sleepSchema = initialSchemas.firstWhere((s) => s.slug == 'sleep');

    // T2 = T1 + 5 minutes: Refresh must NOT duplicate anything and must reuse IDs.
    fixedNow = t1.add(const Duration(minutes: 5));
    await seeder.fillOrUpdate();

    expect((await db.atlasDao.getRegions()).length, 5);
    expect((await db.atlasDao.getRegions()).map((r) => r.id).toSet(), initialRegionIds);
    expect((await db.atlasDao.watchGoals().first).length, 10);
    expect((await db.atlasDao.watchGoals().first).map((g) => g.id).toSet(), initialGoalIds);
    expect((await db.atlasDao.watchAllActiveMilestones().first).length, 15);
    expect((await db.atlasDao.watchEras().first).length, 5);
    expect((await db.atlasDao.watchActiveLogNodes().first).length, 37);
    expect((await db.select(db.tasks).get()).length, 11);
    expect((await db.select(db.notificationStates).get()).length, 2);
    expect((await db.select(db.savedViews).get()).length, 4);
    expect((await db.select(db.journalDays).get()).length, 8);
    expect((await db.select(db.entityLinks).get()).length, initialLinks.length);

    // Run 500 km metric must still sum to 142.5 (never doubled to 285.0).
    final schemasAfterT2 = await db.atlasDao.watchActiveLogSchemas().first;
    final slugMap = <String, String>{for (final s in schemasAfterT2) s.slug: s.id};
    final runGoal = (await db.atlasDao.watchGoals().first)
        .firstWhere((g) => g.title == 'Run 500 km This Year');
    final runProgress = computeGoalProgress(
      goal: runGoal,
      milestones: const [],
      logNodes: await db.atlasDao.watchActiveLogNodes().first,
      slugToSchemaId: slugMap,
      linkedLogNodeIds: const {},
    );
    expect(runProgress.currentMetricValue, 142.5);

    // Soft-delete premade `sleep` schema and add a user goal inside premade Fitness.
    await (db.update(db.logSchemas)..where((t) => t.id.equals(sleepSchema.id)))
        .write(LogSchemasCompanion(deletedAtUtc: Value(fixedNow.millisecondsSinceEpoch)));
    final fitnessRegion =
        (await db.atlasDao.getRegions()).firstWhere((r) => r.name == 'Fitness');
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'user-goal-inside-fitness',
            regionId: fitnessRegion.id,
            title: 'User 5K PR',
            updatedHlc: clock.tick().serialize(),
          ),
        );

    // T3 = T1 + 3 days: Refresh restores soft-deleted schema, prunes old journal dates,
    // keeps counts exact, and preserves user goal.
    fixedNow = t1.add(const Duration(days: 3));
    await seeder.fillOrUpdate();

    expect((await db.atlasDao.getRegions()).length, 5);
    expect((await db.atlasDao.watchGoals().first).length, 11);
    expect((await db.atlasDao.watchAllActiveMilestones().first).length, 15);
    expect((await db.atlasDao.watchEras().first).length, 5);
    expect((await db.atlasDao.watchActiveLogNodes().first).length, 37);
    expect((await db.select(db.tasks).get()).length, 11);
    expect((await db.select(db.notificationStates).get()).length, 2);
    expect((await db.select(db.savedViews).get()).length, 4);
    expect((await db.select(db.journalDays).get()).length, 8);
    expect(
      (await db.atlasDao.watchActiveLogSchemas().first).any((s) => s.id == sleepSchema.id),
      isTrue,
    );

    // Old T1 journal date (t1 - 19d = 2026-12-05) should have been pruned.
    final journalDates =
        (await db.select(db.journalDays).get()).map((j) => j.logicalDate).toSet();
    expect(journalDates, contains('2026-12-27'));
    expect(journalDates, isNot(contains('2026-12-05')));

    // Clear removes 100% of premade entities, preserving only user goal & its Fitness region.
    final clearResult = await seeder.clear();
    expect(clearResult.preservedRegions, 1);
    expect((await db.atlasDao.watchGoals().first).map((g) => g.id), ['user-goal-inside-fitness']);
    expect((await db.atlasDao.getRegions()).map((r) => r.name), ['Fitness']);
    expect(await db.atlasDao.watchAllActiveMilestones().first, isEmpty);
    expect(await db.atlasDao.watchEras().first, isEmpty);
    expect(await db.atlasDao.watchActiveLogNodes().first, isEmpty);
    expect(await db.select(db.tasks).get(), isEmpty);
    expect(await db.select(db.notificationStates).get(), isEmpty);
    expect(await db.select(db.savedViews).get(), isEmpty);
    expect(await db.select(db.journalDays).get(), isEmpty);
    expect(await db.select(db.entityLinks).get(), isEmpty);
    expect(await db.atlasDao.watchActiveLogSchemas().first, isEmpty);

    // With user goal and its retained region removed, re-fill then clear leaves 0 regions and 0 FTS hits.
    await (db.delete(db.atlasGoals)..where((t) => t.id.equals('user-goal-inside-fitness'))).go();
    await (db.delete(db.atlasRegions)..where((t) => t.id.equals(fitnessRegion.id))).go();
    await seeder.fillOrUpdate();
    await seeder.clear();
    expect(await db.atlasDao.getRegions(), isEmpty);
    expect(await db.searchDao.search('Wayfinding', includePrivate: true), isEmpty);
  });

  test('upgrades a v1 premade profile cleanly to v6 without duplicates and upgrades tracked schemas', () async {
    final v1Seeder = PremadeProfileSeeder(
      db: db,
      clock: clock,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
      modules: PremadeProfileSeeder.defaultModules
          .where((m) =>
              m.moduleId != 'log_node_engine' &&
              m.moduleId != 'sparse_journal' &&
              m.moduleId != 'plan_module' &&
              m.moduleId != 'data_centre')
          .toList(growable: false),
    );
    await v1Seeder.fillOrUpdate();

    // Simulate legacy v1 manifest + old inline workout schema (no exercises, prefill false).
    final workout = (await db.logNodeDao.getSchemaBySlug('workout'))!;
    await (db.update(db.logSchemas)..where((t) => t.id.equals(workout.id))).write(
      const LogSchemasCompanion(prefillLastValues: Value(false)),
    );
    await db.into(db.logSchemaVersions).insertOnConflictUpdate(
          LogSchemaVersionsCompanion.insert(
            schemaId: workout.id,
            version: 1,
            definitionJson:
                '{"defaultChartMetric":"distance_km","aggregation":"sum","fields":['
                '{"key":"session_type","label":"Session Type","type":"select","options":["Running","Strength"]},'
                '{"key":"distance_km","label":"Distance","type":"number","unit":"km"}]}',
            createdAtUtc: fixedNow.millisecondsSinceEpoch,
            updatedHlc: clock.tick().serialize(),
          ),
        );
    final raw = await db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final v1Manifest = PremadeProfileManifest.tryParseJson(raw)!;
    await db.preferencesDao.setValue(
      kPrefPremadeProfileManifest,
      PremadeProfileManifest(
        version: 1,
        personaId: v1Manifest.personaId,
        seededAtUtc: v1Manifest.seededAtUtc,
        entityIds: v1Manifest.entityIds,
      ).toJsonString(),
    );

    final beforeStatus = await seeder.getStatus();
    expect(beforeStatus.installedVersion, 1);
    expect(beforeStatus.needsUpdate, isTrue);

    // Upgrade to v6.
    fixedNow = fixedNow.add(const Duration(hours: 2));
    final afterStatus = await seeder.fillOrUpdate();
    expect(afterStatus.installedVersion, 6);
    expect(afterStatus.needsUpdate, isFalse);

    expect((await db.atlasDao.getRegions()).length, 5);
    expect((await db.atlasDao.watchGoals().first).length, 10);
    final upgradedWorkout = (await db.logNodeDao.getSchemaById(workout.id))!;
    expect(upgradedWorkout.prefillLastValues, isTrue);
    final upgradedDef = (await db.logNodeDao.getSchemaVersion(workout.id, 1))!;
    expect(upgradedDef.definitionJson, contains('exercises'));

    final schemas = await db.atlasDao.watchActiveLogSchemas().first;
    expect(schemas.length, 5);
    final logs = await db.atlasDao.watchActiveLogNodes().first;
    expect(logs.length, 37);
    expect((await db.select(db.journalDays).get()).length, 8);
    expect((await db.select(db.tasks).get()).length, 11);
    expect((await db.select(db.notificationStates).get()).length, 2);
    expect((await db.select(db.savedViews).get()).length, 4);

    final slugMap = <String, String>{for (final s in schemas) s.slug: s.id};
    final runGoal = (await db.atlasDao.watchGoals().first)
        .firstWhere((g) => g.title == 'Run 500 km This Year');
    final runProgress = computeGoalProgress(
      goal: runGoal,
      milestones: const [],
      logNodes: logs,
      slugToSchemaId: slugMap,
      linkedLogNodeIds: const {},
    );
    expect(runProgress.currentMetricValue, 142.5);

    await seeder.clear();
    expect(await db.atlasDao.getRegions(), isEmpty);
    expect(await db.atlasDao.watchActiveLogNodes().first, isEmpty);
    expect(await db.select(db.notificationStates).get(), isEmpty);
    expect(await db.select(db.savedViews).get(), isEmpty);
    expect(await db.atlasDao.watchActiveLogSchemas().first, isEmpty);
  });

  test('upgrades a v2 premade profile cleanly to v6 with canonical mentions, On This Day echoes, and 10th-birthday page', () async {
    final v2Seeder = PremadeProfileSeeder(
      db: db,
      clock: clock,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
      modules: PremadeProfileSeeder.defaultModules
          .where((m) =>
              m.moduleId != 'sparse_journal' &&
              m.moduleId != 'plan_module' &&
              m.moduleId != 'data_centre')
          .toList(growable: false),
    );
    await v2Seeder.fillOrUpdate();

    final raw = await db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final v2Manifest = PremadeProfileManifest.tryParseJson(raw)!;
    await db.preferencesDao.setValue(
      kPrefPremadeProfileManifest,
      PremadeProfileManifest(
        version: 2,
        personaId: v2Manifest.personaId,
        seededAtUtc: v2Manifest.seededAtUtc,
        entityIds: v2Manifest.entityIds,
      ).toJsonString(),
    );

    final beforeStatus = await seeder.getStatus();
    expect(beforeStatus.installedVersion, 2);
    expect(beforeStatus.needsUpdate, isTrue);

    final afterStatus = await seeder.fillOrUpdate();
    expect(afterStatus.installedVersion, 6);
    expect(afterStatus.needsUpdate, isFalse);

    final journals = await db.select(db.journalDays).get();
    expect(journals.length, 8);
    final byDate = {for (final j in journals) j.logicalDate: j};

    // Today's entry uses canonical @[Title](goal:<uuid>) syntax.
    expect(
      byDate['2026-12-24']!.bodyMd,
      contains('@[Deliver Metro Rail Wayfinding Masterplan](goal:'),
    );
    // 2 days ago uses canonical #[Title](milestone:<uuid>) syntax.
    expect(
      byDate['2026-12-22']!.bodyMd,
      contains('#[Pass tactile braille & accessibility review](milestone:'),
    );
    // Private 19d entry remains private.
    expect(byDate['2026-12-05']!.isPrivate, isTrue);
    // 3 On This Day echoes + 10th birthday page.
    expect(byDate.containsKey('2025-12-24'), isTrue);
    expect(byDate.containsKey('2024-12-24'), isTrue);
    expect(byDate.containsKey('2022-12-24'), isTrue);
    expect(byDate.containsKey('2001-06-14'), isTrue);

    // On This Day Life Event log node present and metrics/drift untouched.
    final logs = await db.atlasDao.watchActiveLogNodes().first;
    expect(logs.length, 37);
    expect(
      logs.any((l) => l.logicalDate == '2025-12-24' && l.title == 'Completed Playbook Field Glare Tests'),
      isTrue,
    );
    expect((await db.select(db.savedViews).get()).length, 4);

    final schemas = await db.atlasDao.watchActiveLogSchemas().first;
    final slugMap = <String, String>{for (final s in schemas) s.slug: s.id};
    final goals = await db.atlasDao.watchGoals().first;
    final runGoal = goals.firstWhere((g) => g.title == 'Run 500 km This Year');
    expect(
      computeGoalProgress(
        goal: runGoal,
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      ).currentMetricValue,
      142.5,
    );
    final sleepGoal = goals.firstWhere((g) => g.title == 'Average 7.5h Sleep');
    expect(
      computeGoalProgress(
        goal: sleepGoal,
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      ).currentMetricValue,
      closeTo(7.1, 1e-6),
    );
    final driftGoal = goals.firstWhere(
      (g) => g.title == "Rebalance Leo's Education Fund & Will Review",
    );
    final signals = await db.atlasDao.watchAllGoalTouchSignals().first;
    final driftDates = signals
        .where((s) => s.goalId == driftGoal.id)
        .map((s) => LogicalDate.parse(s.logicalDate));
    expect(
      computeGoalDrift(
        goal: driftGoal,
        today: LogicalDate(2026, 12, 24),
        activityDates: driftDates,
      )!.untouchedDays,
      19,
    );

    await seeder.clear();
    expect(await db.select(db.journalDays).get(), isEmpty);
    expect(await db.atlasDao.watchActiveLogNodes().first, isEmpty);
    expect(await db.select(db.savedViews).get(), isEmpty);
    expect(await db.atlasDao.getRegions(), isEmpty);
  });

  test('upgrades a v3 premade profile cleanly to v5 with Plan tasks, checklists, recurrence, and notifications', () async {
    final v3Seeder = PremadeProfileSeeder(
      db: db,
      clock: clock,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
      modules: PremadeProfileSeeder.defaultModules
          .where((m) =>
              m.moduleId != 'plan_module' && m.moduleId != 'data_centre')
          .toList(growable: false),
    );
    await v3Seeder.fillOrUpdate();

    final raw = await db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final v3Manifest = PremadeProfileManifest.tryParseJson(raw)!;
    await db.preferencesDao.setValue(
      kPrefPremadeProfileManifest,
      PremadeProfileManifest(
        version: 3,
        personaId: v3Manifest.personaId,
        seededAtUtc: v3Manifest.seededAtUtc,
        entityIds: v3Manifest.entityIds,
      ).toJsonString(),
    );

    final beforeStatus = await seeder.getStatus();
    expect(beforeStatus.installedVersion, 3);
    expect(beforeStatus.needsUpdate, isTrue);

    final afterStatus = await seeder.fillOrUpdate();
    expect(afterStatus.installedVersion, 6);
    expect(afterStatus.needsUpdate, isFalse);

    final tasks = await db.select(db.tasks).get();
    expect(tasks.length, 11);
    expect((await db.atlasDao.watchActiveLogNodes().first).length, 37);
    expect((await db.select(db.savedViews).get()).length, 4);
    expect(
      tasks.any((t) =>
          t.title == 'Order warm deck string lights for summer' &&
          t.taskKind == 'anytime' &&
          t.scheduledDate == null),
      isTrue,
    );
    expect(
      tasks.any((t) =>
          t.title == 'Send transit signage revision invoice' &&
          t.taskKind == 'dated' &&
          t.scheduledDate == '2026-12-22' &&
          t.autoRollover),
      isTrue,
    );
    expect(
      tasks.any((t) =>
          t.title == 'Hip & ankle mobility routine' &&
          t.taskKind == 'dated' &&
          t.recurrenceRrule == 'FREQ=WEEKLY;BYDAY=TU,TH,SA'),
      isTrue,
    );
    final line2 = tasks.firstWhere(
      (t) => t.title == 'Finalize Line 2 arrow contrast mockups',
    );
    expect(line2.taskKind, 'dated');
    expect(line2.dueDate, isNull);
    expect(line2.checklistJson, contains('Export high-contrast yellow PDFs'));
    expect(line2.reminderAtUtc, isNotNull);

    final notifs = await db.select(db.notificationStates).get();
    expect(notifs.length, 2);

    // Drift goal remains untouched at 19d.
    final goals = await db.atlasDao.watchGoals().first;
    final driftGoal = goals.firstWhere(
      (g) => g.title == "Rebalance Leo's Education Fund & Will Review",
    );
    final signals = await db.atlasDao.watchAllGoalTouchSignals().first;
    final driftDates = signals
        .where((s) => s.goalId == driftGoal.id)
        .map((s) => LogicalDate.parse(s.logicalDate));
    expect(
      computeGoalDrift(
        goal: driftGoal,
        today: LogicalDate(2026, 12, 24),
        activityDates: driftDates,
      )!.untouchedDays,
      19,
    );

    await seeder.clear();
    expect(await db.select(db.tasks).get(), isEmpty);
    expect(await db.select(db.notificationStates).get(), isEmpty);
    expect(await db.select(db.savedViews).get(), isEmpty);
    expect(await db.atlasDao.getRegions(), isEmpty);
  });

  test('upgrades a v4 premade profile cleanly to v6 with Data Centre analytics history, Saved Views, and Maintenance timers', () async {
    final v4Seeder = PremadeProfileSeeder(
      db: db,
      clock: clock,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
      modules: PremadeProfileSeeder.defaultModules
          .where((m) => m.moduleId != 'data_centre')
          .toList(growable: false),
    );
    await v4Seeder.fillOrUpdate();

    final raw = await db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final v4Manifest = PremadeProfileManifest.tryParseJson(raw)!;
    await db.preferencesDao.setValue(
      kPrefPremadeProfileManifest,
      PremadeProfileManifest(
        version: 4,
        personaId: v4Manifest.personaId,
        seededAtUtc: v4Manifest.seededAtUtc,
        entityIds: v4Manifest.entityIds,
      ).toJsonString(),
    );

    final beforeStatus = await seeder.getStatus();
    expect(beforeStatus.installedVersion, 4);
    expect(beforeStatus.needsUpdate, isTrue);

    final afterStatus = await seeder.fillOrUpdate();
    expect(afterStatus.installedVersion, 6);
    expect(afterStatus.needsUpdate, isFalse);

    final logs = await db.atlasDao.watchActiveLogNodes().first;
    expect(logs.length, 37);
    expect(
      logs.any((l) => l.logicalDate == '2013-05-24' && l.title == 'Graduated Industrial Design'),
      isTrue,
    );
    expect(
      logs.any((l) => l.logicalDate == '2017-09-16' && l.title == 'Married Maya'),
      isTrue,
    );
    expect(
      logs.any((l) => l.logicalDate == '2022-08-19' && l.title == 'Leo Was Born'),
      isTrue,
    );

    final views = await db.select(db.savedViews).get();
    expect(views.length, 4);
    expect(
      views.map((v) => v.name).toSet(),
      {
        'Running Logbook',
        'Sleep Recovery Trend',
        'Coffee vs Sleep Correlation',
        'Birth-to-Future Life Arc',
      },
    );

    final schemas = await db.atlasDao.watchActiveLogSchemas().first;
    final slugMap = <String, String>{for (final s in schemas) s.slug: s.id};
    final goals = await db.atlasDao.watchGoals().first;
    final runGoal = goals.firstWhere((g) => g.title == 'Run 500 km This Year');
    expect(
      computeGoalProgress(
        goal: runGoal,
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      ).currentMetricValue,
      142.5,
    );
    final sleepGoal = goals.firstWhere((g) => g.title == 'Average 7.5h Sleep');
    expect(
      computeGoalProgress(
        goal: sleepGoal,
        milestones: const [],
        logNodes: logs,
        slugToSchemaId: slugMap,
        linkedLogNodeIds: const {},
      ).currentMetricValue,
      closeTo(7.1, 1e-6),
    );
    final driftGoal = goals.firstWhere(
      (g) => g.title == "Rebalance Leo's Education Fund & Will Review",
    );
    final signals = await db.atlasDao.watchAllGoalTouchSignals().first;
    final driftDates = signals
        .where((s) => s.goalId == driftGoal.id)
        .map((s) => LogicalDate.parse(s.logicalDate));
    expect(
      computeGoalDrift(
        goal: driftGoal,
        today: LogicalDate(2026, 12, 24),
        activityDates: driftDates,
      )!.untouchedDays,
      19,
    );

    await seeder.clear();
    expect(await db.select(db.savedViews).get(), isEmpty);
    expect(await db.atlasDao.watchActiveLogNodes().first, isEmpty);
    expect(await db.atlasDao.getRegions(), isEmpty);
  });

  test('upgrades a v5 premade profile cleanly to v6 adding 3 Maintenance timers without affecting drift', () async {
    await seeder.fillOrUpdate();
    final raw = await db.preferencesDao.getValue(kPrefPremadeProfileManifest);
    final manifest = PremadeProfileManifest.tryParseJson(raw)!;
    await db.preferencesDao.setValue(
      kPrefPremadeProfileManifest,
      PremadeProfileManifest(
        version: 5,
        personaId: manifest.personaId,
        seededAtUtc: manifest.seededAtUtc,
        entityIds: manifest.entityIds,
      ).toJsonString(),
    );

    expect((await seeder.getStatus()).needsUpdate, isTrue);
    final upgraded = await seeder.fillOrUpdate();
    expect(upgraded.installedVersion, 6);
    expect(upgraded.needsUpdate, isFalse);

    final tasks = await db.select(db.tasks).get();
    expect(tasks.length, 11);
    final maint = tasks.where((t) => t.taskKind == 'maintenance').toList();
    expect(maint.length, 3);
    expect(
      maint.map((t) => t.title).toSet(),
      {
        'Catch up with Sam over coffee',
        'Replace HVAC air filter',
        'Deep clean fridge & pantry',
      },
    );

    final goals = await db.atlasDao.watchGoals().first;
    final driftGoal = goals.firstWhere(
      (g) => g.title == "Rebalance Leo's Education Fund & Will Review",
    );
    final signals = await db.atlasDao.watchAllGoalTouchSignals().first;
    final driftDates = signals
        .where((s) => s.goalId == driftGoal.id)
        .map((s) => LogicalDate.parse(s.logicalDate));
    expect(
      computeGoalDrift(
        goal: driftGoal,
        today: LogicalDate(2026, 12, 24),
        activityDates: driftDates,
      )!.untouchedDays,
      19,
    );
  });
}
