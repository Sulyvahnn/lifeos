import 'photo_link_provider.dart';

export 'photo_platform_stub.dart'
    if (dart.library.js_interop) 'photo_platform_web.dart'
    if (dart.library.io) 'photo_platform_io.dart';

/// Platform bridge opening external photo search links or querying transient
/// read-only Android MediaStore items.
abstract interface class PhotoPlatformBridge {
  bool get supportsDeviceMediaStore;

  Future<bool> openExternalUrl(String url);

  Future<bool> hasPhotoPermission();

  Future<bool> requestPhotoPermission();

  Future<List<DevicePhotoItem>> queryMediaStoreByDate({
    required int startMs,
    required int endMs,
  });

  Future<bool> openContentUri(String contentUri);
}
