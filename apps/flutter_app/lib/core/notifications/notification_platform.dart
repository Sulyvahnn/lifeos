import 'notification_models.dart';

export 'notification_platform_stub.dart'
    if (dart.library.io) 'notification_platform_io.dart';

/// Platform bridge scheduling exact local alarms and handling shade actions.
abstract interface class NotificationPlatformBridge {
  bool get isSupported;

  Future<bool> hasNotificationPermission();

  Future<bool> requestNotificationPermission();

  Future<bool> canScheduleExactAlarms();

  Future<bool> openExactAlarmSettings();

  Future<bool> scheduleAlarm(ScheduledAlarmPayload payload);

  Future<void> cancelAlarm(int notificationId);

  Future<List<PendingNotificationAction>> consumePendingActions();

  void listenForActions(
    void Function(PendingNotificationAction action) onAction,
  );

  void dispose();
}
