import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/app.dart';
import 'package:lifeos_app/app/providers.dart';
import 'package:lifeos_app/core/db/app_database.dart';
import 'package:lifeos_app/core/theme/lifeos_tokens.dart';
import 'package:lifeos_app/core/updates/app_version.dart';
import 'package:lifeos_app/core/updates/github_release_updater.dart';
import 'package:lifeos_app/core/updates/release_info.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class _FakeGitHubReleaseUpdater extends GitHubReleaseUpdater {
  _FakeGitHubReleaseUpdater({required this.downloadedFile});

  final File downloadedFile;
  bool canInstall = false;
  int downloadCalls = 0;
  int permissionPromptCalls = 0;
  String? installedPath;

  @override
  bool get isSupported => true;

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
  Future<File> downloadAndVerifyApk(
    GitHubReleaseInfo release, {
    void Function(double? progress, int receivedBytes, int totalBytes)?
        onProgress,
  }) async {
    downloadCalls += 1;
    onProgress?.call(0.5, 512, 1024);
    onProgress?.call(1.0, 1024, 1024);
    return downloadedFile;
  }

  @override
  Future<InstallTriggerResult> installDownloadedApk(File apkFile) async {
    if (!canInstall) {
      permissionPromptCalls += 1;
      return InstallTriggerResult.permissionRequired;
    }
    installedPath = apkFile.path;
    return InstallTriggerResult.launched;
  }
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Widget buildTestApp({GitHubReleaseUpdater? updater}) {
    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (updater != null)
          githubReleaseUpdaterProvider.overrideWithValue(updater),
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

  testWidgets('Settings App Updates flow handles permission needed then install', (
    tester,
  ) async {
    final tempDir = Directory.systemTemp.createTempSync('lifeos_widget_upd_');
    final apkFile = File(p.join(tempDir.path, 'lifeos-android.apk'))
      ..writeAsBytesSync(const <int>[1, 2, 3]);
    addTearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    final updater = _FakeGitHubReleaseUpdater(downloadedFile: apkFile);

    await tester.pumpWidget(buildTestApp(updater: updater));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    final checkButton = find.text('Check for Updates');
    await tester.ensureVisible(checkButton);
    await tester.tap(checkButton);
    await tester.pumpAndSettle();

    expect(find.text('Update available: LifeOS v0.1.0-build.2'), findsOneWidget);

    final downloadButton = find.text('Download & Install');
    await tester.ensureVisible(downloadButton);
    await tester.tap(downloadButton);
    await tester.pumpAndSettle();

    expect(updater.downloadCalls, 1);
    expect(updater.permissionPromptCalls, 1);
    expect(find.text('Install Update'), findsOneWidget);

    updater.canInstall = true;
    final installButton = find.text('Install Update');
    await tester.ensureVisible(installButton);
    await tester.tap(installButton);
    await tester.pumpAndSettle();

    expect(updater.downloadCalls, 1);
    expect(updater.installedPath, apkFile.path);
    expect(find.text('Install Again'), findsOneWidget);
  });

  testWidgets('compact bottom bar centers standout Quick Add between Atlas and Plan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);

    final atlasCenter = tester.getCenter(find.text('Atlas'));
    final planCenter = tester.getCenter(find.text('Plan'));
    final quickAddFinder = find.byKey(const Key('quick_add_button'));
    final quickAddCenter = tester.getCenter(quickAddFinder);

    expect(quickAddCenter.dx, greaterThan(atlasCenter.dx));
    expect(quickAddCenter.dx, lessThan(planCenter.dx));

    final quickAddMaterial = tester.widget<Material>(quickAddFinder);
    expect(quickAddMaterial.color, LifeOsTokens.light.accent);
    expect(quickAddMaterial.color, isNot(equals(LifeOsTokens.light.surface)));

    await tester.tap(find.text('Atlas'));
    await tester.pumpAndSettle();
    expect(find.text('Phase 1.2 — Coming Next'), findsOneWidget);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Phase 1.5 — Scheduled'), findsOneWidget);

    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    expect(find.text('Phase 2 — Data Centre & Timeline'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Sparse Daily Journal'), findsOneWidget);

    await tester.tap(find.byTooltip('Quick Add'));
    await tester.pumpAndSettle();
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('Appointment'), findsOneWidget);
  });
}
