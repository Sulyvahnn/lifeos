import 'package:meta/meta.dart';

import '../../../core/time/logical_date.dart';

/// Supported RFC-5545 recurrence frequencies for LifeOS tasks.
enum RecurrenceFrequency {
  daily('DAILY', 'Day', 'days'),
  weekly('WEEKLY', 'Week', 'weeks'),
  monthly('MONTHLY', 'Month', 'months');

  const RecurrenceFrequency(this.rruleValue, this.singularUnit, this.pluralUnit);

  final String rruleValue;
  final String singularUnit;
  final String pluralUnit;

  static RecurrenceFrequency? tryParse(String raw) {
    return switch (raw.toUpperCase()) {
      'DAILY' => RecurrenceFrequency.daily,
      'WEEKLY' => RecurrenceFrequency.weekly,
      'MONTHLY' => RecurrenceFrequency.monthly,
      _ => null,
    };
  }
}

/// Deterministic RFC-5545 subset recurrence rule (`DAILY`, `WEEKLY;BYDAY=...`,
/// `MONTHLY;BYMONTHDAY=...`, optional `INTERVAL=N`).
@immutable
class RecurrenceRule {
  RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    List<int> byDay = const <int>[],
    this.byMonthDay,
  }) : byDay = _normalizeWeekdays(byDay) {
    if (interval < 1) {
      throw ArgumentError.value(interval, 'interval', 'Interval must be >= 1.');
    }
    if (byMonthDay != null && (byMonthDay! < 1 || byMonthDay! > 31)) {
      throw ArgumentError.value(
        byMonthDay,
        'byMonthDay',
        'byMonthDay must be in 1..31.',
      );
    }
  }

  final RecurrenceFrequency frequency;
  final int interval;
  final List<int> byDay; // sorted unique ISO weekdays 1 (Mon) .. 7 (Sun)
  final int? byMonthDay; // 1 .. 31

  static const Map<int, String> _isoToRruleDay = <int, String>{
    1: 'MO',
    2: 'TU',
    3: 'WE',
    4: 'TH',
    5: 'FR',
    6: 'SA',
    7: 'SU',
  };

  static const Map<String, int> _rruleDayToIso = <String, int>{
    'MO': 1,
    'TU': 2,
    'WE': 3,
    'TH': 4,
    'FR': 5,
    'SA': 6,
    'SU': 7,
  };

  static const Map<int, String> _isoToShortLabel = <int, String>{
    1: 'Mon',
    2: 'Tue',
    3: 'Wed',
    4: 'Thu',
    5: 'Fri',
    6: 'Sat',
    7: 'Sun',
  };

  static List<int> _normalizeWeekdays(List<int> days) {
    final valid = <int>{};
    for (final day in days) {
      if (day < 1 || day > 7) {
        throw ArgumentError.value(day, 'byDay', 'Weekday must be in 1..7.');
      }
      valid.add(day);
    }
    final sorted = valid.toList()..sort();
    return List<int>.unmodifiable(sorted);
  }

  /// Parses an RFC-5545 subset RRULE string (with or without `RRULE:` prefix),
  /// returning `null` if empty or malformed.
  static RecurrenceRule? tryParse(String? raw) {
    if (raw == null) {
      return null;
    }
    var trimmed = raw.trim().toUpperCase();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('RRULE:')) {
      trimmed = trimmed.substring(6).trim();
    }
    if (trimmed.isEmpty) {
      return null;
    }

    RecurrenceFrequency? frequency;
    var interval = 1;
    final byDay = <int>[];
    int? byMonthDay;

    for (final part in trimmed.split(';')) {
      final token = part.trim();
      if (token.isEmpty) {
        continue;
      }
      final eqIndex = token.indexOf('=');
      if (eqIndex <= 0 || eqIndex == token.length - 1) {
        return null;
      }
      final key = token.substring(0, eqIndex).trim();
      final value = token.substring(eqIndex + 1).trim();
      switch (key) {
        case 'FREQ':
          frequency = RecurrenceFrequency.tryParse(value);
          if (frequency == null) {
            return null;
          }
        case 'INTERVAL':
          final parsed = int.tryParse(value);
          if (parsed == null || parsed < 1) {
            return null;
          }
          interval = parsed;
        case 'BYDAY':
          byDay.clear();
          for (final code in value.split(',')) {
            final iso = _rruleDayToIso[code.trim()];
            if (iso == null) {
              return null;
            }
            byDay.add(iso);
          }
          if (byDay.isEmpty) {
            return null;
          }
        case 'BYMONTHDAY':
          final parsed = int.tryParse(value);
          if (parsed == null || parsed < 1 || parsed > 31) {
            return null;
          }
          byMonthDay = parsed;
        default:
          return null;
      }
    }

    if (frequency == null) {
      return null;
    }

    return RecurrenceRule(
      frequency: frequency,
      interval: interval,
      byDay: frequency == RecurrenceFrequency.weekly ? byDay : const <int>[],
      byMonthDay:
          frequency == RecurrenceFrequency.monthly ? byMonthDay : null,
    );
  }

  /// Canonical uppercase RRULE string (omits default `INTERVAL=1`).
  String toRruleString() {
    final parts = <String>['FREQ=${frequency.rruleValue}'];
    if (interval > 1) {
      parts.add('INTERVAL=$interval');
    }
    if (frequency == RecurrenceFrequency.weekly && byDay.isNotEmpty) {
      parts.add('BYDAY=${byDay.map((d) => _isoToRruleDay[d]!).join(',')}');
    }
    if (frequency == RecurrenceFrequency.monthly && byMonthDay != null) {
      parts.add('BYMONTHDAY=$byMonthDay');
    }
    return parts.join(';');
  }

  /// Concise human label suitable for Task cards and editor previews.
  String formatHumanLabel() {
    final base = switch (frequency) {
      RecurrenceFrequency.daily =>
        interval == 1 ? 'Daily' : 'Every $interval days',
      RecurrenceFrequency.weekly =>
        interval == 1 ? 'Weekly' : 'Every $interval weeks',
      RecurrenceFrequency.monthly =>
        interval == 1 ? 'Monthly' : 'Every $interval months',
    };

    if (frequency == RecurrenceFrequency.weekly && byDay.isNotEmpty) {
      if (byDay.length == 5 &&
          byDay.every((d) => d >= 1 && d <= 5) &&
          interval == 1) {
        return 'Weekdays';
      }
      final daysLabel = byDay.map((d) => _isoToShortLabel[d]!).join(', ');
      return '$base · $daysLabel';
    }
    if (frequency == RecurrenceFrequency.monthly && byMonthDay != null) {
      return '$base · Day $byMonthDay';
    }
    return base;
  }

  /// Computes the next deterministic logical date strictly after [anchorDate].
  ///
  /// Monthly rules with [byMonthDay] clamp to the destination month length
  /// without mutating the rule (e.g. Jan 31 -> Feb 28/29 -> Mar 31).
  LogicalDate nextOccurrence(LogicalDate anchorDate) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return anchorDate.addDays(interval);

      case RecurrenceFrequency.weekly:
        if (byDay.isEmpty) {
          return anchorDate.addDays(7 * interval);
        }
        final currentWeekday = anchorDate.weekday;
        for (final targetWeekday in byDay) {
          if (targetWeekday > currentWeekday) {
            return anchorDate.addDays(targetWeekday - currentWeekday);
          }
        }
        final mondayOfCurrentWeek = anchorDate.addDays(-(currentWeekday - 1));
        return mondayOfCurrentWeek.addDays(7 * interval + (byDay.first - 1));

      case RecurrenceFrequency.monthly:
        final totalMonths =
            (anchorDate.year * 12) + (anchorDate.month - 1) + interval;
        final targetYear = totalMonths ~/ 12;
        final targetMonth = (totalMonths % 12) + 1;
        final desiredDay = byMonthDay ?? anchorDate.day;
        final maxDay = LogicalDate.daysIn(targetYear, targetMonth);
        return LogicalDate(
          targetYear,
          targetMonth,
          desiredDay > maxDay ? maxDay : desiredDay,
        );
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! RecurrenceRule ||
        other.frequency != frequency ||
        other.interval != interval ||
        other.byMonthDay != byMonthDay ||
        other.byDay.length != byDay.length) {
      return false;
    }
    for (var i = 0; i < byDay.length; i++) {
      if (byDay[i] != other.byDay[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(frequency, interval, Object.hashAll(byDay), byMonthDay);
}
