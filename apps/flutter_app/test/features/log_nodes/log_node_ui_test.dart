import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/app/widgets/quick_add_sheet.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
import 'package:lifeos_app/features/atlas/domain/atlas_models.dart';
import 'package:lifeos_app/features/log_nodes/domain/log_schema_models.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;

  setUp(() {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        atlasClockProvider.overrideWithValue(() => fixedNow),
      ],
      child: const LifeOsApp(),
    );
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Quick-Add logs Workout with repeatable rows, Repeat Last prefill, and Clear', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Open Quick Add -> Workout.
      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Workout'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Log Workout'), findsOneWidget);

      // Select Strength + add one repeatable exercise row + duplicate it.
      await scrollAndTap(tester, find.widgetWithText(ChoiceChip, 'Strength'));
      await scrollAndTap(tester, find.text('Add Exercises row'));

      final exerciseField = find.widgetWithText(TextFormField, 'Exercise *').first;
      await tester.ensureVisible(exerciseField);
      await tester.enterText(exerciseField, 'Kettlebell Swing');
      await tester.pumpAndSettle();

      final dupButton = find.byTooltip('Duplicate row 1');
      await scrollAndTap(tester, dupButton);
      expect(find.text('#2'), findsOneWidget);

      await scrollAndTap(tester, find.widgetWithText(FilledButton, 'Save Workout'));

      // Verify Workout appears on Today.
      expect(find.text("Today's Logs"), findsOneWidget);
      expect(find.text('Strength'), findsOneWidget);

      // Re-open Workout from Quick Add -> Repeat Last banner pre-fills!
      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Workout'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Pre-filled from last Workout'), findsOneWidget);
      expect(find.text('#2'), findsOneWidget);

      // Tapping Clear resets draft and hides Repeat Last banner.
      await tester.tap(find.widgetWithText(TextButton, 'Clear'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pre-filled from last Workout'), findsNothing);
      expect(find.text('#2'), findsNothing);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Future Appointment links to Atlas Goal, shows on Today & timeline, and completes in 1 tap', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const hlc = '2026-12-24T12:00:00.000Z-0000-test';
      await db.into(db.atlasRegions).insert(
            AtlasRegionsCompanion.insert(
              id: 'reg-work',
              name: 'Career',
              updatedHlc: hlc,
            ),
          );
      await db.into(db.atlasGoals).insert(
            AtlasGoalsCompanion.insert(
              id: 'goal-launch',
              regionId: 'reg-work',
              title: 'Ship Studio Site',
              updatedHlc: hlc,
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Appointment'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Log Appointment'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Appointment title'),
        'Design Review Call',
      );
      await scrollAndTap(tester, find.widgetWithText(FilterChip, '1 day before'));
      await scrollAndTap(tester, find.widgetWithText(FilterChip, 'Ship Studio Site'));
      await scrollAndTap(
        tester,
        find.widgetWithText(FilledButton, 'Save Appointment'),
      );

      // Appears only once in Upcoming Appointments on Today (deduplicated).
      expect(find.text('Upcoming Appointments'), findsOneWidget);
      expect(find.text('Design Review Call'), findsOneWidget);

      // Also appears in Atlas Goal Activity Timeline.
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ship Studio Site'));
      await tester.pumpAndSettle();
      expect(find.text('Design Review Call'), findsOneWidget);

      // Back to Today and 1-tap complete the appointment -> moves to Today's Logs.
      Navigator.of(tester.element(find.text('Ship Studio Site'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Mark completed'));
      await tester.pumpAndSettle();
      expect(find.text('Upcoming Appointments'), findsNothing);
      expect(find.text("Today's Logs"), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Schema Studio creates custom schema, pins it, logs an entry, and versions field deprecation to v2', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Open Settings -> Schema Studio.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await scrollAndTap(tester, find.text('Open Schema Studio'));
      expect(find.text('Schema Studio'), findsOneWidget);

      // Create custom schema `Mood Check`.
      await tester.tap(find.widgetWithText(FilledButton, 'Schema'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Name'),
        'Mood Check',
      );
      await tester.pumpAndSettle();

      // Add field `Energy` (number).
      await scrollAndTap(tester, find.widgetWithText(OutlinedButton, 'Add Field'));
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextFormField, 'Label'),
        ),
        'Energy',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Add Field'));
      await tester.pumpAndSettle();

      await scrollAndTap(tester, find.widgetWithText(FilledButton, 'Create Schema'));

      await tester.scrollUntilVisible(
        find.text('Mood Check'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Mood Check'), findsOneWidget);
      expect(find.text('v1'), findsWidgets);

      // Log an entry directly from Schema Studio.
      final moodSchema = (await tester.runAsync(
        () => db.logNodeDao.getSchemaBySlug('mood_check'),
      ))!;
      final logBtn = find.text('Log').last;
      await tester.ensureVisible(logBtn);
      await tester.pumpAndSettle();
      await tester.tap(logBtn);
      await tester.pumpAndSettle();
      expect(find.text('Log Mood Check'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Energy'),
        '8',
      );
      await scrollAndTap(
        tester,
        find.widgetWithText(FilledButton, 'Save Mood Check'),
      );

      final nodes = (await tester.runAsync(
        () => (db.select(db.logNodes)
              ..where((t) => t.schemaId.equals(moodSchema.id)))
            .get(),
      ))!;
      expect(nodes.length, 1);

      // Edit Mood Check: deprecate `energy`, add `clarity` -> publishes v2.
      await tester.tap(find.text('Mood Check'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Schema'), findsOneWidget);

      await scrollAndTap(tester, find.byTooltip('Field options').first);
      await tester.tap(find.text('Deprecate field'));
      await tester.pumpAndSettle();

      await scrollAndTap(tester, find.widgetWithText(OutlinedButton, 'Add Field'));
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextFormField, 'Label'),
        ),
        'Clarity',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Add Field'));
      await tester.pumpAndSettle();

      await scrollAndTap(tester, find.widgetWithText(FilledButton, 'Save Schema'));

      final updated = (await tester.runAsync(
        () => db.logNodeDao.getSchemaById(moodSchema.id),
      ))!;
      expect(updated.currentVersion, 2);
      final v2 = (await tester.runAsync(
        () => db.logNodeDao.getSchemaVersion(moodSchema.id, 2),
      ))!;
      final v2Def = LogSchemaDefinition.tryParseJson(v2.definitionJson)!;
      expect(v2Def.fieldByKey('energy')?.deprecated, isTrue);
      expect(v2Def.fieldByKey('clarity'), isNotNull);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Search opens LogNodeEditorSheet and Workout distance_km updates Atlas log_metric goal live', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const hlc = '2026-12-24T12:00:00.000Z-0000-test';
      await db.into(db.atlasRegions).insert(
            AtlasRegionsCompanion.insert(
              id: 'reg-fit',
              name: 'Fitness',
              updatedHlc: hlc,
            ),
          );
      await db.into(db.atlasGoals).insert(
            AtlasGoalsCompanion.insert(
              id: 'goal-run',
              regionId: 'reg-fit',
              title: 'Run 100 km',
              progressMode: const Value('log_metric'),
              metricRuleJson: Value(
                const MetricRule(
                  schemaId: 'workout',
                  fieldKey: 'distance_km',
                  aggregation: MetricAggregation.sum,
                  targetValue: 100,
                ).toJsonString(),
              ),
              updatedHlc: hlc,
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Log a 15.5 km Running workout via Quick Add.
      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Workout'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title (optional)'),
        'Waterfront Dawn Run',
      );
      await scrollAndTap(tester, find.widgetWithText(ChoiceChip, 'Running'));
      final distField = find.widgetWithText(TextFormField, 'Distance (km)');
      await tester.ensureVisible(distField);
      await tester.enterText(distField, '15.5');
      await scrollAndTap(tester, find.widgetWithText(FilledButton, 'Save Workout'));

      // Verify Atlas live metric rolled up to 15.5 / 100 km.
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      expect(find.text('15.5 / 100 km'), findsOneWidget);

      // Search for the workout and tap it -> opens LogNodeEditorSheet.
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Waterfront');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Waterfront Dawn Run'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Workout'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });
}
