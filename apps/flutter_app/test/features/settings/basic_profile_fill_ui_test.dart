import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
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

  testWidgets('Settings Fill Basic Profile populates Today, Atlas, Plan, and global Saved Views, then Clear restores empty state', (
    tester,
  ) async {
    try {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Default Today header has no profile name yet.
      expect(find.textContaining('Owen Mercer'), findsNothing);

      // Open full-page Settings and tap Fill Basic Profile.
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      final fillButton = find.text('Fill Basic Profile');
      await tester.scrollUntilVisible(
        fillButton,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(fillButton);
      await tester.pumpAndSettle();
      await tester.tap(fillButton);
      await tester.pumpAndSettle();

      expect(find.text('Clear Premade Profile'), findsOneWidget);
      expect(find.text('Refresh Premade Profile'), findsOneWidget);

      // Close Settings and check Today identity line + unified day activity.
      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();
      expect(find.textContaining('Owen Mercer · Age '), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Morning Kettlebell Strength'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Morning Kettlebell Strength'), findsOneWidget);
      // Future appointment does not clutter Today.
      expect(find.text('Upcoming Appointments'), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const Key('today_maintenance_card')),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byKey(const Key('today_maintenance_card')), findsOneWidget);
      expect(find.text('1 overdue'), findsOneWidget);
      expect(find.text('1 soon'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('On This Day'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('On This Day'), findsOneWidget);

      // Switch to Atlas and verify seeded regions, goals, metrics, drift, and Chapters.
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();

      expect(find.text('Family'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Wayfinding Career'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Wayfinding Career'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('142.5 / 500 km'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('142.5 / 500 km'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Untouched 19d'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Untouched 19d'), findsOneWidget);

      // Switch to Chapters via docked bottom sub-tab bar.
      await tester.tap(find.text('Chapters'));
      await tester.pumpAndSettle();
      expect(
        find.text('Fatherhood & Independent Wayfinding Practice'),
        findsOneWidget,
      );
      expect(find.text('Ongoing'), findsOneWidget);

      // Switch to Plan tab and verify Calendar & Tasks seeded for Owen.
      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Finalize Line 2 arrow contrast mockups'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.text('Finalize Line 2 arrow contrast mockups'),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('bottom_sub_tab_bar')),
          matching: find.text('Tasks'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Anytime (1)'), findsOneWidget);
      expect(find.text('Maintenance (3)'), findsOneWidget);
      expect(find.text('Due & Overdue'), findsOneWidget);
      expect(
        find.text('Send transit signage revision invoice'),
        findsOneWidget,
      );
      expect(find.text('Hip & ankle mobility routine'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Catch up with Sam over coffee'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Maintenance Overdue'), findsOneWidget);
      expect(find.text('Catch up with Sam over coffee'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Replace HVAC air filter'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('To-Do Soon'), findsOneWidget);
      expect(find.text('Replace HVAC air filter'), findsOneWidget);

      // Open global Saved Views sheet and verify Owen Mercer v6 presets populate.
      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      expect(find.text('Running Logbook'), findsOneWidget);
      expect(find.text('Sleep Recovery Trend'), findsOneWidget);
      expect(find.text('Coffee vs Sleep Correlation'), findsOneWidget);
      expect(find.text('Birth-to-Future Life Arc'), findsOneWidget);
      Navigator.of(tester.element(find.text('Saved Views'))).pop();
      await tester.pumpAndSettle();

      // Open Settings and clear premade profile.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final clearButton = find.text('Clear Premade Profile');
      await tester.scrollUntilVisible(
        clearButton,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(clearButton);
      await tester.pumpAndSettle();
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
      await tester.pumpAndSettle();

      expect(find.text('Fill Basic Profile'), findsOneWidget);

      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      // Global Saved Views cleared.
      await tester.tap(find.byKey(const Key('saved_views_button')));
      await tester.pumpAndSettle();
      expect(find.text('No saved views yet'), findsOneWidget);
      expect(find.text('Running Logbook'), findsNothing);
      Navigator.of(tester.element(find.text('Saved Views'))).pop();
      await tester.pumpAndSettle();

      // Plan tab empty state restored (still on Tasks).
      expect(find.text('Anytime (0)'), findsOneWidget);
      expect(find.text('Maintenance (0)'), findsOneWidget);
      expect(
        find.text('Send transit signage revision invoice'),
        findsNothing,
      );

      // Atlas Chapters & Goals empty states restored.
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      expect(find.text('No life chapters yet'), findsOneWidget);
      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(find.text('Shape your Atlas'), findsOneWidget);

      // Today identity line and premade logs/echoes cleared.
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Owen Mercer'), findsNothing);
      expect(find.text('On This Day'), findsNothing);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Refresh Premade Profile after clock advance stays strictly at 5 regions and 8 active goals', (
    tester,
  ) async {
    var currentNow = DateTime.utc(2026, 12, 24, 12);
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            atlasClockProvider.overrideWithValue(() => currentNow),
          ],
          child: const LifeOsApp(),
        ),
      );
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final fillButton = find.text('Fill Basic Profile');
      await tester.scrollUntilVisible(
        fillButton,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(fillButton);
      await tester.pumpAndSettle();
      await tester.tap(fillButton);
      await tester.pumpAndSettle();

      // Advance clock by 5 minutes and tap Refresh Premade Profile.
      currentNow = currentNow.add(const Duration(minutes: 5));
      final refreshButton = find.text('Refresh Premade Profile');
      await tester.ensureVisible(refreshButton);
      await tester.pumpAndSettle();
      await tester.tap(refreshButton);
      await tester.pumpAndSettle();

      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();

      final allRegions = await db.atlasDao.getRegions();
      var activeGoalCount = 0;
      for (final region in allRegions) {
        final regionGoals = await db.atlasDao.getGoalsByRegion(region.id);
        activeGoalCount +=
            regionGoals.where((g) => g.status == 'active').length;
      }
      expect(allRegions.length, 5);
      expect(activeGoalCount, 8);
      await tester.scrollUntilVisible(
        find.text('142.5 / 500 km'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('142.5 / 500 km'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final clearButton = find.text('Clear Premade Profile');
      await tester.scrollUntilVisible(
        clearButton,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(clearButton);
      await tester.pumpAndSettle();
      await tester.tap(clearButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Shape your Atlas'), findsOneWidget);
      await tester.tap(find.text('Chapters'));
      await tester.pumpAndSettle();
      expect(find.text('No life chapters yet'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });
}
