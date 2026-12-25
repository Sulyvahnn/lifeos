import 'dart:convert';

import 'package:meta/meta.dart';

const String kPrefDailyRhythmConfig = 'daily_rhythm_config';

enum NotificationStatus {
  scheduled('scheduled'),
  fired('fired'),
  snoozed('snoozed'),
  dismissed('dismissed'),
  completed('completed');

  const NotificationStatus(this.dbValue);

  final String dbValue;

  static NotificationStatus fromDb(String raw) {
    return switch (raw) {
      'fired' => NotificationStatus.fired,
      'snoozed' => NotificationStatus.snoozed,
      'dismissed' => NotificationStatus.dismissed,
      'completed' => NotificationStatus.completed,
      _ => NotificationStatus.scheduled,
    };
  }
}

@immutable
class DailyRhythmConfig {
  const DailyRhythmConfig({
    this.morningEnabled = false,
    this.morningHour = 8,
    this.morningMinute = 30,
    this.eveningEnabled = false,
    this.eveningHour = 21,
    this.eveningMinute = 0,
  });

  final bool morningEnabled;
  final int morningHour;
  final int morningMinute;
  final bool eveningEnabled;
  final int eveningHour;
  final int eveningMinute;

  DailyRhythmConfig copyWith({
    bool? morningEnabled,
    int? morningHour,
    int? morningMinute,
    bool? eveningEnabled,
    int? eveningHour,
    int? eveningMinute,
  }) {
    return DailyRhythmConfig(
      morningEnabled: morningEnabled ?? this.morningEnabled,
      morningHour: morningHour ?? this.morningHour,
      morningMinute: morningMinute ?? this.morningMinute,
      eveningEnabled: eveningEnabled ?? this.eveningEnabled,
      eveningHour: eveningHour ?? this.eveningHour,
      eveningMinute: eveningMinute ?? this.eveningMinute,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'morningEnabled': morningEnabled,
        'morningHour': morningHour,
        'morningMinute': morningMinute,
        'eveningEnabled': eveningEnabled,
        'eveningHour': eveningHour,
        'eveningMinute': eveningMinute,
      };

  String toJsonString() => jsonEncode(toJson());

  static DailyRhythmConfig tryParseJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return const DailyRhythmConfig();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const DailyRhythmConfig();
      }
      int clampInt(Object? val, int fallback, int min, int max) {
        if (val is int) {
          return val.clamp(min, max);
        }
        return fallback;
      }

      return DailyRhythmConfig(
        morningEnabled: decoded['morningEnabled'] == true,
        morningHour: clampInt(decoded['morningHour'], 8, 0, 23),
        morningMinute: clampInt(decoded['morningMinute'], 30, 0, 59),
        eveningEnabled: decoded['eveningEnabled'] == true,
        eveningHour: clampInt(decoded['eveningHour'], 21, 0, 23),
        eveningMinute: clampInt(decoded['eveningMinute'], 0, 0, 59),
      );
    } on FormatException {
      return const DailyRhythmConfig();
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DailyRhythmConfig &&
            other.morningEnabled == morningEnabled &&
            other.morningHour == morningHour &&
            other.morningMinute == morningMinute &&
            other.eveningEnabled == eveningEnabled &&
            other.eveningHour == eveningHour &&
            other.eveningMinute == eveningMinute;
  }

  @override
  int get hashCode => Object.hash(
        morningEnabled,
        morningHour,
        morningMinute,
        eveningEnabled,
        eveningHour,
        eveningMinute,
      );
}

@immutable
class ScheduledAlarmPayload {
  const ScheduledAlarmPayload({
    required this.notificationId,
    required this.stateId,
    required this.entityType,
    required this.entityId,
    required this.title,
    required this.body,
    required this.fireAtUtc,
    this.channelId = 'lifeos_reminders',
  });

  final int notificationId;
  final String stateId;
  final String entityType; // 'task' | 'log_node' | 'daily_rhythm'
  final String entityId;
  final String title;
  final String body;
  final int fireAtUtc;
  final String channelId;

  Map<String, Object?> toMap() => <String, Object?>{
        'notificationId': notificationId,
        'stateId': stateId,
        'entityType': entityType,
        'entityId': entityId,
        'title': title,
        'body': body,
        'fireAtUtc': fireAtUtc,
        'channelId': channelId,
      };
}

@immutable
class PendingNotificationAction {
  const PendingNotificationAction({
    required this.stateId,
    required this.action,
    this.snoozeMinutes,
  });

  final String stateId;
  final String action; // 'complete' | 'snooze' | 'dismiss'
  final int? snoozeMinutes;
}

/// Deterministic positive 31-bit integer alarm ID suitable for Android
/// `PendingIntent` request codes and `NotificationManager` IDs (dart2js-safe).
int stableAlarmIntId(String stateId) {
  var hash = 0x811c9dc5;
  for (var i = 0; i < stateId.length; i++) {
    hash ^= stateId.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash == 0 ? 1 : hash;
}

/// Computes the next UTC epoch ms matching local wall-clock `[hour]:[minute]`
/// strictly after [nowLocal].
int computeNextDailyRhythmFireUtc({
  required DateTime nowLocal,
  required int hour,
  required int minute,
}) {
  final candidate = DateTime(
    nowLocal.year,
    nowLocal.month,
    nowLocal.day,
    hour,
    minute,
  );
  final resolved = candidate.isAfter(nowLocal)
      ? candidate
      : DateTime(
          nowLocal.year,
          nowLocal.month,
          nowLocal.day + 1,
          hour,
          minute,
        );
  return resolved.toUtc().millisecondsSinceEpoch;
}

/// Computes appointment reminder occurrence keys and UTC fire timestamps from
/// negative lead-time offsets (e.g. `[-60, -15]` minutes before start).
List<({String occurrenceKey, int fireAtUtc, int offsetMinutes})>
    computeAppointmentReminderSpecs({
  required int occurredAtUtc,
  required List<int> offsetsMinutes,
}) {
  final uniqueSorted = offsetsMinutes.where((m) => m <= 0).toSet().toList()
    ..sort();
  return uniqueSorted
      .map(
        (offset) => (
          occurrenceKey: 'offset:$offset',
          fireAtUtc: occurredAtUtc + offset * Duration.millisecondsPerMinute,
          offsetMinutes: offset,
        ),
      )
      .toList(growable: false);
}
