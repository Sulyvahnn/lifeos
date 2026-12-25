import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'photo_link_provider.dart';
import 'photo_platform.dart';

class _WebPhotoPlatformBridge implements PhotoPlatformBridge {
  const _WebPhotoPlatformBridge();

  @override
  bool get supportsDeviceMediaStore => false;

  @override
  Future<bool> openExternalUrl(String url) async {
    try {
      if (!globalContext.hasProperty('open'.toJS).toDart) {
        return false;
      }
      globalContext.callMethod<JSAny?>(
        'open'.toJS,
        url.toJS,
        '_blank'.toJS,
        'noopener,noreferrer'.toJS,
      );
      return true;
    } on Object {
      return false;
    }
  }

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
    const _WebPhotoPlatformBridge();
