import 'dart:io';

import 'package:flutter/services.dart';

import 'notification_models.dart';
import 'notification_platform.dart';

class _IoNotificationPlatformBridge implements NotificationPlatformBridge {
  _IoNotificationPlatformBridge()
      : _channel = const MethodChannel('dev.lifeos.lifeos_app/notifications');

  final MethodChannel _channel;

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<bool> hasNotificationPermission() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('hasNotificationPermission') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestNotificationPermission() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel
              .invokeMethod<bool>('requestNotificationPermission') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('canScheduleExactAlarms') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> openExactAlarmSettings() async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>('openExactAlarmSettings') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> scheduleAlarm(ScheduledAlarmPayload payload) async {
    if (!Platform.isAndroid) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>(
            'scheduleAlarm',
            payload.toMap(),
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> cancelAlarm(int notificationId) async {
    if (!Platform.isAndroid) {
      return;
    }
    try {
      await _channel.invokeMethod<void>(
        'cancelAlarm',
        <String, Object?>{'notificationId': notificationId},
      );
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  @override
  Future<List<PendingNotificationAction>> consumePendingActions() async {
    if (!Platform.isAndroid) {
      return const <PendingNotificationAction>[];
    }
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>(
        'consumePendingActions',
      );
      if (raw == null) {
        return const <PendingNotificationAction>[];
      }
      final actions = <PendingNotificationAction>[];
      for (final entry in raw) {
        final parsed = _parseAction(entry);
        if (parsed != null) {
          actions.add(parsed);
        }
      }
      return actions;
    } on MissingPluginException {
      return const <PendingNotificationAction>[];
    } on PlatformException {
      return const <PendingNotificationAction>[];
    }
  }

  @override
  void listenForActions(
    void Function(PendingNotificationAction action) onAction,
  ) {
    if (!Platform.isAndroid) {
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNotificationAction') {
        final parsed = _parseAction(call.arguments);
        if (parsed != null) {
          onAction(parsed);
        }
      }
    });
  }

  @override
  void dispose() {
    if (!Platform.isAndroid) {
      return;
    }
    _channel.setMethodCallHandler(null);
  }

  PendingNotificationAction? _parseAction(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final stateId = raw['stateId'];
    final action = raw['action'];
    final snoozeMinutes = raw['snoozeMinutes'];
    if (stateId is String &&
        stateId.isNotEmpty &&
        action is String &&
        action.isNotEmpty) {
      return PendingNotificationAction(
        stateId: stateId,
        action: action,
        snoozeMinutes: snoozeMinutes is int ? snoozeMinutes : null,
      );
    }
    return null;
  }
}

NotificationPlatformBridge createNotificationPlatformBridge() =>
    _IoNotificationPlatformBridge();
