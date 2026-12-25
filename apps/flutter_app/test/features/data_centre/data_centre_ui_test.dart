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

  Future<void> openAtlasTimeline(WidgetTester tester) async {
    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
  }

  testWidgets('Timeline lives in Atlas with zoom presets, top-bar Filter sheet, and sync toggle', (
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
      await openAtlasTimeline(tester);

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

      // Open TimelineFilterSheet from top ribbon Filter icon and toggle Tasks.
      await tester.tap(find.byKey(const Key('top_filter_button')));
      await tester.pumpAndSettle();
      expect(find.text('Timeline Layers & Filter'), findsOneWidget);
      expect(find.text('Chapters'), findsWidgets);
      await tester.tap(find.widgetWithText(FilterChip, 'Tasks'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Timeline Layers & Filter'))).pop();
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

  testWidgets('Data -> Logs supports switching types, inline edit, bulk privacy, LogsFilterSheet, and Save View', (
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

      // Data opens directly on Logs.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Workout'));
      await tester.pumpAndSettle();
      expect(find.text('Riverfront Easy Run'), findsOneWidget);

      // Verify LogsFilterSheet opens from top ribbon.
      await tester.tap(find.byKey(const Key('top_filter_button')));
      await tester.pumpAndSettle();
      expect(find.text('Filter Logs'), findsOneWidget);
      Navigator.of(tester.element(find.text('Filter Logs'))).pop();
      await tester.pumpAndSettle();

      // Tap title cell inline to edit it and persist to Drift.
      await tester.tap(find.text('Riverfront Easy Run'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Title'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        'Riverfront Recovery Run',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Riverfront Recovery Run'), findsOneWidget);

      // Save current Logs view via global top-bar Saved Views sheet.
      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('save_current_view_button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Custom Workout Table',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Saved Views'))).pop();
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

  testWidgets('Global Saved Views jumps straight from Today to Data -> Charts (Coffee vs Sleep r) and Atlas -> Timeline', (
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

      // From Today, open global Saved Views and launch Coffee vs Sleep Correlation!
      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      expect(find.text('Coffee vs Sleep Correlation'), findsOneWidget);
      await tester.tap(find.text('Coffee vs Sleep Correlation'));
      await tester.pumpAndSettle();

      // Should land directly in Data -> Charts -> Compare with strong negative Pearson r!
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

      // Jump across tabs to Atlas -> Timeline via global Saved Views.
      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Birth-to-Future Life Arc'));
      await tester.pumpAndSettle();
      expect(find.text('Decades'), findsOneWidget);
      expect(find.text('Sync to canvas'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Global Saved Views opens, renames, and deletes persisted views cleanly', (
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

      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      expect(find.text('Running Logbook'), findsOneWidget);

      // Open Running Logbook -> navigates to Data -> Logs with active view banner.
      await tester.tap(find.text('Running Logbook'));
      await tester.pumpAndSettle();
      expect(find.text('View'), findsOneWidget);
      expect(find.text('Running Logbook'), findsOneWidget);
      expect(find.text('Riverfront Easy Run'), findsOneWidget);
      // Mobility workout excluded by saved session_type == Running filter.
      expect(find.text('Evening Mobility & Stretch'), findsNothing);

      // Rename Running Logbook.
      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('View actions').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Runs Only');
      await tester.tap(find.widgetWithText(FilledButton, 'Rename'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Runs Only'),
        ),
        findsOneWidget,
      );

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
