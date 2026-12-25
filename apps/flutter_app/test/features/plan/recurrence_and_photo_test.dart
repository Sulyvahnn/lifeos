import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/notifications/notification_models.dart';
import 'package:lifeos_app/core/photos/photo_link_provider.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/plan/domain/recurrence_engine.dart';

void main() {
  group('RecurrenceRule', () {
    test('parses, canonicalizes, and formats labels', () {
      final daily = RecurrenceRule.tryParse('rrule:FREQ=DAILY;INTERVAL=1');
      expect(daily, isNotNull);
      expect(daily!.toRruleString(), 'FREQ=DAILY');
      expect(daily.formatHumanLabel(), 'Daily');

      final weekdays =
          RecurrenceRule.tryParse('FREQ=WEEKLY;BYDAY=FR,MO,WE,TU,TH');
      expect(weekdays, isNotNull);
      expect(weekdays!.toRruleString(), 'FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR');
      expect(weekdays.formatHumanLabel(), 'Weekdays');

      final biweekly = RecurrenceRule.tryParse('FREQ=WEEKLY;INTERVAL=2;BYDAY=TH,MO');
      expect(biweekly!.toRruleString(), 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,TH');
      expect(biweekly.formatHumanLabel(), 'Every 2 weeks · Mon, Thu');

      final monthly = RecurrenceRule.tryParse('FREQ=MONTHLY;BYMONTHDAY=31');
      expect(monthly!.toRruleString(), 'FREQ=MONTHLY;BYMONTHDAY=31');
      expect(monthly.formatHumanLabel(), 'Monthly · Day 31');

      expect(RecurrenceRule.tryParse(''), isNull);
      expect(RecurrenceRule.tryParse('FREQ=YEARLY'), isNull);
      expect(RecurrenceRule.tryParse('FREQ=WEEKLY;BYDAY=XX'), isNull);
      expect(RecurrenceRule.tryParse('FREQ=MONTHLY;BYMONTHDAY=32'), isNull);
    });

    test('computes drift-free nextOccurrence across weeks and leap years', () {
      final daily = RecurrenceRule(frequency: RecurrenceFrequency.daily, interval: 3);
      expect(
        daily.nextOccurrence(LogicalDate(2026, 12, 24)).toIsoString(),
        '2026-12-27',
      );

      // Thu 2026-12-24 -> Sat 2026-12-26 -> Tue 2026-12-29
      final mwf = RecurrenceRule.tryParse('FREQ=WEEKLY;BYDAY=TU,TH,SA')!;
      expect(
        mwf.nextOccurrence(LogicalDate(2026, 12, 24)).toIsoString(),
        '2026-12-26',
      );
      expect(
        mwf.nextOccurrence(LogicalDate(2026, 12, 26)).toIsoString(),
        '2026-12-29',
      );

      // Monthly day 31 clamps cleanly to Feb 28 (non-leap) and Feb 29 (leap), then returns to Mar 31.
      final monthly31 = RecurrenceRule(
        frequency: RecurrenceFrequency.monthly,
        byMonthDay: 31,
      );
      final feb2026 = monthly31.nextOccurrence(LogicalDate(2026, 1, 31));
      expect(feb2026.toIsoString(), '2026-02-28');
      expect(monthly31.nextOccurrence(feb2026).toIsoString(), '2026-03-31');

      final feb2024 = monthly31.nextOccurrence(LogicalDate(2024, 1, 31));
      expect(feb2024.toIsoString(), '2024-02-29');
      expect(monthly31.nextOccurrence(feb2024).toIsoString(), '2024-03-31');
    });
  });

  group('Google Photos date link templates', () {
    final sample = LogicalDate(2026, 12, 5);

    test('formats all supported templates and encodes URLs', () {
      expect(
        buildGooglePhotosSearchUri(sample, template: 'YYYY-MM-DD').toString(),
        'https://photos.google.com/search/2026-12-05',
      );
      expect(
        buildGooglePhotosSearchUri(sample, template: 'MMMM D, YYYY').toString(),
        'https://photos.google.com/search/December%205%2C%202026',
      );
      expect(
        buildGooglePhotosSearchUri(sample, template: 'MMM D, YYYY').toString(),
        'https://photos.google.com/search/Dec%205%2C%202026',
      );
      expect(
        buildGooglePhotosSearchUri(sample, template: 'YYYY/MM/DD').toString(),
        'https://photos.google.com/search/2026%2F12%2F05',
      );
    });
  });

  group('Notification models', () {
    test('DailyRhythmConfig round-trips and clamps invalid values', () {
      const config = DailyRhythmConfig(
        morningEnabled: true,
        morningHour: 7,
        morningMinute: 45,
        eveningEnabled: true,
        eveningHour: 22,
        eveningMinute: 15,
      );
      final parsed = DailyRhythmConfig.tryParseJson(config.toJsonString());
      expect(parsed, config);

      final clamped = DailyRhythmConfig.tryParseJson(
        '{"morningEnabled":true,"morningHour":99,"morningMinute":-5}',
      );
      expect(clamped.morningEnabled, isTrue);
      expect(clamped.morningHour, 23);
      expect(clamped.morningMinute, 0);
      expect(DailyRhythmConfig.tryParseJson('not-json'), const DailyRhythmConfig());
    });

    test('computeNextDailyRhythmFireUtc rolls past times to tomorrow', () {
      final now = DateTime(2026, 12, 24, 10, 0);
      final laterToday = computeNextDailyRhythmFireUtc(
        nowLocal: now,
        hour: 21,
        minute: 0,
      );
      expect(
        DateTime.fromMillisecondsSinceEpoch(laterToday).toLocal(),
        DateTime(2026, 12, 24, 21, 0),
      );

      final tomorrow = computeNextDailyRhythmFireUtc(
        nowLocal: now,
        hour: 8,
        minute: 30,
      );
      expect(
        DateTime.fromMillisecondsSinceEpoch(tomorrow).toLocal(),
        DateTime(2026, 12, 25, 8, 30),
      );
    });

    test('stableAlarmIntId and computeAppointmentReminderSpecs are deterministic', () {
      final idA = stableAlarmIntId('state-1');
      final idB = stableAlarmIntId('state-1');
      expect(idA, idB);
      expect(idA, greaterThan(0));
      expect(idA, lessThanOrEqualTo(0x7FFFFFFF));

      final base = DateTime.utc(2026, 12, 27, 15, 0).millisecondsSinceEpoch;
      final specs = computeAppointmentReminderSpecs(
        occurredAtUtc: base,
        offsetsMinutes: const [-15, -60, -15, 10],
      );
      expect(specs.length, 2);
      expect(specs[0].occurrenceKey, 'offset:-60');
      expect(specs[0].fireAtUtc, base - 60 * Duration.millisecondsPerMinute);
      expect(specs[1].occurrenceKey, 'offset:-15');
      expect(specs[1].fireAtUtc, base - 15 * Duration.millisecondsPerMinute);
    });
  });
}
