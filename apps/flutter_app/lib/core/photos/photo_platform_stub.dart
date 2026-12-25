import 'photo_link_provider.dart';
import 'photo_platform.dart';

class _StubPhotoPlatformBridge implements PhotoPlatformBridge {
  const _StubPhotoPlatformBridge();

  @override
  bool get supportsDeviceMediaStore => false;

  @override
  Future<bool> openExternalUrl(String url) async => false;

  @override
  Future<bool> hasPhotoPermission() async => false;

  @override
  Future<bool> requestPhotoPermission() async => false;

  @override
  Future<List<DevicePhotoItem>> queryMediaStoreByDate({
    required int startMs,
    required int endMs,
  }) async =>
      const <DevicePhotoItem>[];

  @override
  Future<bool> openContentUri(String contentUri) async => false;
}

PhotoPlatformBridge createPhotoPlatformBridge() =>
    const _StubPhotoPlatformBridge();
