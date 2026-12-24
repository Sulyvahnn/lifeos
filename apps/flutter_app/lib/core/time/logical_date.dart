import 'package:meta/meta.dart';

/// A pinned Gregorian calendar date (`YYYY-MM-DD`) decoupled from UTC offsets
/// and DST transitions so past memories never shift across timezones.
@immutable
class LogicalDate implements Comparable<LogicalDate> {
  LogicalDate(this.year, this.month, this.day) {
    if (!isValidDate(year, month, day)) {
      throw ArgumentError.value(
        '$year-$month-$day',
        'date',
        'Invalid Gregorian calendar date.',
      );
    }
  }

  /// Creates a [LogicalDate] from a strict `YYYY-MM-DD` string.
  factory LogicalDate.parse(String iso) {
    final parsed = tryParse(iso);
    if (parsed == null) {
      throw FormatException(
        'Expected a valid YYYY-MM-DD logical date.',
        iso,
      );
    }
    return parsed;
  }

  /// Creates a [LogicalDate] from local wall-clock components, shifting back
  /// one calendar day when [wallClock.hour] is strictly before [rolloverHour].
  factory LogicalDate.fromLocalWallClock(
    DateTime wallClock, {
    int rolloverHour = 0,
  }) {
    _validateRolloverHour(rolloverHour);
    final base = LogicalDate(wallClock.year, wallClock.month, wallClock.day);
    return wallClock.hour < rolloverHour ? base.addDays(-1) : base;
  }

  /// Converts [dt] into local wall time (when UTC) and applies [rolloverHour].
  factory LogicalDate.fromDateTime(
    DateTime dt, {
    int rolloverHour = 0,
  }) {
    final local = dt.isUtc ? dt.toLocal() : dt;
    return LogicalDate.fromLocalWallClock(local, rolloverHour: rolloverHour);
  }

  /// Deterministically derives a [LogicalDate] from an exact UTC epoch ms
  /// instant and explicit [timezoneOffsetMinutes] (east = positive).
  factory LogicalDate.fromUtcWithOffset(
    int epochMs, {
    required int timezoneOffsetMinutes,
    int rolloverHour = 0,
  }) {
    final wallClock = DateTime.fromMillisecondsSinceEpoch(
      epochMs + timezoneOffsetMinutes * Duration.millisecondsPerMinute,
      isUtc: true,
    );
    return LogicalDate.fromLocalWallClock(
      wallClock,
      rolloverHour: rolloverHour,
    );
  }

  /// Returns today's logical date using [clock] (defaults to `DateTime.now`).
  factory LogicalDate.today({
    int rolloverHour = 0,
    DateTime Function()? clock,
  }) {
    return LogicalDate.fromDateTime(
      (clock ?? DateTime.now)(),
      rolloverHour: rolloverHour,
    );
  }

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static const List<int> _daysPerMonth = <int>[
    31,
    28,
    31,
    30,
    31,
    30,
    31,
    31,
    30,
    31,
    30,
    31,
  ];

  final int year;
  final int month;
  final int day;

  /// Parses a strict `YYYY-MM-DD` string, returning `null` if malformed or
  /// not a valid calendar date.
  static LogicalDate? tryParse(String iso) {
    final match = _isoPattern.firstMatch(iso);
    if (match == null) {
      return null;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (!isValidDate(year, month, day)) {
      return null;
    }
    return LogicalDate(year, month, day);
  }

  /// Returns whether [year] is a Gregorian leap year.
  static bool isLeapYearValue(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Returns the number of days in [month] (1..12) of [year].
  static int daysIn(int year, int month) {
    if (month < 1 || month > 12) {
      throw RangeError.range(month, 1, 12, 'month');
    }
    if (month == 2 && isLeapYearValue(year)) {
      return 29;
    }
    return _daysPerMonth[month - 1];
  }

  /// Returns whether `(year, month, day)` is a valid Gregorian date.
  static bool isValidDate(int year, int month, int day) {
    if (year < 1 || year > 9999) {
      return false;
    }
    if (month < 1 || month > 12) {
      return false;
    }
    return day >= 1 && day <= daysIn(year, month);
  }

  static void _validateRolloverHour(int rolloverHour) {
    RangeError.checkValueInInterval(rolloverHour, 0, 11, 'rolloverHour');
  }

  bool get isLeapYear => isLeapYearValue(year);

  int get daysInMonth => daysIn(year, month);

  /// ISO weekday (`1` = Monday through `7` = Sunday).
  int get weekday => toUtcMidnight().weekday;

  /// Adds [days] calendar days without DST drift.
  LogicalDate addDays(int days) {
    final shifted = toUtcMidnight().add(Duration(days: days));
    return LogicalDate(shifted.year, shifted.month, shifted.day);
  }

  /// Adds [months] calendar months, clamping [day] to the destination month's
  /// maximum length (e.g. Jan 31 + 1 month -> Feb 28/29).
  LogicalDate addMonths(int months) {
    final totalMonths = (year * 12) + (month - 1) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = daysIn(targetYear, targetMonth);
    final targetDay = day > maxDay ? maxDay : day;
    return LogicalDate(targetYear, targetMonth, targetDay);
  }

  /// Adds [years] calendar years, clamping Feb 29 on non-leap years to Feb 28.
  LogicalDate addYears(int years) {
    final targetYear = year + years;
    final maxDay = daysIn(targetYear, month);
    final targetDay = day > maxDay ? maxDay : day;
    return LogicalDate(targetYear, month, targetDay);
  }

  /// Signed calendar-day difference (`other - this`).
  int daysUntil(LogicalDate other) {
    final diff = other.toUtcMidnight().difference(toUtcMidnight());
    return diff.inDays;
  }

  /// Returns local midnight for this logical date.
  DateTime toLocalMidnight() => DateTime(year, month, day);

  /// Returns UTC midnight for this logical date (used for DST-free arithmetic).
  DateTime toUtcMidnight() => DateTime.utc(year, month, day);

  /// Formats as canonical ISO `YYYY-MM-DD`.
  String toIsoString() {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  int compareTo(LogicalDate other) {
    if (year != other.year) {
      return year.compareTo(other.year);
    }
    if (month != other.month) {
      return month.compareTo(other.month);
    }
    return day.compareTo(other.day);
  }

  bool operator <(LogicalDate other) => compareTo(other) < 0;
  bool operator <=(LogicalDate other) => compareTo(other) <= 0;
  bool operator >(LogicalDate other) => compareTo(other) > 0;
  bool operator >=(LogicalDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LogicalDate &&
            other.year == year &&
            other.month == month &&
            other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}
