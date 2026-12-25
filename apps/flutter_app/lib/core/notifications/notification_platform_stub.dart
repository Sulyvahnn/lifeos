import 'notification_models.dart';
import 'notification_platform.dart';

class _StubNotificationPlatformBridge implements NotificationPlatformBridge {
  const _StubNotificationPlatformBridge();

  @override
  bool get isSupported => false;

  @override
  Future<bool> hasNotificationPermission() async => false;

  @override
  Future<bool> requestNotificationPermission() async => false;

  @override
  Future<bool> canScheduleExactAlarms() async => false;

  @override
  Future<bool> openExactAlarmSettings() async => false;

  @override
  Future<bool> scheduleAlarm(ScheduledAlarmPayload payload) async => false;

  @override
  Future<void> cancelAlarm(int notificationId) async {}

  @override
  Future<List<PendingNotificationAction>> consumePendingActions() async =>
      const <PendingNotificationAction>[];

  @override
  void listenForActions(
    void Function(PendingNotificationAction action) onAction,
  ) {}

  @override
  void dispose() {}
}

NotificationPlatformBridge createNotificationPlatformBridge() =>
    const _StubNotificationPlatformBridge();
