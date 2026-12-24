import 'package:meta/meta.dart';

import 'logical_date.dart';

/// Calendar age breakdown from a birthdate to a target [LogicalDate].
@immutable
class LifeAge {
  const LifeAge({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.isBeforeBirth,
  });

  final int years;
  final int months;
  final int days;
  final int totalDays;
  final bool isBeforeBirth;

  /// Concise readout matching the Today Journal header (`Age 10y 0m 0d`).
  String formatShort() {
    if (isBeforeBirth) {
      return '${totalDays.abs()}d before birth';
    }
    return 'Age ${years}y ${months}m ${days}d';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LifeAge &&
            other.years == years &&
            other.months == months &&
            other.days == days &&
            other.totalDays == totalDays &&
            other.isBeforeBirth == isBeforeBirth;
  }

  @override
  int get hashCode => Object.hash(years, months, days, totalDays, isBeforeBirth);

  @override
  String toString() =>
      'LifeAge(years: $years, months: $months, days: $days, '
      'totalDays: $totalDays, isBeforeBirth: $isBeforeBirth)';
}

/// Computes exact birth-to-date calendar age across leap years and month ends.
abstract final class AgeCalculator {
  static LifeAge calculate({
    required LogicalDate birthDate,
    required LogicalDate targetDate,
  }) {
    if (targetDate < birthDate) {
      return LifeAge(
        years: 0,
        months: 0,
        days: 0,
        totalDays: birthDate.daysUntil(targetDate),
        isBeforeBirth: true,
      );
    }

    var totalMonths =
        (targetDate.year - birthDate.year) * 12 +
        (targetDate.month - birthDate.month);
    var anchor = birthDate.addMonths(totalMonths);
    if (anchor > targetDate) {
      totalMonths -= 1;
      anchor = birthDate.addMonths(totalMonths);
    }

    final days = anchor.daysUntil(targetDate);
    return LifeAge(
      years: totalMonths ~/ 12,
      months: totalMonths % 12,
      days: days,
      totalDays: birthDate.daysUntil(targetDate),
      isBeforeBirth: false,
    );
  }
}
