import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../../../app/providers.dart';
import '../../../core/updates/app_version.dart';
import '../../../core/updates/github_release_updater.dart';
import '../../../core/updates/release_info.dart';

enum AppUpdateStatus {
  idle,
  checking,
  upToDate,
  updateAvailable,
  downloading,
  permissionNeeded,
  readyToInstall,
  error,
}

@immutable
class AppUpdateState {
  const AppUpdateState({
    this.status = AppUpdateStatus.idle,
    this.installedVersion,
    this.latestRelease,
    this.downloadProgress,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.downloadedFilePath,
    this.errorMessage,
  });

  final AppUpdateStatus status;
  final AppVersion? installedVersion;
  final GitHubReleaseInfo? latestRelease;
  final double? downloadProgress;
  final int downloadedBytes;
  final int totalBytes;
  final String? downloadedFilePath;
  final String? errorMessage;

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    AppVersion? installedVersion,
    GitHubReleaseInfo? latestRelease,
    double? downloadProgress,
    bool clearDownloadProgress = false,
    int? downloadedBytes,
    int? totalBytes,
    String? downloadedFilePath,
    bool clearDownloadedFile = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      installedVersion: installedVersion ?? this.installedVersion,
      latestRelease: latestRelease ?? this.latestRelease,
      downloadProgress: clearDownloadProgress
          ? null
          : (downloadProgress ?? this.downloadProgress),
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedFilePath: clearDownloadedFile
          ? null
          : (downloadedFilePath ?? this.downloadedFilePath),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages checking, downloading, verifying, and installing LifeOS Android
/// updates from public GitHub Releases.
class AppUpdateController extends Notifier<AppUpdateState> {
  @override
  AppUpdateState build() {
    unawaited(_loadInstalledVersion());
    return const AppUpdateState();
  }

  Future<void> _loadInstalledVersion() async {
    final updater = ref.read(githubReleaseUpdaterProvider);
    if (!updater.isSupported) {
      return;
    }
    try {
      final installed = await updater.getInstalledVersion();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(installedVersion: installed);
    } on Exception {
      // Non-fatal on startup; explicit checks report actionable errors.
    }
  }

  Future<void> checkForUpdates() async {
    final updater = ref.read(githubReleaseUpdaterProvider);
    if (!updater.isSupported) {
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorMessage: 'In-app APK updates are only available on Android.',
      );
      return;
    }

    state = state.copyWith(
      status: AppUpdateStatus.checking,
      clearError: true,
      clearDownloadProgress: true,
    );

    try {
      final result = await updater.checkForUpdate();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: result.hasUpdate
            ? AppUpdateStatus.updateAvailable
            : AppUpdateStatus.upToDate,
        installedVersion: result.installedVersion,
        latestRelease: result.latestRelease,
        clearDownloadedFile: !result.hasUpdate,
        clearError: true,
      );
    } on AppUpdateException catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorMessage: error.message,
      );
    } on Exception catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorMessage: 'Could not check for updates: $error',
      );
    }
  }

  Future<void> downloadAndInstall() async {
    final release = state.latestRelease;
    if (release == null) {
      await checkForUpdates();
      return;
    }

    final updater = ref.read(githubReleaseUpdaterProvider);
    if (!updater.isSupported) {
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorMessage: 'In-app APK updates are only available on Android.',
      );
      return;
    }

    try {
      File apkFile;
      final existingPath = state.downloadedFilePath;
      if (existingPath != null && File(existingPath).existsSync()) {
        apkFile = File(existingPath);
      } else {
        state = state.copyWith(
          status: AppUpdateStatus.downloading,
          downloadProgress: 0,
          downloadedBytes: 0,
          totalBytes: release.assetSizeBytes,
          clearError: true,
        );

        apkFile = await updater.downloadAndVerifyApk(
          release,
          onProgress: (progress, received, total) {
            if (!ref.mounted) {
              return;
            }
            state = state.copyWith(
              status: AppUpdateStatus.downloading,
              downloadProgress: progress,
              downloadedBytes: received,
              totalBytes: total,
            );
          },
        );
        if (!ref.mounted) {
          return;
        }
        state = state.copyWith(downloadedFilePath: apkFile.path);
      }

      final triggerResult = await updater.installDownloadedApk(apkFile);
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: triggerResult == InstallTriggerResult.permissionRequired
            ? AppUpdateStatus.permissionNeeded
            : AppUpdateStatus.readyToInstall,
        clearDownloadProgress: true,
        clearError: true,
      );
    } on AppUpdateException catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: AppUpdateStatus.error,
        clearDownloadProgress: true,
        errorMessage: error.message,
      );
    } on Exception catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: AppUpdateStatus.error,
        clearDownloadProgress: true,
        errorMessage: 'Update failed: $error',
      );
    }
  }
}
