import 'dart:io';

import 'package:flutter/services.dart';

import 'photo_link_provider.dart';
import 'photo_platform.dart';

class _IoPhotoPlatformBridge implements PhotoPlatformBridge {
  _IoPhotoPlatformBridge()
      : _channel = const MethodChannel('dev.lifeos.lifeos_app/photo_links');

  final MethodChannel _channel;

  @override
  bool get supportsDeviceMediaStore => Platform.isAndroid;

  @override
  Future<bool> openExternalUrl(String url) async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      final ok = await _channel.invokeMethod<bool>(
        'openExternalUrl',
        <String, Object?>{'url': url},
      );
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> hasPhotoPermission() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('hasPhotoPermission') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestPhotoPermission() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('requestPhotoPermission') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<DevicePhotoItem>> queryMediaStoreByDate({
    required int startMs,
    required int endMs,
  }) async {
    if (!Platform.isAndroid) {
      return const <DevicePhotoItem>[];
    }
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>(
        'queryMediaStoreByDate',
        <String, Object?>{'startMs': startMs, 'endMs': endMs},
      );
      if (raw == null) {
        return const <DevicePhotoItem>[];
      }
      final items = <DevicePhotoItem>[];
      for (final entry in raw) {
        if (entry is! Map) {
          continue;
        }
        final uri = entry['contentUri'];
        final name = entry['displayName'];
        final taken = entry['takenAtMs'];
        final thumb = entry['thumbnailBytes'];
        if (uri is String && uri.isNotEmpty) {
          items.add(
            DevicePhotoItem(
              contentUri: uri,
              displayName: name is String ? name : 'Photo',
              takenAtMs: taken is int ? taken : 0,
              thumbnailBytes: thumb is Uint8List ? thumb : null,
            ),
          );
        }
      }
      return items;
    } on MissingPluginException {
      return const <DevicePhotoItem>[];
    } on PlatformException {
      return const <DevicePhotoItem>[];
    }
  }

  @override
  Future<bool> openContentUri(String contentUri) async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>(
            'openContentUri',
            <String, Object?>{'contentUri': contentUri},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

PhotoPlatformBridge createPhotoPlatformBridge() => _IoPhotoPlatformBridge();
