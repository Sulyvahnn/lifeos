import 'package:meta/meta.dart';

import 'app_version.dart';
import 'release_info.dart';

/// User-facing error emitted during update checks, downloads, or installation.
class AppUpdateException implements Exception {
  const AppUpdateException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Result of attempting to launch Android's package installer for a verified APK.
enum InstallTriggerResult {
  launched,
  permissionRequired,
}

/// Comparison between the currently installed build and the latest release.
@immutable
class UpdateCheckResult {
  const UpdateCheckResult({
    required this.installedVersion,
    required this.latestRelease,
  });

  final AppVersion installedVersion;
  final GitHubReleaseInfo latestRelease;

  bool get hasUpdate => latestRelease.version > installedVersion;
}

/// Pure-Dart app updater interface so web builds never pull in `dart:io`.
abstract interface class AppUpdater {
  bool get isSupported;

  Future<AppVersion> getInstalledVersion();

  Future<UpdateCheckResult> checkForUpdate();

  Future<String> downloadAndVerifyApkPath(
    GitHubReleaseInfo release, {
    void Function(double? progress, int receivedBytes, int totalBytes)?
        onProgress,
  });

  Future<InstallTriggerResult> installDownloadedApkPath(String apkPath);

  bool hasCachedApk(String apkPath);
}
