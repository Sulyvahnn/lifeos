import '../../../core/time/logical_date.dart';

/// Pure-Dart date display labels and On This Day / birthday helpers for the
/// sparse birth-to-future Journal.
abstract final class JournalDateFormatter {
  static const List<String> _weekdaysShort = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _monthsShort = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthsFull = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> weekdayInitials = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  /// Formats e.g. `Thu, Dec 24, 2026`.
  static String formatFullDate(LogicalDate date) {
    final weekday = _weekdaysShort[date.weekday - 1];
    final month = _monthsShort[date.month - 1];
    return '$weekday, $month ${date.day}, ${date.year}';
  }

  /// Formats e.g. `December 2026`.
  static String formatMonthYear(int year, int month) {
    final monthName = _monthsFull[month - 1];
    return '$monthName $year';
  }

  /// Formats a concise eyebrow label relative to [today] and optional [birthDate].
  static String formatRelativeDayLabel({
    required LogicalDate date,
    required LogicalDate today,
    LogicalDate? birthDate,
  }) {
    if (birthDate != null && date == birthDate) {
      return 'Birth Day';
    }
    final delta = today.daysUntil(date);
    if (delta == 0) {
      return 'Today';
    }
    if (delta == -1) {
      return 'Yesterday';
    }
    if (delta == 1) {
      return 'Tomorrow';
    }
    final absDays = delta.abs();
    if (absDays < 30) {
      return delta < 0 ? '$absDays days ago' : 'In $absDays days';
    }
    if (absDays < 365) {
      final months = (absDays / 30).floor().clamp(1, 11);
      final unit = months == 1 ? 'month' : 'months';
      return delta < 0 ? '$months $unit ago' : 'In $months $unit';
    }
    final earlier = delta < 0 ? date : today;
    final later = delta < 0 ? today : date;
    var years = later.year - earlier.year;
    if (earlier.addYears(years) > later) {
      years -= 1;
    }
    if (years < 1) {
      return delta < 0 ? '11 months ago' : 'In 11 months';
    }
    final unit = years == 1 ? 'year' : 'years';
    return delta < 0 ? '$years $unit ago' : 'In $years $unit';
  }

  /// Returns `MM-DD` suffixes to match historical `On This Day` rows.
  /// On non-leap Feb 28, also includes `02-29` so leap-day memories still echo.
  static List<String> monthDaySuffixesForOnThisDay(LogicalDate date) {
    final mm = date.month.toString().padLeft(2, '0');
    final dd = date.day.toString().padLeft(2, '0');
    final suffixes = <String>['$mm-$dd'];
    if (date.month == 2 && date.day == 28 && !date.isLeapYear) {
      suffixes.add('02-29');
    }
    return suffixes;
  }

  /// Returns `true` on anniversaries of [birthDate] (including Feb 29 birthdays
  /// celebrated on non-leap Feb 28).
  static bool isBirthday(LogicalDate date, LogicalDate birthDate) {
    if (date.year < birthDate.year) {
      return false;
    }
    if (date.month == birthDate.month && date.day == birthDate.day) {
      return true;
    }
    return birthDate.month == 2 &&
        birthDate.day == 29 &&
        !date.isLeapYear &&
        date.month == 2 &&
        date.day == 28;
  }
}
