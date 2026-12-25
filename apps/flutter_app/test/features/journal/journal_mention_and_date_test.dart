import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/time/logical_date.dart';
import 'package:lifeos_app/features/journal/domain/journal_date_formatter.dart';
import 'package:lifeos_app/features/journal/domain/journal_mention_parser.dart';
import 'package:lifeos_app/features/journal/domain/journal_models.dart';

void main() {
  group('JournalMentionParser', () {
    test('formats, sanitizes, extracts, and deduplicates canonical mentions', () {
      final goalToken = JournalMentionParser.formatMention(
        type: JournalMentionType.goal,
        label: 'Run [Sub-4]\nMarathon',
        targetId: 'goal-1',
      );
      expect(goalToken, '@[Run (Sub-4) Marathon](goal:goal-1)');

      final msToken = JournalMentionParser.formatMention(
        type: JournalMentionType.milestone,
        label: '   ',
        targetId: 'ms-1',
      );
      expect(msToken, '#[Untitled](milestone:ms-1)');

      final body = 'Checked $goalToken again ($goalToken) and finished $msToken!';
      final mentions = JournalMentionParser.extractMentions(body);
      expect(mentions.length, 3);
      expect(mentions[0].type, JournalMentionType.goal);
      expect(mentions[0].targetId, 'goal-1');
      expect(mentions[2].type, JournalMentionType.milestone);
      expect(mentions[2].targetId, 'ms-1');

      final unique = JournalMentionParser.extractUniqueTargets(body);
      expect(unique.length, 2);
      expect(unique[0], (type: JournalMentionType.goal, targetId: 'goal-1'));
      expect(unique[1], (type: JournalMentionType.milestone, targetId: 'ms-1'));
    });

    test('toPlainDisplayText substitutes live titles and countWords ignores UUIDs and Markdown symbols', () {
      const body = '## Morning Note\n'
          '- Progress on @[Old Goal](goal:01900000-0000-7000-8000-000000000001) '
          'and #[First 10K](milestone:01900000-0000-7000-8000-000000000002)\n'
          '> ---';

      final plain = JournalMentionParser.toPlainDisplayText(
        body,
        goalTitlesById: const {
          '01900000-0000-7000-8000-000000000001': 'Run Marathon',
        },
      );
      expect(plain, contains('@Run Marathon'));
      expect(plain, contains('#First 10K'));
      expect(plain, isNot(contains('01900000')));

      // Words: Morning, Note, Progress, on, @Old, Goal, and, #First, 10K -> 9
      expect(JournalMentionParser.countWords(body), 9);
      expect(JournalMentionParser.countWords('   \n ## > ---  '), 0);
    });

    test('detectActiveTrigger handles @/# boundaries and ignores emails and headings', () {
      expect(
        JournalMentionParser.detectActiveTrigger('@mar', 4),
        const MentionTrigger(
          type: JournalMentionType.goal,
          triggerStart: 0,
          cursorEnd: 4,
          query: 'mar',
        ),
      );
      expect(
        JournalMentionParser.detectActiveTrigger('Working on (#10k', 16),
        const MentionTrigger(
          type: JournalMentionType.milestone,
          triggerStart: 12,
          cursorEnd: 16,
          query: '10k',
        ),
      );

      // Emails and Markdown headings must NOT trigger autocomplete.
      expect(JournalMentionParser.detectActiveTrigger('email owen@example.com', 14), isNull);
      expect(JournalMentionParser.detectActiveTrigger('# Heading', 9), isNull);
      expect(JournalMentionParser.detectActiveTrigger('## Subheading', 13), isNull);
      expect(JournalMentionParser.detectActiveTrigger('double  @a  b', 13), isNull);
      expect(JournalMentionParser.detectActiveTrigger('sentence. @a. b', 15), isNull);
      expect(JournalMentionParser.detectActiveTrigger('done\n@', 6)?.type, JournalMentionType.goal);
    });

    test('rankCandidates prioritizes active prefix, substring, and subtitle matches', () {
      const candidates = <MentionCandidate>[
        MentionCandidate(
          type: JournalMentionType.goal,
          id: 'g-1',
          title: 'Build Marathon Plan',
          subtitle: 'Fitness · Active',
        ),
        MentionCandidate(
          type: JournalMentionType.goal,
          id: 'g-2',
          title: 'Marathon Taper',
          subtitle: 'Fitness · Active',
        ),
        MentionCandidate(
          type: JournalMentionType.goal,
          id: 'g-3',
          title: 'Marathon Done',
          subtitle: 'Fitness · Achieved',
          isCompletedOrArchived: true,
        ),
        MentionCandidate(
          type: JournalMentionType.milestone,
          id: 'm-1',
          title: 'Marathon Shoes',
          subtitle: 'Run',
        ),
      ];

      final ranked = JournalMentionParser.rankCandidates(
        candidates,
        type: JournalMentionType.goal,
        query: 'marathon',
      );
      expect(ranked.map((c) => c.id), ['g-2', 'g-1', 'g-3']);
    });

    test('applyMentionSelection inserts canonical token and handles spacing cleanly', () {
      const candidate = MentionCandidate(
        type: JournalMentionType.goal,
        id: 'goal-run',
        title: 'Run 500 km',
      );
      const trigger = MentionTrigger(
        type: JournalMentionType.goal,
        triggerStart: 7,
        cursorEnd: 11,
        query: 'run',
      );
      final applied = JournalMentionParser.applyMentionSelection(
        text: 'Logged @run today',
        trigger: trigger,
        candidate: candidate,
      );
      expect(applied.text, 'Logged @[Run 500 km](goal:goal-run) today');
      expect(applied.cursorOffset, 'Logged @[Run 500 km](goal:goal-run)'.length);

      final atEnd = JournalMentionParser.applyMentionSelection(
        text: 'Logged @run',
        trigger: trigger,
        candidate: candidate,
      );
      expect(atEnd.text, 'Logged @[Run 500 km](goal:goal-run) ');
      expect(atEnd.cursorOffset, atEnd.text.length);
    });
  });

  group('JournalDateFormatter', () {
    test('formats dates, month headers, and relative day labels accurately', () {
      final today = LogicalDate(2026, 12, 24);
      final birth = LogicalDate(1991, 6, 14);

      expect(JournalDateFormatter.formatFullDate(today), 'Thu, Dec 24, 2026');
      expect(JournalDateFormatter.formatMonthYear(2026, 12), 'December 2026');
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today, today: today, birthDate: birth),
        'Today',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today.addDays(-1), today: today),
        'Yesterday',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today.addDays(1), today: today),
        'Tomorrow',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: birth, today: today, birthDate: birth),
        'Birth Day',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today.addDays(-5), today: today),
        '5 days ago',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today.addDays(3), today: today),
        'In 3 days',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today.addYears(-2), today: today),
        '2 years ago',
      );
      expect(
        JournalDateFormatter.formatRelativeDayLabel(date: today.addYears(2), today: today),
        'In 2 years',
      );
    });

    test('handles leap-day birthdays and On This Day fallback suffixes', () {
      final leapBirth = LogicalDate(2000, 2, 29);

      expect(JournalDateFormatter.isBirthday(LogicalDate(2024, 2, 29), leapBirth), isTrue);
      expect(JournalDateFormatter.isBirthday(LogicalDate(2026, 2, 28), leapBirth), isTrue);
      expect(JournalDateFormatter.isBirthday(LogicalDate(2024, 2, 28), leapBirth), isFalse);
      expect(JournalDateFormatter.isBirthday(LogicalDate(1999, 2, 28), leapBirth), isFalse);

      expect(
        JournalDateFormatter.monthDaySuffixesForOnThisDay(LogicalDate(2026, 2, 28)),
        ['02-28', '02-29'],
      );
      expect(
        JournalDateFormatter.monthDaySuffixesForOnThisDay(LogicalDate(2024, 2, 28)),
        ['02-28'],
      );
      expect(
        JournalDateFormatter.monthDaySuffixesForOnThisDay(LogicalDate(2026, 12, 24)),
        ['12-24'],
      );
    });
  });
}
