import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/app/widgets/quick_add_sheet.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/theme/lifeos_tokens.dart';
import 'package:lifeos_app/core/updates/app_updater.dart';
import 'package:lifeos_app/core/updates/app_version.dart';
import 'package:lifeos_app/core/updates/release_info.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAppUpdater implements AppUpdater {
  _FakeAppUpdater({this.supported = true});

  final bool supported;
  bool canInstall = false;
  int downloadCalls = 0;
  int permissionPromptCalls = 0;
  String? installedPath;
  bool _cached = false;

  @override
  bool get isSupported => supported;

  @override
  Future<AppVersion> getInstalledVersion() async =>
      const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1);

  @override
  Future<UpdateCheckResult> checkForUpdate() async {
    return const UpdateCheckResult(
      installedVersion: AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
      latestRelease: GitHubReleaseInfo(
        tagName: 'v0.1.0-build.2',
        title: 'LifeOS v0.1.0-build.2',
        notes: 'Adds in-app updater',
        htmlUrl:
            'https://github.com/Sulyvahnn/lifeos/releases/tag/v0.1.0-build.2',
        assetName: 'lifeos-android.apk',
        downloadUrl:
            'https://github.com/Sulyvahnn/lifeos/releases/download/v0.1.0-build.2/lifeos-android.apk',
        assetSizeBytes: 1024 * 1024,
        version: AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 2),
      ),
    );
  }

  @override
  Future<String> downloadAndVerifyApkPath(
    GitHubReleaseInfo release, {
    void Function(double? progress, int receivedBytes, int totalBytes)?
        onProgress,
  }) async {
    downloadCalls += 1;
    onProgress?.call(0.5, 512, 1024);
    onProgress?.call(1.0, 1024, 1024);
    _cached = true;
    return '/tmp/fake-lifeos-android.apk';
  }

  @override
  Future<InstallTriggerResult> installDownloadedApkPath(String apkPath) async {
    if (!canInstall) {
      permissionPromptCalls += 1;
      return InstallTriggerResult.permissionRequired;
    }
    installedPath = apkPath;
    return InstallTriggerResult.launched;
  }

  @override
  bool hasCachedApk(String apkPath) =>
      _cached && apkPath == '/tmp/fake-lifeos-android.apk';
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp({AppUpdater? updater}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (updater != null) appUpdaterProvider.overrideWithValue(updater),
      ],
      child: const LifeOsApp(),
    );
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  }

  testWidgets('switches across Today, Plan, Atlas, Data with docked sub-tabs, hidden MCP stub, and global Saved Views', (
    tester,
  ) async {
    try {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('LifeOS'), findsNothing);
      expect(find.byTooltip('MCP Activity'), findsNothing);
      expect(find.byKey(const Key('saved_views_button')), findsOneWidget);
      expect(find.byKey(const Key('bottom_sub_tab_bar')), findsNothing);
      expect(find.text('Journal'), findsOneWidget);
      expect(find.byTooltip('Previous day'), findsOneWidget);

      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bottom_sub_tab_bar')), findsOneWidget);
      expect(find.byKey(const Key('saved_views_button')), findsOneWidget);
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);

      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bottom_sub_tab_bar')), findsOneWidget);
      expect(find.byKey(const Key('saved_views_button')), findsOneWidget);
      expect(find.text('Goals'), findsOneWidget);
      expect(find.text('Chapters'), findsOneWidget);
      expect(find.text('Timeline'), findsOneWidget);

      await tester.tap(find.text('Data'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bottom_sub_tab_bar')), findsOneWidget);
      expect(find.byKey(const Key('saved_views_button')), findsOneWidget);
      expect(find.text('Logs'), findsOneWidget);
      expect(find.text('Charts'), findsOneWidget);
      expect(find.text('Types'), findsOneWidget);

      await tester.tap(find.byTooltip('Quick Add'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('For Logs'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Log Sleep'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Workout'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Appointment'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Life Event'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Task'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Journal Snippet'),
        ),
        findsOneWidget,
      );
      expect(find.text('Schema Studio'), findsNothing);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('full-page Settings persists ThemeMode and day rollover hour without duplicate Schema Studio card', (
    tester,
  ) async {
    try {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('General'), findsOneWidget);
      expect(find.text('Schema Studio'), findsNothing);
      expect(find.text('Open Schema Studio'), findsNothing);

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

      final rhythmHeader = find.text('Daily Rhythm & Reminders');
      await tester.scrollUntilVisible(
        rhythmHeader,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(rhythmHeader, findsOneWidget);

      // Re-open Settings and confirm persisted rollover hour and absence of noisy caption on Today.
      Navigator.of(tester.element(find.text('Settings'))).pop();
      await tester.pumpAndSettle();
      expect(
        find.text('Logical day rolls over at 3:00 AM'),
        findsNothing,
      );

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final dropdown = tester.widget<DropdownButtonFormField<int>>(
        find.byType(DropdownButtonFormField<int>),
      );
      expect(dropdown.initialValue, 3);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Search sheet queries live FTS5 index', (tester) async {
    try {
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
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Settings App Updates flow handles permission needed then install', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final updater = _FakeAppUpdater();

      await tester.pumpWidget(buildTestApp(updater: updater));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      final checkButton = find.text('Check for Updates');
      await tester.scrollUntilVisible(
        checkButton,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(checkButton);
      await tester.pumpAndSettle();
      await tester.tap(checkButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Update available: LifeOS v0.1.0-build.2'),
        findsOneWidget,
      );

      final downloadButton = find.text('Download & Install');
      await tester.ensureVisible(downloadButton);
      await tester.pumpAndSettle();
      await tester.tap(downloadButton);
      await tester.pumpAndSettle();

      expect(updater.downloadCalls, 1);
      expect(updater.permissionPromptCalls, 1);
      expect(find.text('Install Update'), findsOneWidget);

      updater.canInstall = true;
      final installButton = find.text('Install Update');
      await tester.ensureVisible(installButton);
      await tester.pumpAndSettle();
      await tester.tap(installButton);
      await tester.pumpAndSettle();

      expect(updater.downloadCalls, 1);
      expect(updater.installedPath, '/tmp/fake-lifeos-android.apk');
      expect(find.text('Install Again'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('Settings shows Web Staging Preview note when updater is unsupported', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final updater = _FakeAppUpdater(supported: false);
      bool? capturedForceReload;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appUpdaterProvider.overrideWithValue(updater),
            webStagingReloaderProvider.overrideWithValue(
              ({bool forceReload = false}) async {
                capturedForceReload = forceReload;
                return true;
              },
            ),
          ],
          child: const LifeOsApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      final webTitle = find.text('Web Staging Preview');
      await tester.scrollUntilVisible(
        webTitle,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(webTitle, findsOneWidget);
      expect(find.text('Check for Updates'), findsNothing);

      final reloadButton = find.text('Reload Latest Build');
      await tester.ensureVisible(reloadButton);
      await tester.pumpAndSettle();
      expect(reloadButton, findsOneWidget);
      await tester.tap(reloadButton);
      await tester.pumpAndSettle();

      expect(capturedForceReload, isTrue);
    } finally {
      await disposeApp(tester);
    }
  });

  testWidgets('compact bottom dock orders Today · Plan · Atlas · Data · [+] and supports horizontal swipe', (
    tester,
  ) async {
    try {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);

      final todayX = tester.getCenter(find.text('Today').last).dx;
      final planX = tester.getCenter(find.text('Plan')).dx;
      final atlasX = tester.getCenter(find.text('Atlas')).dx;
      final dataX = tester.getCenter(find.text('Data')).dx;
      final quickAddFinder = find.byKey(const Key('quick_add_button'));
      final quickAddX = tester.getCenter(quickAddFinder).dx;

      expect(todayX, lessThan(planX));
      expect(planX, lessThan(atlasX));
      expect(atlasX, lessThan(dataX));
      expect(dataX, lessThan(quickAddX));

      final quickAddMaterial = tester.widget<Material>(quickAddFinder);
      expect(quickAddMaterial.color, LifeOsTokens.light.accent);
      expect(quickAddMaterial.color, isNot(equals(LifeOsTokens.light.surface)));

      // Swipe left on bottom dock: Today -> Plan (Calendar) -> Plan (Tasks) -> Atlas (Goals).
      final dock = find.byKey(const Key('bottom_nav_dock'));
      await tester.fling(dock, const Offset(-180, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);

      await tester.fling(dock, const Offset(-180, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Today (0)'), findsOneWidget);

      await tester.fling(dock, const Offset(-180, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Shape your Atlas'), findsOneWidget);

      // Swipe right back to Plan (Tasks).
      await tester.fling(dock, const Offset(180, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Today (0)'), findsOneWidget);
    } finally {
      await disposeApp(tester);
    }
  });
}
