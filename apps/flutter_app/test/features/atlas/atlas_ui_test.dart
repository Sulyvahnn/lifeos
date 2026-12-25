import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/sync/change_log_writer.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';
import 'package:lifeos_app/core/theme/lifeos_tokens.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
import 'package:lifeos_app/features/atlas/application/atlas_repository.dart';
import 'package:lifeos_app/features/atlas/domain/atlas_models.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;
  late HlcClock clock;
  late UuidV7 uuid;
  late ChangeLogWriter writer;
  late AtlasRepository repo;

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    clock = HlcClock(
      nodeId: 'test-device',
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    uuid = UuidV7(nowMs: () => fixedNow.millisecondsSinceEpoch);
    writer = ChangeLogWriter(dao: db.changeLogDao, clock: clock, uuidV7: uuid);
    repo = AtlasRepository(
      db: db,
      changeLogWriter: writer,
      uuidV7: uuid,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        atlasClockProvider.overrideWithValue(() => fixedNow),
        uuidV7Provider.overrideWithValue(uuid),
        hlcClockProvider.overrideWithValue(clock),
      ],
      child: const LifeOsApp(),
    );
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  Future<void> openAtlasTab(WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
  }

  testWidgets('seeds starter regions, creates a region, and creates a milestone goal end-to-end', (
    tester,
  ) async {
    try {
      await openAtlasTab(tester);

      expect(find.text('Shape your Atlas'), findsOneWidget);
      await tester.tap(find.text('Add Starter Regions'));
      await tester.pumpAndSettle();

      expect(find.text('Health'), findsOneWidget);
      expect(find.text('Craft'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Relationships'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Relationships'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Growth'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Growth'), findsOneWidget);

      // Scroll back to top to reach the Region button and Health card.
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 800));
      await tester.pumpAndSettle();

      // Toggle Edit mode to create a custom region and add a goal.
      await tester.tap(find.byKey(const Key('top_edit_button')));
      await tester.pumpAndSettle();

      // Create a custom region via RegionEditorSheet.
      await tester.tap(find.widgetWithText(FilledButton, 'Region'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Creativity',
      );
      final createRegionButton = find.text('Create Region');
      await tester.ensureVisible(createRegionButton);
      await tester.tap(createRegionButton);
      await tester.pumpAndSettle();

      // Verify saved in SQLite.
      expect(
        (await db.atlasDao.getRegions()).any((r) => r.name == 'Creativity'),
        isTrue,
      );

      // Add a Milestones goal on Health.
      await tester.tap(find.text('Add goal').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Run a Marathon',
      );
      await tester.ensureVisible(find.text('Milestones'));
      await tester.tap(find.text('Milestones'));
      await tester.pumpAndSettle();
      final createGoalButton = find.text('Create Goal');
      await tester.ensureVisible(createGoalButton);
      await tester.tap(createGoalButton);
      await tester.pumpAndSettle();

      expect(find.text('Run a Marathon'), findsOneWidget);
      expect(find.text('0 / 0 milestones'), findsOneWidget);

      // Open GoalDetailPage and add 2 milestones.
      await tester.tap(find.text('Run a Marathon'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Milestone'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'First 10K',
      );
      await tester.tap(find.text('Add Milestone'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Milestone'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Half Marathon',
      );
      await tester.tap(find.text('Add Milestone'));
      await tester.pumpAndSettle();

      expect(find.text('0 / 2 milestones'), findsOneWidget);

      // Toggle first milestone -> 50% (1 / 2 milestones).
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(find.text('1 / 2 milestones'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      // Toggle second milestone -> 100%.
      await tester.tap(find.byType(Checkbox).last);
      await tester.pumpAndSettle();
      expect(find.text('2 / 2 milestones'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('All milestones complete'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('manual goal adjusts progress on detail page and log_metric aggregates seeded logs', (
    tester,
  ) async {
    try {
      final region = await repo.createRegion(name: 'Health');
      await repo.createGoal(
        regionId: region.id,
        title: 'Read 20 Books',
        progressMode: GoalProgressMode.manual,
        manualProgressPct: 40,
      );

      final hlc = clock.tick().serialize();
      await db.into(db.logSchemas).insert(
            LogSchemasCompanion.insert(
              id: 'schema-run',
              slug: 'running',
              name: 'Running',
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logSchemaVersions).insert(
            LogSchemaVersionsCompanion.insert(
              schemaId: 'schema-run',
              version: 1,
              definitionJson:
                  '{"fields":[{"key":"distance_km","label":"Distance","type":"number","unit":"km"}]}',
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logNodes).insert(
            LogNodesCompanion.insert(
              id: 'run-1',
              schemaId: 'schema-run',
              schemaVersion: 1,
              logicalDate: '2026-12-20',
              occurredAtUtc: fixedNow.millisecondsSinceEpoch,
              payloadJson: const Value('{"distance_km":12.5}'),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logNodes).insert(
            LogNodesCompanion.insert(
              id: 'run-2',
              schemaId: 'schema-run',
              schemaVersion: 1,
              logicalDate: '2026-12-22',
              occurredAtUtc: fixedNow.millisecondsSinceEpoch,
              payloadJson: const Value('{"distance_km":17.5}'),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await repo.createGoal(
        regionId: region.id,
        title: 'Run 100 km',
        progressMode: GoalProgressMode.logMetric,
        metricRule: const MetricRule(
          schemaId: 'running',
          fieldKey: 'distance_km',
          aggregation: MetricAggregation.sum,
          targetValue: 100,
        ),
      );

      await openAtlasTab(tester);

      expect(find.text('30 / 100 km'), findsOneWidget);
      expect(find.text('30%'), findsOneWidget);

      await tester.tap(find.text('Read 20 Books'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+5%'));
      await tester.pumpAndSettle();

      expect(find.text('45%'), findsWidgets);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('drift indicator renders and respects Settings toggle, and Search opens GoalDetailPage', (
    tester,
  ) async {
    try {
      final oldMs = DateTime.utc(2026, 12, 6, 12).millisecondsSinceEpoch;
      final oldUuid = UuidV7(nowMs: () => oldMs);
      final oldRepo = AtlasRepository(
        db: db,
        changeLogWriter: writer,
        uuidV7: oldUuid,
        nowMs: () => oldMs,
      );
      final region = await oldRepo.createRegion(name: 'Growth');
      await oldRepo.createGoal(
        regionId: region.id,
        title: 'Learn Spanish',
      );

      await openAtlasTab(tester);
      expect(find.text('Untouched 18d'), findsOneWidget);

      // Disable drift indicators in Settings.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final driftSwitch = find.text('Atlas Drift Indicators');
      await tester.ensureVisible(driftSwitch);
      await tester.tap(driftSwitch);
      await tester.pumpAndSettle();
      expect(await db.preferencesDao.getValue(kPrefAtlasDriftEnabled), 'false');

      // Toggle Dark mode in the same visit to verify Dark token rendering.
      final darkBtn = find.text('Dark');
      await tester.scrollUntilVisible(
        darkBtn,
        -250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(darkBtn);
      await tester.pumpAndSettle();
      await tester.tap(darkBtn);
      await tester.pumpAndSettle();

      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Untouched 18d'), findsNothing);
      final ctx = tester.element(find.byType(Scaffold).first);
      expect(ctx.tokens.canvas, LifeOsTokens.dark.canvas);

      // Search Sheet opens GoalDetailPage when tapping a goal hit.
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Spanish');
      await tester.pumpAndSettle();
      expect(find.text('Goal'), findsOneWidget);
      await tester.tap(find.text('Learn Spanish').last);
      await tester.pumpAndSettle();
      expect(find.text('Activity Timeline'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('GoalDetailPage activity timeline filters Journal, Logs, and Tasks', (
    tester,
  ) async {
    try {
      final region = await repo.createRegion(name: 'Craft');
      final goal = await repo.createGoal(
        regionId: region.id,
        title: 'Launch Studio',
      );
      final hlc = clock.tick().serialize();
      final nowMs = fixedNow.millisecondsSinceEpoch;

      await db.into(db.journalDays).insert(
            JournalDaysCompanion.insert(
              logicalDate: '2026-12-23',
              bodyMd: const Value('Sketched logo concept'),
              createdAtUtc: nowMs,
              updatedAtUtc: nowMs,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'task-act',
              title: 'Register domain',
              scheduledDate: const Value('2026-12-24'),
              createdAtUtc: nowMs,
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
              createdAtUtc: nowMs,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.entityLinks).insert(
            EntityLinksCompanion.insert(
              id: uuid.generate(),
              sourceType: 'task',
              sourceId: 'task-act',
              targetType: 'goal',
              targetId: goal.id,
              linkKind: const Value('manual'),
              createdAtUtc: nowMs,
              updatedHlc: hlc,
            ),
          );

      await openAtlasTab(tester);
      await tester.tap(find.text('Launch Studio'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Register domain'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Register domain'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Sketched logo concept'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Sketched logo concept'), findsOneWidget);

      await tester.ensureVisible(find.text('Tasks'));
      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      expect(find.text('Register domain'), findsOneWidget);
      expect(find.text('Sketched logo concept'), findsNothing);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Life Chapters sub-view creates ongoing chapter and shows past chapters below', (
    tester,
  ) async {
    try {
      await repo.createEra(
        title: 'University Years',
        subtitle: 'Computer Science',
        startDate: '2016-09-01',
        endDate: '2020-05-31',
      );

      await openAtlasTab(tester);
      await tester.tap(find.text('Chapters'));
      await tester.pumpAndSettle();

      expect(find.text('University Years'), findsOneWidget);

      await tester.tap(find.byKey(const Key('top_edit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Chapter'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Builder Era',
      );
      await tester.tap(find.text('Add Chapter'));
      await tester.pumpAndSettle();

      expect(find.text('Builder Era'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);
      // Builder Era (ongoing) renders above University Years.
      final ongoingY = tester.getTopLeft(find.text('Builder Era')).dy;
      final pastY = tester.getTopLeft(find.text('University Years')).dy;
      expect(ongoingY, lessThan(pastY));
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('orders goals deterministically by status, targetDate, then title', (
    tester,
  ) async {
    try {
      final region = await repo.createRegion(name: 'Focus');
      await repo.createGoal(
        regionId: region.id,
        title: 'Abandoned Item',
        status: GoalStatus.abandoned,
      );
      await repo.createGoal(
        regionId: region.id,
        title: 'Achieved Item',
        status: GoalStatus.achieved,
      );
      await repo.createGoal(
        regionId: region.id,
        title: 'Paused Item',
        status: GoalStatus.paused,
      );
      await repo.createGoal(
        regionId: region.id,
        title: 'zeta no date',
        status: GoalStatus.active,
      );
      await repo.createGoal(
        regionId: region.id,
        title: 'Alpha no date',
        status: GoalStatus.active,
      );
      await repo.createGoal(
        regionId: region.id,
        title: 'Later target',
        status: GoalStatus.active,
        targetDate: '2027-06-01',
      );
      await repo.createGoal(
        regionId: region.id,
        title: 'Earlier target',
        status: GoalStatus.active,
        targetDate: '2027-01-15',
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          atlasClockProvider.overrideWithValue(() => fixedNow),
        ],
      );
      final sub = container.listen(
        atlasRegionsOverviewProvider,
        (_, _) {},
        fireImmediately: true,
      );
      try {
        await openAtlasTab(tester);
        await tester.pumpAndSettle();
        final loaded =
            container.read(atlasRegionsOverviewProvider).requireValue;
        expect(
          loaded.single.goals.map((g) => g.goal.title).toList(),
          [
            'Earlier target',
            'Later target',
            'Alpha no date',
            'zeta no date',
            'Paused Item',
            'Achieved Item',
            'Abandoned Item',
          ],
        );
      } finally {
        sub.close();
        container.dispose();
      }
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('GoalEditorSheet log_metric stays on Custom and reacts when typing a catalog slug', (
    tester,
  ) async {
    try {
      final region = await repo.createRegion(name: 'Health');
      final hlc = clock.tick().serialize();
      await db.into(db.logSchemas).insert(
            LogSchemasCompanion.insert(
              id: 'schema-workout',
              slug: 'workout',
              name: 'Workout',
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logSchemaVersions).insert(
            LogSchemaVersionsCompanion.insert(
              schemaId: 'schema-workout',
              version: 1,
              definitionJson:
                  '{"fields":[{"key":"distance_km","label":"Distance","type":"number","unit":"km"}]}',
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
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
              definitionJson:
                  '{"fields":[{"key":"duration_hrs","label":"Duration","type":"number","unit":"hrs"},{"key":"quality","label":"Quality","type":"rating"}]}',
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logNodes).insert(
            LogNodesCompanion.insert(
              id: 'sleep-1',
              schemaId: 'schema-sleep',
              schemaVersion: 1,
              logicalDate: '2026-12-23',
              occurredAtUtc: fixedNow.millisecondsSinceEpoch,
              payloadJson: const Value('{"duration_hrs":7.5,"quality":4}'),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );

      await openAtlasTab(tester);
      // Read-first Goals hides Add goal until Edit mode is enabled.
      expect(find.text('Add goal'), findsNothing);
      await tester.tap(find.byKey(const Key('top_edit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add goal'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Sleep Goal',
      );
      await tester.ensureVisible(find.text('Log Metric'));
      await tester.tap(find.text('Log Metric'));
      await tester.pumpAndSettle();

      // Pick Workout from dropdown.
      final schemaDropdown = find.byKey(
        const ValueKey<String>('metric_schema_dd___custom_schema__'),
      );
      await tester.ensureVisible(schemaDropdown);
      await tester.tap(schemaDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Workout (workout)').last);
      await tester.pumpAndSettle();
      expect(find.text('Distance (km)'), findsOneWidget);

      // Switch to Custom schema slug or ID — must NOT snap back to Workout.
      final workoutDropdown = find.byKey(
        const ValueKey<String>('metric_schema_dd_workout'),
      );
      await tester.ensureVisible(workoutDropdown);
      await tester.tap(workoutDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom schema slug or ID').last);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('metric_schema_dd___custom_schema__')),
        findsOneWidget,
      );

      // Type "sleep" — field chips should appear immediately.
      final slugField = find.widgetWithText(TextFormField, 'Schema ID or slug');
      await tester.ensureVisible(slugField);
      await tester.enterText(slugField, 'sleep');
      await tester.pumpAndSettle();
      expect(find.text('Duration (hrs)'), findsOneWidget);
      expect(find.text('Quality'), findsOneWidget);

      await tester.tap(find.text('Duration (hrs)'));
      await tester.pumpAndSettle();

      final targetField = find.widgetWithText(TextFormField, 'Target value');
      await tester.ensureVisible(targetField);
      await tester.enterText(targetField, '7.5');
      await tester.pumpAndSettle();

      final createButton = find.text('Create Goal');
      await tester.ensureVisible(createButton);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      expect(find.text('Sleep Goal'), findsOneWidget);
      expect(find.text('7.5 / 7.5 hrs'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(
        (await db.atlasDao.getGoalsByRegion(region.id)).single.progressMode,
        'log_metric',
      );
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('editing a Life Chapter linked to an archived region preserves regionId and labels it Archived', (
    tester,
  ) async {
    try {
      final activeRegion = await repo.createRegion(name: 'Current');
      final archivedRegion = await repo.createRegion(name: 'Legacy');
      await repo.setRegionArchived(archivedRegion.id, archived: true);
      final era = await repo.createEra(
        title: 'Old Chapter',
        startDate: '2020-01-01',
        endDate: '2022-01-01',
        regionId: archivedRegion.id,
      );

      await openAtlasTab(tester);
      await tester.tap(find.text('Chapters'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Old Chapter'));
      await tester.pumpAndSettle();
      expect(find.text('Legacy (Archived)'), findsOneWidget);
      expect(find.text(activeRegion.name), findsNothing);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subtitle (optional)'),
        'Updated subtitle',
      );
      final saveBtn = find.text('Save Chapter');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      final reloaded = await db.atlasDao.getEraById(era.id);
      expect(reloaded!.regionId, archivedRegion.id);
      expect(reloaded.subtitle, 'Updated subtitle');
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('region archive, Show archived toggle, restore, and reorder with hidden archived region', (
    tester,
  ) async {
    try {
      final r1 = await repo.createRegion(name: 'Alpha', sortOrder: 0);
      final r2 = await repo.createRegion(name: 'Middle', sortOrder: 1);
      final r3 = await repo.createRegion(name: 'Omega', sortOrder: 2);
      await repo.setRegionArchived(r2.id, archived: true);

      await openAtlasTab(tester);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Middle'), findsNothing);
      expect(find.text('Omega'), findsOneWidget);
      expect(find.byTooltip('Region options'), findsNothing);

      // Toggle Edit mode to reorder Omega above Alpha while Middle is hidden.
      await tester.tap(find.byKey(const Key('top_edit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Region options').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move up'));
      await tester.pumpAndSettle();

      final afterReorder = await db.atlasDao.getRegions(includeArchived: true);
      expect(
        afterReorder.map((r) => r.id).toList(),
        [r3.id, r2.id, r1.id],
      );
      expect(
        afterReorder.map((r) => r.sortOrder).toList(),
        [0, 1, 2],
      );

      // Open AtlasFilterSheet, enable Show archived regions, and restore Middle.
      await tester.tap(find.byKey(const Key('top_filter_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show archived regions'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Filter Atlas'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Middle'), findsOneWidget);

      await tester.tap(find.byTooltip('Region options').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();

      expect((await db.atlasDao.getRegionById(r2.id))!.archivedAtUtc, isNull);
    } finally {
      await disposeApp(tester);
    }
  });
}
