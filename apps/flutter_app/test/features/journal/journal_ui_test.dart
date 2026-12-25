import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/app/widgets/quick_add_sheet.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/features/atlas/application/atlas_providers.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  late DateTime fixedNow;

  setUp(() async {
    fixedNow = DateTime.utc(2026, 12, 24, 12);
    db = AppDatabase.forTesting(NativeDatabase.memory());

    const hlc = '2026-12-24T12:00:00.000Z-0000-test';
    await db.preferencesDao.setValue(kPrefProfileName, 'Owen Mercer');
    await db.preferencesDao.setValue(kPrefProfileBirthdate, '1991-06-14');
    await db.into(db.atlasRegions).insert(
          AtlasRegionsCompanion.insert(
            id: 'reg-fit',
            name: 'Fitness',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasGoals).insert(
          AtlasGoalsCompanion.insert(
            id: 'goal-marathon',
            regionId: 'reg-fit',
            title: 'Run Marathon',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasMilestones).insert(
          AtlasMilestonesCompanion.insert(
            id: 'ms-10k',
            goalId: 'goal-marathon',
            title: 'First 10K',
            updatedHlc: hlc,
          ),
        );
    await db.into(db.atlasEras).insert(
          AtlasErasCompanion.insert(
            id: 'era-childhood',
            title: 'Childhood Maps',
            startDate: '1991-06-14',
            endDate: const Value('2009-08-31'),
            updatedHlc: hlc,
          ),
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
      ],
      child: const LifeOsApp(),
    );
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  testWidgets('navigates virtually to Birth Day and Life Chapter without creating empty rows', (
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

      await tester.tap(find.byKey(const Key('journal_date_navigator_button')));
      await tester.pumpAndSettle();
      expect(find.text('Jump to Date'), findsOneWidget);

      await tester.tap(find.text('Birth (1991-06-14)'));
      await tester.pumpAndSettle();

      expect(find.text('Birth Day'), findsOneWidget);
      expect(find.textContaining('Age 0y 0m 0d'), findsOneWidget);
      expect(find.textContaining('Childhood Maps'), findsOneWidget);
      expect(find.text('Virtual'), findsOneWidget);
      expect(find.text('Return to Today'), findsOneWidget);

      // No empty row created in SQLite.
      expect(
        await tester.runAsync(() => db.select(db.journalDays).get()),
        isEmpty,
      );

      await tester.tap(find.text('Return to Today'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Dec 24, 2026'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Today shows unified single-day activity only and swipes horizontally to step days', (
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
      await db.into(db.logSchemas).insert(
            LogSchemasCompanion.insert(
              id: 'schema-appt',
              slug: 'appointment',
              name: 'Appointment',
              nodeKind: const Value('appointment'),
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logSchemaVersions).insert(
            LogSchemaVersionsCompanion.insert(
              schemaId: 'schema-appt',
              version: 1,
              definitionJson: '{"fields":[]}',
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logNodes).insert(
            LogNodesCompanion.insert(
              id: 'appt-today',
              schemaId: 'schema-appt',
              schemaVersion: 1,
              nodeKind: const Value('appointment'),
              status: const Value('scheduled'),
              title: const Value('Dentist Checkup'),
              logicalDate: '2026-12-24',
              occurredAtUtc: fixedNow.millisecondsSinceEpoch,
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logNodes).insert(
            LogNodesCompanion.insert(
              id: 'appt-future',
              schemaId: 'schema-appt',
              schemaVersion: 1,
              nodeKind: const Value('appointment'),
              status: const Value('scheduled'),
              title: const Value('Next Week Flight'),
              logicalDate: '2026-12-29',
              occurredAtUtc: fixedNow.add(const Duration(days: 5)).millisecondsSinceEpoch,
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.logNodes).insert(
            LogNodesCompanion.insert(
              id: 'log-yesterday',
              schemaId: 'schema-appt',
              schemaVersion: 1,
              nodeKind: const Value('log'),
              status: const Value('logged'),
              title: const Value('Yesterday Log'),
              logicalDate: '2026-12-23',
              occurredAtUtc: fixedNow.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'task-today',
              title: 'Draft quarterly note',
              scheduledDate: const Value('2026-12-24'),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: hlc,
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Only today's items appear in the calm unified list.
      expect(find.text('Dentist Checkup'), findsOneWidget);
      expect(find.text('Draft quarterly note'), findsOneWidget);
      expect(find.text('Next Week Flight'), findsNothing);
      expect(find.text('Yesterday Log'), findsNothing);
      expect(find.text('Upcoming Appointments'), findsNothing);
      expect(find.text('Recent Logs'), findsNothing);
      expect(find.text("Today's Logs"), findsNothing);
      expect(find.text('Tasks & Milestones on this day'), findsNothing);

      // Swipe right -> steps to previous day (Dec 23, 2026).
      final swipeArea = find.byKey(const Key('today_swipe_area'));
      await tester.fling(swipeArea, const Offset(220, 0), 800);
      await tester.pumpAndSettle();
      expect(find.textContaining('Dec 23, 2026'), findsOneWidget);
      expect(find.text('Yesterday Log'), findsOneWidget);

      // Swipe left -> returns to Dec 24, 2026.
      await tester.fling(swipeArea, const Offset(-220, 0), 800);
      await tester.pumpAndSettle();
      expect(find.textContaining('Dec 24, 2026'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('inline @goal and #milestone autocomplete saves, renders chips, and round-trips via GoalDetailPage', (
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

      await tester.tap(find.text('Write'));
      await tester.pumpAndSettle();

      final field = find.byKey(const Key('journal_editor_textfield'));
      await tester.enterText(field, 'Training for @mar');
      await tester.pumpAndSettle();

      expect(find.text('Link Goal (@)'), findsOneWidget);
      await tester.tap(find.text('Run Marathon'));
      await tester.pumpAndSettle();

      // Add a milestone trigger via toolbar button.
      await tester.tap(find.text('# Milestone'));
      await tester.pumpAndSettle();
      expect(find.text('Link Milestone (#)'), findsOneWidget);
      await tester.tap(find.text('First 10K'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Done'));
      await tester.pumpAndSettle();

      // Saved row contains canonical tokens and links both goal & milestone.
      final savedDay = (await tester.runAsync(
        () => db.journalDao.getJournalDay('2026-12-24'),
      ))!;
      expect(savedDay.bodyMd, contains('@[Run Marathon](goal:goal-marathon)'));
      expect(savedDay.bodyMd, contains('#[First 10K](milestone:ms-10k)'));
      final links = (await tester.runAsync(
        () => db.journalDao.getInlineMentionLinksForDay('2026-12-24'),
      ))!;
      expect(links.length, 2);

      // Tap Linked goal chip -> opens GoalDetailPage with readable preview (no raw UUID).
      await tester.tap(find.widgetWithText(ActionChip, '@Run Marathon'));
      await tester.pumpAndSettle();
      expect(find.text('Activity Timeline'), findsOneWidget);
      expect(find.text('Journal Entry'), findsOneWidget);
      expect(find.textContaining('goal-marathon'), findsNothing);
      expect(find.textContaining('@Run Marathon'), findsWidgets);

      // Tapping journal timeline item jumps back to Today on that date.
      await tester.scrollUntilVisible(
        find.text('Journal Entry'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Journal Entry'));
      await tester.pumpAndSettle();
      expect(find.text('Journal'), findsOneWidget);
      expect(find.textContaining('Dec 24, 2026'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Quick-Add Journal Snippet appends with @goal mention and Search jumps to journal date', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await db.into(db.journalDays).insert(
            JournalDaysCompanion.insert(
              logicalDate: '2025-11-10',
              bodyMd: const Value('Memorable foggy lantern hike.'),
              wordCount: const Value(4),
              createdAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedAtUtc: fixedNow.millisecondsSinceEpoch,
              updatedHlc: '2025-11-10T12:00:00.000Z-0000-test',
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Quick-Add -> Journal Snippet (promoted at top on Today).
      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Journal Snippet'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('journal_snippet_textfield')),
        'Evening thought about @run',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Run Marathon'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Append Snippet'));
      await tester.pumpAndSettle();

      final savedToday = (await tester.runAsync(
        () => db.journalDao.getJournalDay('2026-12-24'),
      ))!;
      expect(savedToday.bodyMd, contains('@[Run Marathon](goal:goal-marathon)'));

      // Search finds 2025-11-10 journal and jumps straight to that date.
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'lantern');
      await tester.pumpAndSettle();
      expect(find.text('2025-11-10'), findsWidgets);
      await tester.tap(find.text('2025-11-10').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('Nov 10, 2025'), findsOneWidget);
      expect(find.textContaining('foggy lantern hike'), findsOneWidget);
      expect(find.text('Return to Today'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('On This Day echoes collapse, jump to historical date, and hide via Settings toggle', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await db.into(db.journalDays).insert(
            JournalDaysCompanion.insert(
              logicalDate: '2024-12-24',
              bodyMd: const Value('Two years ago winter walk.'),
              wordCount: const Value(5),
              createdAtUtc: DateTime.utc(2024, 12, 24, 12).millisecondsSinceEpoch,
              updatedAtUtc: DateTime.utc(2024, 12, 24, 12).millisecondsSinceEpoch,
              updatedHlc: '2024-12-24T12:00:00.000Z-0000-test',
            ),
          );

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('On This Day'), findsOneWidget);
      expect(find.text('2024-12-24'), findsOneWidget);

      // Collapse & expand.
      await tester.tap(find.text('On This Day'));
      await tester.pumpAndSettle();
      expect(find.text('2024-12-24'), findsNothing);

      await tester.tap(find.text('On This Day'));
      await tester.pumpAndSettle();
      expect(find.text('2024-12-24'), findsOneWidget);

      // Tap memory echo -> jumps to 2024-12-24.
      await tester.tap(find.text('2024-12-24'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Two years ago winter walk.'), findsOneWidget);

      // Return to Today and disable On This Day Echoes in Settings.
      await tester.tap(find.text('Return to Today'));
      await tester.pumpAndSettle();
      expect(find.text('On This Day'), findsOneWidget);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final toggle = find.text('On This Day Echoes');
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();

      expect(find.text('On This Day'), findsNothing);
    } finally {
      await disposeApp(tester);
    }
  });
}
