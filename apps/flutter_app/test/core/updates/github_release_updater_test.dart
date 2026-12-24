import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos_app/core/updates/android_apk_installer.dart';
import 'package:lifeos_app/core/updates/app_version.dart';
import 'package:lifeos_app/core/updates/github_release_updater.dart';
import 'package:lifeos_app/core/updates/release_info.dart';
import 'package:path/path.dart' as p;

class _FakeApkInstaller implements PlatformApkInstaller {
  _FakeApkInstaller({
    required this.installedVersion,
    required this.cacheDir,
    this.canInstall = true,
  });

  final AppVersion installedVersion;
  final Directory cacheDir;
  bool canInstall;
  int openPermissionCalls = 0;
  String? installedApkPath;

  @override
  bool get isSupported => true;

  @override
  Future<AppVersion> getInstalledVersion() async => installedVersion;

  @override
  Future<bool> canInstallPackages() async => canInstall;

  @override
  Future<void> openInstallPermissionSettings() async {
    openPermissionCalls += 1;
  }

  @override
  Future<void> installApk(String filePath) async {
    installedApkPath = filePath;
  }

  @override
  Future<Directory> getUpdatesCacheDirectory() async {
    if (!cacheDir.existsSync()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }
}

Map<String, Object?> _releaseJson({
  required String tag,
  required int size,
  String? digest,
  String name = 'LifeOS Release',
}) {
  return <String, Object?>{
    'tag_name': tag,
    'name': name,
    'body': 'Release notes for $tag',
    'html_url': 'https://github.com/Sulyvahnn/lifeos/releases/tag/$tag',
    'published_at': '2026-12-24T15:00:00Z',
    'assets': [
      <String, Object?>{
        'name': 'lifeos-android.apk',
        'browser_download_url':
            'https://github.com/Sulyvahnn/lifeos/releases/download/$tag/lifeos-android.apk',
        'size': size,
        'digest': ?digest,
      },
    ],
  };
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_updater_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('detects up-to-date release and cleans stale cached APKs', () async {
    final stale = File(p.join(tempDir.path, 'old.apk'));
    await stale.writeAsString('stale');

    final installer = _FakeApkInstaller(
      installedVersion: const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 2),
      cacheDir: tempDir,
    );
    final client = MockClient((request) async {
      expect(request.url.path, '/repos/Sulyvahnn/lifeos/releases/latest');
      expect(request.headers.containsKey('authorization'), isFalse);
      return http.Response(
        jsonEncode(_releaseJson(tag: 'v0.1.0-build.2', size: 12)),
        200,
      );
    });

    final updater = GitHubReleaseUpdater(httpClient: client, installer: installer);
    final result = await updater.checkForUpdate();

    expect(result.hasUpdate, isFalse);
    expect(stale.existsSync(), isFalse);
  });

  test('detects newer buildNumber and newer semver updates', () async {
    final installer = _FakeApkInstaller(
      installedVersion: const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
      cacheDir: tempDir,
    );

    final newerBuildClient = MockClient(
      (_) async => http.Response(
        jsonEncode(_releaseJson(tag: 'v0.1.0-build.2', size: 12)),
        200,
      ),
    );
    final newerBuild = await GitHubReleaseUpdater(
      httpClient: newerBuildClient,
      installer: installer,
    ).checkForUpdate();
    expect(newerBuild.hasUpdate, isTrue);

    final newerSemverClient = MockClient(
      (_) async => http.Response(
        jsonEncode(_releaseJson(tag: 'v0.2.0-build.1', size: 12)),
        200,
      ),
    );
    final newerSemver = await GitHubReleaseUpdater(
      httpClient: newerSemverClient,
      installer: installer,
    ).checkForUpdate();
    expect(newerSemver.hasUpdate, isTrue);
  });

