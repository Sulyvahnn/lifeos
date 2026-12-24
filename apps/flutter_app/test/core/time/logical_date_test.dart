import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/time/logical_date.dart';

void main() {
  group('LogicalDate validation and parsing', () {
    test('enforces Gregorian leap year rules including century rules', () {
      expect(LogicalDate.isLeapYearValue(2000), isTrue);
      expect(LogicalDate.isLeapYearValue(1900), isFalse);
      expect(LogicalDate.isLeapYearValue(2024), isTrue);
      expect(LogicalDate.isLeapYearValue(2025), isFalse);

      expect(LogicalDate(2000, 2, 29).toIsoString(), '2000-02-29');
      expect(LogicalDate(2024, 2, 29).toIsoString(), '2024-02-29');
      expect(() => LogicalDate(1900, 2, 29), throwsArgumentError);
      expect(() => LogicalDate(2025, 2, 29), throwsArgumentError);
      expect(() => LogicalDate(2025, 13, 1), throwsArgumentError);
      expect(() => LogicalDate(2025, 4, 31), throwsArgumentError);
    });

    test('parses strict YYYY-MM-DD and rejects malformed input', () {
      expect(LogicalDate.parse('2026-12-24'), LogicalDate(2026, 12, 24));
      expect(LogicalDate.tryParse('2026-1-5'), isNull);
      expect(LogicalDate.tryParse('2026-02-29'), isNull);
      expect(LogicalDate.tryParse('not-a-date'), isNull);
      expect(LogicalDate.tryParse('2026-12-24T00:00:00Z'), isNull);
      expect(() => LogicalDate.parse('2026-02-30'), throwsFormatException);
    });
  });

  group('LogicalDate rollover and timezone semantics', () {
    test('shifts back one day when local hour is before rolloverHour', () {
      final at259am = DateTime(2026, 1, 1, 2, 59);
      final at300am = DateTime(2026, 1, 1, 3, 0);

      expect(
        LogicalDate.fromLocalWallClock(at259am, rolloverHour: 3).toIsoString(),
        '2025-12-31',
      );
      expect(
        LogicalDate.fromLocalWallClock(at300am, rolloverHour: 3).toIsoString(),
        '2026-01-01',
      );
    });

    test('handles rollover across leap day and month boundary', () {
      expect(
        LogicalDate.fromLocalWallClock(
          DateTime(2024, 3, 1, 1, 30),
          rolloverHour: 3,
        ).toIsoString(),
        '2024-02-29',
      );
      expect(
        LogicalDate.fromLocalWallClock(
          DateTime(2025, 3, 1, 1, 30),
          rolloverHour: 3,
        ).toIsoString(),
        '2025-02-28',
      );
      expect(
        () => LogicalDate.fromLocalWallClock(
          DateTime(2025, 3, 1, 1),
          rolloverHour: 12,
        ),
        throwsRangeError,
      );
    });

    test('fromUtcWithOffset deterministically models cross-timezone travel', () {
      // 2026-12-25T02:30:00Z:
      // - In UTC-8 (Los Angeles): 2026-12-24 18:30 -> 2026-12-24
      // - In UTC+9 (Tokyo):       2026-12-25 11:30 -> 2026-12-25
      final utcInstantMs = DateTime.utc(2026, 12, 25, 2, 30).millisecondsSinceEpoch;

      expect(
        LogicalDate.fromUtcWithOffset(
          utcInstantMs,
          timezoneOffsetMinutes: -8 * 60,
          rolloverHour: 3,
        ).toIsoString(),
        '2026-12-24',
      );
      expect(
        LogicalDate.fromUtcWithOffset(
          utcInstantMs,
          timezoneOffsetMinutes: 9 * 60,
          rolloverHour: 3,
        ).toIsoString(),
        '2026-12-25',
      );

      // Late-night Tokyo arrival at 02:30 local with 3 AM rollover stays on Dec 24.
      final tokyoLateNightMs =
          DateTime.utc(2026, 12, 24, 17, 30).millisecondsSinceEpoch;
      expect(
        LogicalDate.fromUtcWithOffset(
          tokyoLateNightMs,
          timezoneOffsetMinutes: 9 * 60,
          rolloverHour: 3,
        ).toIsoString(),
        '2026-12-24',
      );
    });
  });

  group('LogicalDate arithmetic and comparison', () {
    test('addDays is DST-safe across spring forward and fall back dates', () {
      expect(LogicalDate(2026, 3, 7).addDays(2), LogicalDate(2026, 3, 9));
      expect(LogicalDate(2026, 11, 1).addDays(1), LogicalDate(2026, 11, 2));
      expect(LogicalDate(2026, 3, 7).daysUntil(LogicalDate(2026, 3, 9)), 2);
      expect(LogicalDate(2026, 11, 2).daysUntil(LogicalDate(2026, 11, 1)), -1);
    });

    test('addMonths and addYears clamp month-end and leap-day dates', () {
      expect(LogicalDate(2025, 1, 31).addMonths(1), LogicalDate(2025, 2, 28));
      expect(LogicalDate(2024, 1, 31).addMonths(1), LogicalDate(2024, 2, 29));
      expect(LogicalDate(2025, 3, 31).addMonths(-1), LogicalDate(2025, 2, 28));
      expect(LogicalDate(2024, 2, 29).addYears(1), LogicalDate(2025, 2, 28));
      expect(LogicalDate(2024, 2, 29).addYears(4), LogicalDate(2028, 2, 29));
    });

    test('reports ISO weekday and ordering operators accurately', () {
      expect(LogicalDate(2026, 12, 24).weekday, DateTime.thursday);
      expect(LogicalDate(2026, 1, 1) < LogicalDate(2026, 1, 2), isTrue);
      expect(LogicalDate(2026, 1, 2) >= LogicalDate(2026, 1, 2), isTrue);
      expect(LogicalDate(2026, 2, 1) > LogicalDate(2026, 1, 31), isTrue);
    });
  });
}
