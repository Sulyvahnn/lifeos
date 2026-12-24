import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/theme/lifeos_tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp() {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: const LifeOsApp(),
    );
  }

  testWidgets('switches cleanly across all 4 tabs and opens Quick Add sheet', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Sparse Daily Journal'), findsOneWidget);

    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
    expect(find.text('Phase 1.2 — Coming Next'), findsOneWidget);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Phase 1.5 — Scheduled'), findsOneWidget);

    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    expect(find.text('Phase 2 — Data Centre & Timeline'), findsOneWidget);

    await tester.tap(find.byTooltip('Quick Add'));
    await tester.pumpAndSettle();
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('Appointment'), findsOneWidget);
    expect(find.text('Life Event'), findsOneWidget);
    expect(find.text('Task'), findsOneWidget);
    expect(find.text('Journal Snippet'), findsOneWidget);
  });

  testWidgets('Settings sheet persists ThemeMode and day rollover hour', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    final initialScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(initialScaffold.backgroundColor, isNull);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(await db.preferencesDao.getValue(kPrefThemeMode), 'dark');
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);

    final ctx = tester.element(find.byType(Scaffold).first);
    expect(ctx.tokens.canvas, LifeOsTokens.dark.canvas);

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3:00 AM').last);
    await tester.pumpAndSettle();

    expect(await db.preferencesDao.getValue(kPrefDayRolloverHour), '3');

    // Close settings and verify rollover indicator appears on Today tab.
    Navigator.of(tester.element(find.text('Settings'))).pop();
    await tester.pumpAndSettle();
    expect(
      find.text('Logical day rolls over at 3:00 AM'),
      findsOneWidget,
    );
  });

  testWidgets('Search sheet queries live FTS5 index', (tester) async {
    await db.into(db.tasks).insert(
          TasksCompanion.insert(
            id: 'search-task-1',
            title: 'Pack trail lantern',
            notesMd: const Value('Camping weekend checklist'),
            createdAtUtc: 1766581200000,
            updatedHlc: '2026-12-24T12:00:00.000Z-0000-test',
          ),
        );

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'lantern');
    await tester.pumpAndSettle();

    expect(find.text('Pack trail lantern'), findsOneWidget);
    expect(find.text('Task'), findsOneWidget);
  });
}