  test('streams download, reports progress, verifies SHA-256, and renames atomically', () async {
    final payload = Uint8List.fromList(utf8.encode('fake-apk-binary-bytes-12345'));
    final digest = sha256.convert(payload).toString();
    final stale = File(p.join(tempDir.path, 'lifeos-android.apk.part'));
    await stale.writeAsString('partial');

    final installer = _FakeApkInstaller(
      installedVersion: const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
      cacheDir: tempDir,
    );
    final client = MockClient.streaming((request, bodyStream) async {
      return http.StreamedResponse(
        Stream<List<int>>.fromIterable([
          payload.sublist(0, 10),
          payload.sublist(10),
        ]),
        200,
        contentLength: payload.length,
      );
    });

    final release = GitHubReleaseInfo.fromGitHubJson(
      _releaseJson(
        tag: 'v0.1.0-build.2',
        size: payload.length,
        digest: 'sha256:$digest',
      ),
    );

    final progressValues = <double>[];
    final updater = GitHubReleaseUpdater(httpClient: client, installer: installer);
    final file = await updater.downloadAndVerifyApk(
      release,
      onProgress: (progress, _, _) {
        if (progress != null) {
          progressValues.add(progress);
        }
      },
    );

    expect(file.existsSync(), isTrue);
    expect(p.basename(file.path), 'lifeos-android.apk');
    expect(await file.readAsBytes(), payload);
    expect(stale.existsSync(), isFalse);
    expect(progressValues, isNotEmpty);
    expect(progressValues.last, closeTo(1.0, 0.001));
  });

  test('discards downloaded file and throws when SHA-256 verification fails', () async {
    final payload = utf8.encode('corrupted-bytes');
    final installer = _FakeApkInstaller(
      installedVersion: const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
      cacheDir: tempDir,
    );
    final client = MockClient.streaming(
      (_, _) async => http.StreamedResponse(
        Stream<List<int>>.value(payload),
        200,
        contentLength: payload.length,
      ),
    );

    final release = GitHubReleaseInfo.fromGitHubJson(
      _releaseJson(
        tag: 'v0.1.0-build.2',
        size: payload.length,
        digest: 'sha256:${'0' * 64}',
      ),
    );

    final updater = GitHubReleaseUpdater(httpClient: client, installer: installer);
    await expectLater(
      () => updater.downloadAndVerifyApk(release),
      throwsA(isA<AppUpdateException>()),
    );
    expect(tempDir.listSync(), isEmpty);
  });

  test('maps HTTP 404 and network errors to clear AppUpdateException', () async {
    final installer = _FakeApkInstaller(
      installedVersion: const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
      cacheDir: tempDir,
    );

    final notFoundClient = MockClient((_) async => http.Response('Not found', 404));
    await expectLater(
      () => GitHubReleaseUpdater(httpClient: notFoundClient, installer: installer)
          .checkForUpdate(),
      throwsA(
        isA<AppUpdateException>().having(
          (e) => e.message,
          'message',
          contains('No published GitHub release'),
        ),
      ),
    );

    final errorClient = MockClient((_) async => throw const SocketException('offline'));
    await expectLater(
      () => GitHubReleaseUpdater(httpClient: errorClient, installer: installer)
          .checkForUpdate(),
      throwsA(
        isA<AppUpdateException>().having(
          (e) => e.message,
          'message',
          contains('Network error'),
        ),
      ),
    );
  });

  test('installDownloadedApk handles permissionRequired and launched states', () async {
    final apkFile = File(p.join(tempDir.path, 'lifeos-android.apk'));
    await apkFile.writeAsString('apk');

    final installer = _FakeApkInstaller(
      installedVersion: const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
      cacheDir: tempDir,
      canInstall: false,
    );
    final updater = GitHubReleaseUpdater(installer: installer);

    final first = await updater.installDownloadedApk(apkFile);
    expect(first, InstallTriggerResult.permissionRequired);
    expect(installer.openPermissionCalls, 1);
    expect(installer.installedApkPath, isNull);

    installer.canInstall = true;
    final second = await updater.installDownloadedApk(apkFile);
    expect(second, InstallTriggerResult.launched);
    expect(installer.installedApkPath, apkFile.path);
  });
}
