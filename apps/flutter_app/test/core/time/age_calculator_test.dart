import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/time/age_calculator.dart';
import 'package:lifeos_app/core/time/logical_date.dart';

void main() {
  group('AgeCalculator', () {
    test('handles birth day, exact birthday, and pre-birth dates', () {
      final birth = LogicalDate(2000, 5, 10);

      final onBirth = AgeCalculator.calculate(
        birthDate: birth,
        targetDate: birth,
      );
      expect(onBirth.years, 0);
      expect(onBirth.months, 0);
      expect(onBirth.days, 0);
      expect(onBirth.totalDays, 0);
      expect(onBirth.isBeforeBirth, isFalse);
      expect(onBirth.formatShort(), 'Age 0y 0m 0d');

      final tenthBirthday = AgeCalculator.calculate(
        birthDate: birth,
        targetDate: LogicalDate(2010, 5, 10),
      );
      expect(tenthBirthday.formatShort(), 'Age 10y 0m 0d');
      expect(tenthBirthday.totalDays, 3652);

      final beforeBirth = AgeCalculator.calculate(
        birthDate: birth,
        targetDate: LogicalDate(2000, 5, 1),
      );
      expect(beforeBirth.isBeforeBirth, isTrue);
      expect(beforeBirth.totalDays, -9);
      expect(beforeBirth.formatShort(), '9d before birth');
    });

    test('handles leap-year birthdate 2000-02-29 cleanly', () {
      final birth = LogicalDate(2000, 2, 29);

      expect(
        AgeCalculator.calculate(
          birthDate: birth,
          targetDate: LogicalDate(2001, 2, 28),
        ).formatShort(),
        'Age 1y 0m 0d',
      );
      expect(
        AgeCalculator.calculate(
          birthDate: birth,
          targetDate: LogicalDate(2001, 3, 1),
        ).formatShort(),
        'Age 1y 0m 1d',
      );
      expect(
        AgeCalculator.calculate(
          birthDate: birth,
          targetDate: LogicalDate(2004, 2, 29),
        ).formatShort(),
        'Age 4y 0m 0d',
      );
    });

    test('is strictly monotonic across 1461 days for a Jan 31 birthdate', () {
      final birth = LogicalDate(2023, 1, 31);
      LifeAge? previous;

      for (var offset = 0; offset < 1461; offset++) {
        final target = birth.addDays(offset);
        final current = AgeCalculator.calculate(
          birthDate: birth,
          targetDate: target,
        );

        expect(current.days, greaterThanOrEqualTo(0));
        expect(current.months, inInclusiveRange(0, 11));
        expect(current.totalDays, offset);

        if (previous != null) {
          final currentKey =
              (current.years * 10000) + (current.months * 100) + current.days;
          final previousKey =
              (previous.years * 10000) + (previous.months * 100) + previous.days;
          expect(
            currentKey,
            greaterThan(previousKey),
            reason: 'Age did not advance on ${target.toIsoString()}',
          );
        }

        previous = current;
      }
    });
  });
}
