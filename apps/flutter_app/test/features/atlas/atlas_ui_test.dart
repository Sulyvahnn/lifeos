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
      await tester.ensureVisible(darkBtn);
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
      await tester.tap(find.text('Life Chapters'));
      await tester.pumpAndSettle();

      expect(find.text('University Years'), findsOneWidget);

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
}
