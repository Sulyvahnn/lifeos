import 'dart:typed_data';

import 'package:meta/meta.dart';

import '../time/logical_date.dart';
import 'photo_platform.dart';

const String kPrefPhotoProvider = 'photo_link_provider';
const String kPrefGooglePhotosDateTemplate = 'google_photos_date_template';
const String kDefaultGooglePhotosDateTemplate = 'YYYY-MM-DD';

const List<String> kGooglePhotosDateTemplates = <String>[
  'YYYY-MM-DD',
  'MMMM D, YYYY',
  'MMM D, YYYY',
  'YYYY/MM/DD',
];

enum PhotoProviderKind {
  googlePhotos('google_photos', 'Google Photos'),
  androidMediaStore('android_media_store', 'Device Gallery (Android)');

  const PhotoProviderKind(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static PhotoProviderKind fromDb(String? raw) {
    return switch (raw) {
      'android_media_store' => PhotoProviderKind.androidMediaStore,
      _ => PhotoProviderKind.googlePhotos,
    };
  }
}

const List<String> _monthsFull = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _monthsShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Formats [date] using a configurable Google Photos search query template.
String formatGooglePhotosDate(LogicalDate date, String template) {
  final yyyy = date.year.toString().padLeft(4, '0');
  final mm = date.month.toString().padLeft(2, '0');
  final dd = date.day.toString().padLeft(2, '0');
  final mmmm = _monthsFull[date.month - 1];
  final mmm = _monthsShort[date.month - 1];
  final d = date.day.toString();

  final effectiveTemplate = template.trim().isEmpty
      ? kDefaultGooglePhotosDateTemplate
      : template.trim();

  return effectiveTemplate
      .replaceAll('YYYY', yyyy)
      .replaceAll('MMMM', mmmm)
      .replaceAll('MMM', mmm)
      .replaceAll('MM', mm)
      .replaceAll('DD', dd)
      .replaceAllMapped(RegExp(r'\bD\b'), (_) => d);
}

/// Builds a zero-storage Google Photos date search URI for [date].
Uri buildGooglePhotosSearchUri(
  LogicalDate date, {
  String template = kDefaultGooglePhotosDateTemplate,
}) {
  final formatted = formatGooglePhotosDate(date, template);
  return Uri.parse(
    'https://photos.google.com/search/${Uri.encodeComponent(formatted)}',
  );
}

/// Transient in-memory handle referencing a read-only Android MediaStore item.
/// Never written to disk, synced, or persisted inside SQLite.
@immutable
class DevicePhotoItem {
  const DevicePhotoItem({
    required this.contentUri,
    required this.displayName,
    required this.takenAtMs,
    this.thumbnailBytes,
  });

  final String contentUri;
  final String displayName;
  final int takenAtMs;
  final Uint8List? thumbnailBytes;
}

@immutable
class PhotoDateQueryResult {
  const PhotoDateQueryResult({
    this.launchedExternally = false,
    this.devicePhotos = const <DevicePhotoItem>[],
    this.permissionRequired = false,
    this.message,
    this.openedUri,
  });

  final bool launchedExternally;
  final List<DevicePhotoItem> devicePhotos;
  final bool permissionRequired;
  final String? message;
  final Uri? openedUri;
}

/// Pluggable zero-storage photo date link interface (Google Photos, Android
/// MediaStore, and future Immich / Ente / Apple Photos providers).
abstract interface class PhotoLinkProvider {
  PhotoProviderKind get kind;

  Future<PhotoDateQueryResult> openPhotosForDate(LogicalDate date);
}

class GooglePhotosLinkProvider implements PhotoLinkProvider {
  GooglePhotosLinkProvider({
    this.dateTemplate = kDefaultGooglePhotosDateTemplate,
    PhotoPlatformBridge? platform,
  }) : _platform = platform ?? createPhotoPlatformBridge();

  final String dateTemplate;
  final PhotoPlatformBridge _platform;

  @override
  PhotoProviderKind get kind => PhotoProviderKind.googlePhotos;

  @override
  Future<PhotoDateQueryResult> openPhotosForDate(LogicalDate date) async {
    final uri = buildGooglePhotosSearchUri(date, template: dateTemplate);
    final launched = await _platform.openExternalUrl(uri.toString());
    return PhotoDateQueryResult(
      launchedExternally: launched,
      openedUri: uri,
      message: launched
          ? null
          : 'Could not open Google Photos automatically. Copy the link below.',
    );
  }
}

class AndroidMediaStorePhotoProvider implements PhotoLinkProvider {
  AndroidMediaStorePhotoProvider({
    PhotoPlatformBridge? platform,
  }) : _platform = platform ?? createPhotoPlatformBridge();

  final PhotoPlatformBridge _platform;

  @override
  PhotoProviderKind get kind => PhotoProviderKind.androidMediaStore;

  @override
  Future<PhotoDateQueryResult> openPhotosForDate(LogicalDate date) async {
    if (!_platform.supportsDeviceMediaStore) {
      return const PhotoDateQueryResult(
        message: 'Device Gallery viewer is available on Android only.',
      );
    }
    final hasPerm = await _platform.hasPhotoPermission();
    if (!hasPerm) {
      return const PhotoDateQueryResult(
        permissionRequired: true,
        message:
            'Allow photo access to browse photos taken on this date without copying any files.',
      );
    }
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    final items = await _platform.queryMediaStoreByDate(
      startMs: start.millisecondsSinceEpoch,
      endMs: end.millisecondsSinceEpoch,
    );
    return PhotoDateQueryResult(devicePhotos: items);
  }
}
