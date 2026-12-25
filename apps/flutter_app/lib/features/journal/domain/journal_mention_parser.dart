import 'journal_models.dart';

/// Pure-Dart parser, formatter, autocomplete detector, and word counter for
/// canonical inline Journal mentions (`@[Label](goal:<id>)` and
/// `#[Label](milestone:<id>)`).
abstract final class JournalMentionParser {
  static final RegExp mentionPattern = RegExp(
    r'@\[([^\[\]]+)\]\(goal:([A-Za-z0-9_-]+)\)|#\[([^\[\]]+)\]\(milestone:([A-Za-z0-9_-]+)\)',
  );

  static final RegExp _wordCharPattern = RegExp(r'[A-Za-z0-9_]');
  static final RegExp _alnumUnicodePattern =
      RegExp(r'[\p{L}\p{N}]', unicode: true);
  static final RegExp _trailingNoSpacePattern = RegExp(r'^[\s.,;:!?)\]]');
  static final RegExp _abortTriggerPattern =
      RegExp(r'[\r\n\[\]()|{};!?]');
  static final RegExp _whitespacePattern = RegExp(r'\s+');

  /// Formats a canonical inline mention token, stripping characters that would
  /// break bracket/paren parsing.
  static String formatMention({
    required JournalMentionType type,
    required String label,
    required String targetId,
  }) {
    final sanitizedLabel = label
        .replaceAll(RegExp(r'[\r\n\t]+'), ' ')
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .trim();
    final effectiveLabel = sanitizedLabel.isEmpty ? 'Untitled' : sanitizedLabel;
    return '${type.sigil}[$effectiveLabel](${type.dbValue}:$targetId)';
  }

  /// Extracts every canonical inline mention in source order.
  static List<JournalMention> extractMentions(String bodyMd) {
    final mentions = <JournalMention>[];
    for (final match in mentionPattern.allMatches(bodyMd)) {
      final goalLabel = match.group(1);
      final goalId = match.group(2);
      if (goalLabel != null && goalId != null) {
        mentions.add(
          JournalMention(
            type: JournalMentionType.goal,
            targetId: goalId,
            label: goalLabel,
            start: match.start,
            end: match.end,
          ),
        );
        continue;
      }
      final msLabel = match.group(3);
      final msId = match.group(4);
      if (msLabel != null && msId != null) {
        mentions.add(
          JournalMention(
            type: JournalMentionType.milestone,
            targetId: msId,
            label: msLabel,
            start: match.start,
            end: match.end,
          ),
        );
      }
    }
    return mentions;
  }

  /// Returns unique `(type, targetId)` mention targets preserving first-seen order.
  static List<({JournalMentionType type, String targetId})>
      extractUniqueTargets(String bodyMd) {
    final seen = <String>{};
    final result = <({JournalMentionType type, String targetId})>[];
    for (final mention in extractMentions(bodyMd)) {
      if (seen.add(mention.dedupKey)) {
        result.add((type: mention.type, targetId: mention.targetId));
      }
    }
    return result;
  }

  /// Converts canonical mention tokens into human-readable `@Title` / `#Title`
  /// text, optionally substituting live titles from Atlas lookup maps.
  static String toPlainDisplayText(
    String bodyMd, {
    Map<String, String>? goalTitlesById,
    Map<String, String>? milestoneTitlesById,
  }) {
    if (bodyMd.isEmpty) {
      return '';
    }
    return bodyMd.replaceAllMapped(mentionPattern, (match) {
      final goalLabel = match.group(1);
      final goalId = match.group(2);
      if (goalLabel != null && goalId != null) {
        final resolved = goalTitlesById?[goalId];
        return '@${resolved ?? goalLabel}';
      }
      final msLabel = match.group(3);
      final msId = match.group(4);
      if (msLabel != null && msId != null) {
        final resolved = milestoneTitlesById?[msId];
        return '#${resolved ?? msLabel}';
      }
      return match.group(0) ?? '';
    });
  }

  /// Counts real prose words after expanding mentions to display labels and
  /// ignoring pure Markdown punctuation tokens (`#`, `##`, `>`, `-`, `---`).
  static int countWords(String bodyMd) {
    final plain = toPlainDisplayText(bodyMd).trim();
    if (plain.isEmpty) {
      return 0;
    }
    var count = 0;
    for (final token in plain.split(_whitespacePattern)) {
      if (token.isNotEmpty && _alnumUnicodePattern.hasMatch(token)) {
        count += 1;
      }
    }
    return count;
  }

