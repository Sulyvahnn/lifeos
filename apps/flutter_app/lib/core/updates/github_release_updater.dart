import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

import 'android_apk_installer.dart';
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

/// Checks public GitHub Releases anonymously, streams and SHA-256 verifies
/// `lifeos-android.apk`, and hands installation off to Android.
class GitHubReleaseUpdater {
  GitHubReleaseUpdater({
    http.Client? httpClient,
    PlatformApkInstaller? installer,
    this.repository = 'Sulyvahnn/lifeos',
  }) : _httpClient = httpClient ?? http.Client(),
       _installer = installer ?? AndroidApkInstaller();

  static const String apkFileName = 'lifeos-android.apk';

  final http.Client _httpClient;
  final PlatformApkInstaller _installer;
  final String repository;

  bool get isSupported => _installer.isSupported;

  Future<AppVersion> getInstalledVersion() => _installer.getInstalledVersion();

  Future<UpdateCheckResult> checkForUpdate() async {
    final installed = await _installer.getInstalledVersion();
    final uri = Uri.https('api.github.com', '/repos/$repository/releases/latest');

    final http.Response response;
    try {
      response = await _httpClient.get(
        uri,
        headers: const <String, String>{
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'LifeOS-Android',
        },
      );
    } on Exception catch (error) {
      throw AppUpdateException('Network error while checking for updates: $error');
    }

    if (response.statusCode == 404) {
      throw const AppUpdateException('No published GitHub release was found.');
    }
    if (response.statusCode == 403) {
      throw const AppUpdateException(
        'GitHub API rate limit reached. Please try again shortly.',
      );
    }
    if (response.statusCode != 200) {
      throw AppUpdateException(
        'GitHub returned HTTP ${response.statusCode} while checking updates.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const AppUpdateException('Received invalid JSON from GitHub Releases.');
    }

    if (decoded is! Map<Object?, Object?>) {
      throw const AppUpdateException('Unexpected response payload from GitHub.');
    }

    final release = GitHubReleaseInfo.fromGitHubJson(
      decoded.cast<String, Object?>(),
    );
    final result = UpdateCheckResult(
      installedVersion: installed,
      latestRelease: release,
    );

    if (!result.hasUpdate) {
      await _cleanupStaleFiles();
    }

    return result;
  }

  /// Streams [release.downloadUrl] into the updates cache directory, validates
  /// the SHA-256 digest when provided by GitHub, and atomically moves it into
  /// place as `lifeos-android.apk`.
  Future<File> downloadAndVerifyApk(
    GitHubReleaseInfo release, {
    void Function(double? progress, int receivedBytes, int totalBytes)?
        onProgress,
  }) async {
    final updatesDir = await _installer.getUpdatesCacheDirectory();
    await _cleanupStaleFiles(directory: updatesDir);

    final partFile = File(p.join(updatesDir.path, '$apkFileName.part'));
    final finalFile = File(p.join(updatesDir.path, apkFileName));

    final request = http.Request('GET', Uri.parse(release.downloadUrl))
      ..headers['User-Agent'] = 'LifeOS-Android';

    final http.StreamedResponse streamed;
    try {
      streamed = await _httpClient.send(request);
    } on Exception catch (error) {
      throw AppUpdateException('Download failed: $error');
    }

    if (streamed.statusCode != 200) {
      throw AppUpdateException(
        'Download failed with HTTP ${streamed.statusCode}.',
      );
    }

    final totalBytes = streamed.contentLength ?? release.assetSizeBytes;
    var receivedBytes = 0;

    final sink = partFile.openWrite();
    final digestSink = _DigestSink();
    final hashInput = sha256.startChunkedConversion(digestSink);

    try {
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        hashInput.add(chunk);
        receivedBytes += chunk.length;
        final progress =
            totalBytes > 0 ? (receivedBytes / totalBytes).clamp(0.0, 1.0) : null;
        onProgress?.call(progress, receivedBytes, totalBytes);
      }
      hashInput.close();
      await sink.flush();
      await sink.close();
    } catch (error) {
      await sink.close();
      if (partFile.existsSync()) {
        await partFile.delete();
      }
      if (error is AppUpdateException) {
        rethrow;
      }
      throw AppUpdateException('Download interrupted: $error');
    }

    final actualDigest = digestSink.digest.toString().toLowerCase();
    final expectedDigest = release.sha256Digest?.toLowerCase();
    if (expectedDigest != null && actualDigest != expectedDigest) {
      if (partFile.existsSync()) {
        await partFile.delete();
      }
      throw const AppUpdateException(
        'Downloaded APK failed SHA-256 verification and was discarded.',
      );
    }

    if (finalFile.existsSync()) {
      await finalFile.delete();
    }
    return partFile.rename(finalFile.path);
  }

  /// Launches Android's installer if allowed, otherwise opens the per-app
  /// "Install unknown apps" settings page and returns
  /// [InstallTriggerResult.permissionRequired].
  Future<InstallTriggerResult> installDownloadedApk(File apkFile) async {
    if (!apkFile.existsSync()) {
      throw const AppUpdateException('Downloaded APK file is no longer available.');
    }
    final allowed = await _installer.canInstallPackages();
    if (!allowed) {
      await _installer.openInstallPermissionSettings();
      return InstallTriggerResult.permissionRequired;
    }
    await _installer.installApk(apkFile.path);
    return InstallTriggerResult.launched;
  }

  Future<void> _cleanupStaleFiles({Directory? directory}) async {
    try {
      final dir = directory ?? await _installer.getUpdatesCacheDirectory();
      if (!dir.existsSync()) {
        return;
      }
      await for (final entity in dir.list()) {
        if (entity is File) {
          final lower = entity.path.toLowerCase();
          if (lower.endsWith('.apk') || lower.endsWith('.part')) {
            await entity.delete();
          }
        }
      }
    } on FileSystemException {
      // Cache cleanup is best-effort and must not block update checks.
    }
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? _digest;

  Digest get digest => _digest!;

  @override
  void add(Digest data) {
    _digest = data;
  }

  @override
  void close() {}
}
