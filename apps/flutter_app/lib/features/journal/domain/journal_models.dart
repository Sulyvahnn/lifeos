import 'package:meta/meta.dart';

/// Supported inline mention targets inside Daily Journal Markdown.
enum JournalMentionType {
  goal(dbValue: 'goal', sigil: '@'),
  milestone(dbValue: 'milestone', sigil: '#');

  const JournalMentionType({
    required this.dbValue,
    required this.sigil,
  });

  final String dbValue;
  final String sigil;

  static JournalMentionType? fromDb(String raw) {
    return switch (raw) {
      'goal' => JournalMentionType.goal,
      'milestone' => JournalMentionType.milestone,
      _ => null,
    };
  }
}

/// A parsed canonical inline mention (`@[Label](goal:<id>)` or
/// `#[Label](milestone:<id>)`) found inside journal prose.
@immutable
class JournalMention {
  const JournalMention({
    required this.type,
    required this.targetId,
    required this.label,
    required this.start,
    required this.end,
  });

  final JournalMentionType type;
  final String targetId;
  final String label;
  final int start;
  final int end;

  String get dedupKey => '${type.dbValue}:$targetId';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is JournalMention &&
            other.type == type &&
            other.targetId == targetId &&
            other.label == label &&
            other.start == start &&
            other.end == end;
  }

  @override
  int get hashCode => Object.hash(type, targetId, label, start, end);
}

/// Active `@` or `#` autocomplete trigger detected at the text cursor.
@immutable
class MentionTrigger {
  const MentionTrigger({
    required this.type,
    required this.triggerStart,
    required this.cursorEnd,
    required this.query,
  });

  final JournalMentionType type;
  final int triggerStart;
  final int cursorEnd;
  final String query;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MentionTrigger &&
            other.type == type &&
            other.triggerStart == triggerStart &&
            other.cursorEnd == cursorEnd &&
            other.query == query;
  }

  @override
  int get hashCode => Object.hash(type, triggerStart, cursorEnd, query);
}

/// Searchable Atlas Goal or Milestone offered in the mention autocomplete tray.
@immutable
class MentionCandidate {
  const MentionCandidate({
    required this.type,
    required this.id,
    required this.title,
    this.subtitle,
    this.parentGoalId,
    this.isCompletedOrArchived = false,
  });

  final JournalMentionType type;
  final String id;
  final String title;
  final String? subtitle;
  final String? parentGoalId;
  final bool isCompletedOrArchived;
}

/// Live lookup index resolving mention candidates and current titles.
@immutable
class JournalMentionContext {
  const JournalMentionContext({
    required this.candidates,
    required this.goalTitlesById,
    required this.milestoneTitlesById,
    required this.milestoneToGoalId,
  });

  static const JournalMentionContext empty = JournalMentionContext(
    candidates: <MentionCandidate>[],
    goalTitlesById: <String, String>{},
    milestoneTitlesById: <String, String>{},
    milestoneToGoalId: <String, String>{},
  );

  final List<MentionCandidate> candidates;
  final Map<String, String> goalTitlesById;
  final Map<String, String> milestoneTitlesById;
  final Map<String, String> milestoneToGoalId;

  String resolveTitle(JournalMention mention) {
    return switch (mention.type) {
      JournalMentionType.goal => goalTitlesById[mention.targetId] ?? mention.label,
      JournalMentionType.milestone =>
        milestoneTitlesById[mention.targetId] ?? mention.label,
    };
  }

  String? resolveGoalId(JournalMention mention) {
    return switch (mention.type) {
      JournalMentionType.goal => mention.targetId,
      JournalMentionType.milestone => milestoneToGoalId[mention.targetId],
    };
  }
}

/// Single historical item rendered inside the collapsible "On This Day" card.
@immutable
class OnThisDayEntry {
  const OnThisDayEntry({
    required this.logicalDate,
    required this.year,
    required this.yearsAgo,
    required this.kind,
    required this.sourceId,
    required this.badgeLabel,
    required this.title,
    required this.preview,
    this.isPrivate = false,
    this.isEncrypted = false,
    this.isLeapDayFallback = false,
  });

  final String logicalDate;
  final int year;
  final int yearsAgo;
  final String kind; // 'journal' | 'log_node' | 'milestone'
  final String sourceId;
  final String badgeLabel;
  final String title;
  final String preview;
  final bool isPrivate;
  final bool isEncrypted;
  final bool isLeapDayFallback;
}

/// Year-bucketed "On This Day" echo memories ordered newest historical year first.
@immutable
class OnThisDayYearGroup {
  const OnThisDayYearGroup({
    required this.year,
    required this.yearsAgo,
    this.ageLabel,
    required this.entries,
  });

  final int year;
  final int yearsAgo;
  final String? ageLabel;
  final List<OnThisDayEntry> entries;
}
