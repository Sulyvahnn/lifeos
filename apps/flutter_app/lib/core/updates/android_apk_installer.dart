import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_version.dart';
import 'github_release_updater.dart';

/// Platform abstraction for reading the installed app version and triggering
/// Android's native APK installer via `FileProvider`.
abstract interface class PlatformApkInstaller {
  bool get isSupported;
  Future<AppVersion> getInstalledVersion();
  Future<bool> canInstallPackages();
  Future<void> openInstallPermissionSettings();
  Future<void> installApk(String filePath);
  Future<Directory> getUpdatesCacheDirectory();
}

/// Android implementation backed by `MainActivity`'s `MethodChannel`.
class AndroidApkInstaller implements PlatformApkInstaller {
  AndroidApkInstaller({
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'dev.lifeos.lifeos_app/app_updater';

  final MethodChannel _channel;

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<AppVersion> getInstalledVersion() async {
    if (!isSupported) {
      throw const AppUpdateException(
        'In-app APK updates are only available on Android.',
      );
    }
    final response =
        await _channel.invokeMapMethod<String, Object?>('getAppVersion');
    if (response == null) {
      throw const AppUpdateException('Could not read installed app version.');
    }
    final versionName = response['versionName'];
    final buildNumber = response['buildNumber'];
    if (versionName is! String || buildNumber is! int) {
      throw const AppUpdateException('Unexpected app version response.');
    }
    return AppVersion.fromInstalled(
      versionName: versionName,
      buildNumber: buildNumber,
    );
  }

  @override
  Future<bool> canInstallPackages() async {
    if (!isSupported) {
      return false;
    }
    final allowed = await _channel.invokeMethod<bool>('canInstallPackages');
    return allowed ?? false;
  }

  @override
  Future<void> openInstallPermissionSettings() async {
    if (!isSupported) {
      return;
    }
    await _channel.invokeMethod<bool>('openInstallPermissionSettings');
  }

  @override
  Future<void> installApk(String filePath) async {
    if (!isSupported) {
      throw const AppUpdateException(
        'In-app APK updates are only available on Android.',
      );
    }
    await _channel.invokeMethod<bool>(
      'installApk',
      <String, Object?>{'filePath': filePath},
    );
  }

  @override
  Future<Directory> getUpdatesCacheDirectory() async {
    final tempDir = await getTemporaryDirectory();
    final updatesDir = Directory(p.join(tempDir.path, 'updates'));
    if (!updatesDir.existsSync()) {
      await updatesDir.create(recursive: true);
    }
    return updatesDir;
  }
}
