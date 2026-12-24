import 'app_updater.dart';
import 'app_version.dart';
import 'release_info.dart';

class _WebUnsupportedAppUpdater implements AppUpdater {
  const _WebUnsupportedAppUpdater();

  @override
  bool get isSupported => false;

  @override
  Future<AppVersion> getInstalledVersion() {
    throw const AppUpdateException(
      'In-app APK updates are not used in the Web staging preview.',
    );
  }

  @override
  Future<UpdateCheckResult> checkForUpdate() {
    throw const AppUpdateException(
      'In-app APK updates are not used in the Web staging preview.',
    );
  }

  @override
  Future<String> downloadAndVerifyApkPath(
    GitHubReleaseInfo release, {
    void Function(double? progress, int receivedBytes, int totalBytes)?
        onProgress,
  }) {
    throw const AppUpdateException(
      'In-app APK updates are not used in the Web staging preview.',
    );
  }

  @override
  Future<InstallTriggerResult> installDownloadedApkPath(String apkPath) {
    throw const AppUpdateException(
      'In-app APK updates are not used in the Web staging preview.',
    );
  }

  @override
  bool hasCachedApk(String apkPath) => false;
}

AppUpdater createPlatformAppUpdater() => const _WebUnsupportedAppUpdater();
