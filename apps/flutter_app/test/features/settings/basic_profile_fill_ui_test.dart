import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
import 'package:lifeos_app/features/plan/application/plan_providers.dart';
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

  testWidgets('Settings Fill Basic Profile populates Today and Atlas, then Clear restores empty state', (
    tester,
  ) async {
    try {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Default Today header has no profile name yet.
      expect(find.textContaining('Owen Mercer'), findsNothing);

      // Open Settings and tap Fill Basic Profile.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      final fillButton = find.text('Fill Basic Profile');
      await tester.ensureVisible(fillButton);
      await tester.tap(fillButton);
      await tester.pumpAndSettle();

      expect(find.text('Clear Premade Profile'), findsOneWidget);
      expect(find.text('Refresh Premade Profile'), findsOneWidget);

      // Close Settings and check Today identity line + v2 Log Node sections.
      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();
      expect(find.textContaining('Owen Mercer · Age '), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Upcoming Appointments'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Upcoming Appointments'), findsOneWidget);
      expect(find.text('Metro Rail Board Review'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("Today's Logs"),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Morning Kettlebell Strength'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('On This Day'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('On This Day'), findsOneWidget);

      // Switch to Atlas and verify seeded regions, goals, metrics, and drift.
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

      // Switch to Life Chapters and verify ongoing chapter.
      await tester.tap(find.text('Life Chapters'));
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
      final tasksSegment = find.descendant(
        of: find.byType(SegmentedButton<PlanSubView>),
        matching: find.text('Tasks'),
      );
      await tester.ensureVisible(tasksSegment);
      await tester.tap(tasksSegment);
      await tester.pumpAndSettle();
      expect(find.text('Inbox (1)'), findsOneWidget);
      expect(
        find.text('Send transit signage revision invoice'),
        findsOneWidget,
      );
      expect(find.text('Hip & ankle mobility routine'), findsOneWidget);

      // Switch to Data tab and verify Owen Mercer v5 Saved Views populate.
      await tester.tap(find.text('Data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Views'));
      await tester.pumpAndSettle();
      expect(find.text('Running Logbook'), findsOneWidget);
      expect(find.text('Sleep Recovery Trend'), findsOneWidget);
      expect(find.text('Coffee vs Sleep Correlation'), findsOneWidget);
      expect(find.text('Birth-to-Future Life Arc'), findsOneWidget);

      // Open Settings and clear premade profile.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final clearButton = find.text('Clear Premade Profile');
      await tester.ensureVisible(clearButton);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
      await tester.pumpAndSettle();

      expect(find.text('Fill Basic Profile'), findsOneWidget);

      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      // Data Saved Views cleared.
      expect(find.text('No saved views yet'), findsOneWidget);
      expect(find.text('Running Logbook'), findsNothing);

      // Plan tab empty state restored.
      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      expect(find.text('Inbox (0)'), findsOneWidget);
      expect(
        find.text('Send transit signage revision invoice'),
        findsNothing,
      );

      // Life Chapters empty state & Regions empty state restored.
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      expect(find.text('No life chapters yet'), findsOneWidget);
      await tester.tap(find.text('Regions & Goals'));
      await tester.pumpAndSettle();
      expect(find.text('Shape your Atlas'), findsOneWidget);

      // Today identity line and premade appointments/logs/echoes cleared.
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Owen Mercer'), findsNothing);
      expect(find.text('Upcoming Appointments'), findsNothing);
      expect(find.text("Today's Logs"), findsNothing);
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

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final fillButton = find.text('Fill Basic Profile');
      await tester.ensureVisible(fillButton);
      await tester.tap(fillButton);
      await tester.pumpAndSettle();

      // Advance clock by 5 minutes and tap Refresh Premade Profile.
      currentNow = currentNow.add(const Duration(minutes: 5));
      final refreshButton = find.text('Refresh Premade Profile');
      await tester.ensureVisible(refreshButton);
      await tester.tap(refreshButton);
      await tester.pumpAndSettle();

      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();

      expect(find.text('5 regions · 8 active goals'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('142.5 / 500 km'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('142.5 / 500 km'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final clearButton = find.text('Clear Premade Profile');
      await tester.ensureVisible(clearButton);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('Shape your Atlas'), findsOneWidget);
      await tester.tap(find.text('Life Chapters'));
      await tester.pumpAndSettle();
      expect(find.text('No life chapters yet'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });
}
