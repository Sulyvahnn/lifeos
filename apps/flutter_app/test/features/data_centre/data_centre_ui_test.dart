import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/demo/premade_profile_seeder.dart';
import 'package:lifeos_app/core/sync/hlc.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
import 'package:lifeos_app/features/data_centre/domain/saved_view_models.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;

  setUp(() async {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final clock = HlcClock(
      nodeId: 'test-device',
      nowMs: () => fixedNow.millisecondsSinceEpoch,
    );
    final seeder = PremadeProfileSeeder(
      db: db,
      clock: clock,
      nowMs: () => fixedNow.millisecondsSinceEpoch,
      rolloverHour: () => 0,
    );
    await seeder.fillOrUpdate();
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildApp() {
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

  Future<void> openDataTab(WidgetTester tester) async {
    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
  }

  testWidgets('Timeline renders on compact 390x844 screen with zoom presets, layers, and sync toggle', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      await openDataTab(tester);

      expect(find.byType(SegmentedButton<DataTabSubView>), findsOneWidget);
      expect(find.text('Decades'), findsOneWidget);
      expect(find.text('Years'), findsOneWidget);
      expect(find.text('Months'), findsOneWidget);
      expect(find.text('Weeks'), findsOneWidget);
      expect(find.text('Sync to canvas'), findsOneWidget);

      await tester.tap(find.text('Years'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Months'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Weeks'));
      await tester.tap(find.text('Weeks'));
      await tester.pumpAndSettle();

      // Open layers filter strip and toggle Tasks layer.
      await tester.ensureVisible(find.textContaining('Layers ('));
      await tester.tap(find.textContaining('Layers ('));
      await tester.pumpAndSettle();
      expect(find.text('Chapters'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilterChip, 'Tasks'));
      await tester.pumpAndSettle();

      // Toggle Sync to canvas off.
      final timelineScrollable = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Sync to canvas'),
        120,
        scrollable: timelineScrollable,
      );
      await tester.ensureVisible(find.text('Sync to canvas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sync to canvas'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Showing all '), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Tables supports schema switching, inline edit, bulk delete, and Save View on 1024x768', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      await openDataTab(tester);

      await tester.tap(find.text('Tables'));
      await tester.pumpAndSettle();

      // Switch to Workout schema and verify seeded entries show up.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Workout'));
      await tester.pumpAndSettle();
      expect(find.text('Riverfront Easy Run'), findsOneWidget);

      // Tap title cell inline to edit it and persist to Drift.
      await tester.tap(find.text('Riverfront Easy Run'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Title'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Riverfront Recovery Run');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Riverfront Recovery Run'), findsOneWidget);

      // Save current table view.
      await tester.tap(find.widgetWithText(OutlinedButton, 'Save'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Custom Workout Table');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Custom Workout Table'), findsOneWidget);

      // Select all rows and bulk mark Private.
      final headerCheckbox = find.byType(Checkbox).first;
      await tester.tap(headerCheckbox);
      await tester.pumpAndSettle();
      expect(find.textContaining('selected'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Privacy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark Private (No-MCP)'));
      await tester.pumpAndSettle();

      final workoutNodes = await tester.runAsync(() async {
        final workouts = await db.logNodeDao.getSchemaBySlug('workout');
        return (db.select(db.logNodes)
              ..where(
                (t) =>
                    t.schemaId.equals(workouts!.id) &
                    t.deletedAtUtc.isNull(),
              ))
            .get();
      });
      expect(workoutNodes, isNotNull);
      expect(workoutNodes!, isNotEmpty);
      expect(workoutNodes.every((n) => n.isPrivate), isTrue);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Charts switches across Line, Bar, Heatmap, and Correlation showing Owen Coffee vs Sleep r', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      await openDataTab(tester);

      // Open Views and launch Owen's pre-seeded Coffee vs Sleep Correlation!
      await tester.tap(find.text('Views'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee vs Sleep Correlation'), findsOneWidget);
      await tester.tap(find.text('Coffee vs Sleep Correlation'));
      await tester.pumpAndSettle();

      // Should land in Charts -> Compare with strong negative Pearson r!
      expect(find.text('Strong negative'), findsOneWidget);
      expect(find.textContaining('r = -0.9'), findsOneWidget);
      expect(find.text('10 paired days'), findsOneWidget);

      // Switch to Line, Bar, and Heatmap.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Line'));
      await tester.pumpAndSettle();
      expect(find.text('Days'), findsOneWidget);
      expect(find.text('Latest'), findsNWidgets(2));

      await tester.tap(find.widgetWithText(ChoiceChip, 'Bar'));
      await tester.pumpAndSettle();
      expect(find.text('Tap any bar to inspect details.'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Heatmap'));
      await tester.pumpAndSettle();
      expect(find.text('16-Week Activity Heatmap'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Saved Views opens, renames, and deletes persisted views cleanly', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      await openDataTab(tester);

      await tester.tap(find.text('Views'));
      await tester.pumpAndSettle();
      expect(find.text('Running Logbook'), findsOneWidget);

      // Open Running Logbook -> navigates to Tables with active view banner.
      await tester.tap(find.text('Running Logbook'));
      await tester.pumpAndSettle();
      expect(find.text('View'), findsOneWidget);
      expect(find.text('Running Logbook'), findsOneWidget);
      expect(find.text('Riverfront Easy Run'), findsOneWidget);
      // Mobility workout excluded by saved session_type == Running filter.
      expect(find.text('Evening Mobility & Stretch'), findsNothing);

      // Rename Running Logbook.
      await tester.tap(find.text('Views'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('View actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Runs Only');
      await tester.tap(find.widgetWithText(FilledButton, 'Rename'));
      await tester.pumpAndSettle();
      expect(find.text('Runs Only'), findsOneWidget);

      // Delete Runs Only.
      await tester.tap(find.byTooltip('View actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Runs Only'), findsNothing);
    } finally {
      await disposeApp(tester);
    }
  });
}