  /// Detects an active `@` or `#` autocomplete trigger ending at [cursorOffset].
  ///
  /// Ignores emails (`owen@example.com`), Markdown headings (`# Heading`,
  /// `## Subheading`), double spaces, and tokens beyond 48 chars.
  static MentionTrigger? detectActiveTrigger(String text, int cursorOffset) {
    if (text.isEmpty || cursorOffset <= 0 || cursorOffset > text.length) {
      return null;
    }
    final minStart = cursorOffset > 48 ? cursorOffset - 48 : 0;
    for (var i = cursorOffset - 1; i >= minStart; i--) {
      final ch = text[i];
      if (_abortTriggerPattern.hasMatch(ch)) {
        return null;
      }
      if (ch == '@' || ch == '#') {
        if (i > 0) {
          final prev = text[i - 1];
          // Must not follow word characters (emails) or repeated sigils (##).
          if (_wordCharPattern.hasMatch(prev) || prev == '@' || prev == '#') {
            return null;
          }
          // Must follow whitespace or opening quote/paren.
          final validBoundary = prev == ' ' ||
              prev == '\t' ||
              prev == '\n' ||
              prev == '\r' ||
              prev == '(' ||
              prev == '"' ||
              prev == "'" ||
              prev == '\u201C' ||
              prev == '\u2018';
          if (!validBoundary) {
            return null;
          }
        }
        final query = text.substring(i + 1, cursorOffset);
        if (query.startsWith(' ') || query.startsWith('\t')) {
          return null;
        }
        if (query.contains('  ') || query.contains('. ')) {
          return null;
        }
        return MentionTrigger(
          type: ch == '@'
              ? JournalMentionType.goal
              : JournalMentionType.milestone,
          triggerStart: i,
          cursorEnd: cursorOffset,
          query: query,
        );
      }
    }
    return null;
  }

  /// Replaces [trigger] in [text] with the canonical mention syntax for
  /// [candidate] and returns the updated text and caret offset.
  static ({String text, int cursorOffset}) applyMentionSelection({
    required String text,
    required MentionTrigger trigger,
    required MentionCandidate candidate,
  }) {
    final token = formatMention(
      type: candidate.type,
      label: candidate.title,
      targetId: candidate.id,
    );
    final before = text.substring(0, trigger.triggerStart);
    final after = text.substring(trigger.cursorEnd);
    final needsTrailingSpace =
        after.isEmpty || !_trailingNoSpacePattern.hasMatch(after);
    final inserted = needsTrailingSpace ? '$token ' : token;
    return (
      text: '$before$inserted$after',
      cursorOffset: before.length + inserted.length,
    );
  }

  /// Filters and ranks mention candidates matching [type] and [query].
  static List<MentionCandidate> rankCandidates(
    List<MentionCandidate> all, {
    required JournalMentionType type,
    required String query,
    int limit = 6,
  }) {
    if (limit <= 0) {
      return const <MentionCandidate>[];
    }
    final normalizedQuery = query.trim().toLowerCase();
    final scored = <({int score, MentionCandidate candidate})>[];

    for (final candidate in all) {
      if (candidate.type != type) {
        continue;
      }
      final titleLower = candidate.title.toLowerCase();
      final subtitleLower = (candidate.subtitle ?? '').toLowerCase();

      int? matchRank;
      if (normalizedQuery.isEmpty) {
        matchRank = 0;
      } else if (titleLower.startsWith(normalizedQuery)) {
        matchRank = 0;
      } else if (titleLower.contains(normalizedQuery)) {
        matchRank = 1;
      } else if (subtitleLower.contains(normalizedQuery)) {
        matchRank = 2;
      }

      if (matchRank != null) {
        final activePenalty = candidate.isCompletedOrArchived ? 10 : 0;
        scored.add((score: matchRank + activePenalty, candidate: candidate));
      }
    }

    scored.sort((a, b) {
      final scoreCmp = a.score.compareTo(b.score);
      if (scoreCmp != 0) {
        return scoreCmp;
      }
      return a.candidate.title
          .toLowerCase()
          .compareTo(b.candidate.title.toLowerCase());
    });

    return scored.take(limit).map((e) => e.candidate).toList(growable: false);
  }
}
