import 'package:meta/meta.dart';

import 'app_version.dart';
import 'github_release_updater.dart';

/// Parsed metadata for the latest GitHub Release APK asset.
@immutable
class GitHubReleaseInfo {
  const GitHubReleaseInfo({
    required this.tagName,
    required this.title,
    required this.notes,
    required this.htmlUrl,
    required this.assetName,
    required this.downloadUrl,
    required this.assetSizeBytes,
    required this.version,
    this.sha256Digest,
    this.publishedAt,
  });

  factory GitHubReleaseInfo.fromGitHubJson(Map<String, Object?> json) {
    final tagName = json['tag_name'];
    if (tagName is! String || tagName.trim().isEmpty) {
      throw const AppUpdateException('Release metadata is missing tag_name.');
    }

    final version = AppVersion.tryParseReleaseTag(tagName);
    if (version == null) {
      throw AppUpdateException('Unrecognized release version tag "$tagName".');
    }

    final assetsRaw = json['assets'];
    if (assetsRaw is! List<Object?> || assetsRaw.isEmpty) {
      throw const AppUpdateException('Latest release does not contain an APK asset.');
    }

    Map<String, Object?>? selectedAsset;
    for (final item in assetsRaw) {
      if (item is! Map<Object?, Object?>) {
        continue;
      }
      final map = item.cast<String, Object?>();
      final name = map['name'];
      if (name is! String) {
        continue;
      }
      if (name == 'lifeos-android.apk') {
        selectedAsset = map;
        break;
      }
      if (selectedAsset == null && name.toLowerCase().endsWith('.apk')) {
        selectedAsset = map;
      }
    }

    if (selectedAsset == null) {
      throw const AppUpdateException('Latest release does not contain an APK asset.');
    }

    final assetName = selectedAsset['name'] as String;
    final downloadUrl = selectedAsset['browser_download_url'];
    if (downloadUrl is! String || downloadUrl.isEmpty) {
      throw const AppUpdateException('Release APK asset is missing a download URL.');
    }

    final sizeRaw = selectedAsset['size'];
    final assetSizeBytes = sizeRaw is int ? sizeRaw : 0;

    final sha256Digest = _extractSha256(selectedAsset['digest']);
    final titleRaw = json['name'];
    final notesRaw = json['body'];
    final htmlUrlRaw = json['html_url'];
    final publishedRaw = json['published_at'];

    return GitHubReleaseInfo(
      tagName: tagName,
      title: titleRaw is String && titleRaw.trim().isNotEmpty
          ? titleRaw.trim()
          : tagName,
      notes: notesRaw is String ? notesRaw.trim() : '',
      htmlUrl: htmlUrlRaw is String ? htmlUrlRaw : '',
      assetName: assetName,
      downloadUrl: downloadUrl,
      assetSizeBytes: assetSizeBytes,
      sha256Digest: sha256Digest,
      version: version,
      publishedAt: publishedRaw is String ? DateTime.tryParse(publishedRaw) : null,
    );
  }

  static final RegExp _sha256Pattern = RegExp(r'^sha256:([0-9a-fA-F]{64})$');

  static String? _extractSha256(Object? rawDigest) {
    if (rawDigest is! String) {
      return null;
    }
    final match = _sha256Pattern.firstMatch(rawDigest.trim());
    return match?.group(1)?.toLowerCase();
  }

  final String tagName;
  final String title;
  final String notes;
  final String htmlUrl;
  final String assetName;
  final String downloadUrl;
  final int assetSizeBytes;
  final String? sha256Digest;
  final AppVersion version;
  final DateTime? publishedAt;
}
