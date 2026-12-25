import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lifeos_tokens.dart';
import '../../domain/journal_mention_parser.dart';
import '../../domain/journal_models.dart';

/// Lightweight warm-paper Markdown renderer with clickable inline `@goal` and
/// `#milestone` mention chips backed exclusively by [LifeOsTokens].
class JournalMarkdownView extends StatelessWidget {
  const JournalMarkdownView({
    super.key,
    required this.bodyMd,
    required this.mentionContext,
    required this.onMentionTap,
  });

  final String bodyMd;
  final JournalMentionContext mentionContext;
  final void Function(JournalMention mention) onMentionTap;

  static final RegExp _orderedListPattern = RegExp(r'^(\d+)\.\s+(.*)$');
  static final RegExp _dividerPattern = RegExp(r'^(-{3,}|\*{3,}|_{3,})$');
  static final RegExp _inlinePattern = RegExp(
    r'@\[([^\[\]]+)\]\(goal:([A-Za-z0-9_-]+)\)|'
    r'#\[([^\[\]]+)\]\(milestone:([A-Za-z0-9_-]+)\)|'
    r'\*\*(.+?)\*\*|'
    r'`([^`]+)`|'
    r'\*([^*\n]+?)\*',
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final lines = bodyMd.replaceAll('\r\n', '\n').split('\n');
    final blocks = <Widget>[];
    final paragraphLines = <String>[];

    void flushParagraph() {
      if (paragraphLines.isEmpty) {
        return;
      }
      final joined = paragraphLines.join('\n');
      paragraphLines.clear();
      blocks.add(
        _buildRichLine(
          context: context,
          tokens: tokens,
          text: joined,
          baseStyle: tokens.body,
        ),
      );
    }

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        flushParagraph();
        continue;
      }

      if (_dividerPattern.hasMatch(trimmed)) {
        flushParagraph();
        blocks.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
            child: Divider(
              color: tokens.hairline,
              thickness: tokens.borderWidth,
              height: tokens.borderWidth,
            ),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('### ')) {
        flushParagraph();
        blocks.add(
          _buildRichLine(
            context: context,
            tokens: tokens,
            text: trimmed.substring(4),
            baseStyle: tokens.cardTitle,
          ),
        );
        continue;
      }
      if (trimmed.startsWith('## ')) {
        flushParagraph();
        blocks.add(
          _buildRichLine(
            context: context,
            tokens: tokens,
            text: trimmed.substring(3),
            baseStyle: tokens.sectionTitle,
          ),
        );
        continue;
      }
      if (trimmed.startsWith('# ')) {
        flushParagraph();
        blocks.add(
          _buildRichLine(
            context: context,
            tokens: tokens,
            text: trimmed.substring(2),
            baseStyle: tokens.displayTitle.copyWith(fontSize: 22),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('> ')) {
        flushParagraph();
        blocks.add(
          Container(
            padding: EdgeInsets.only(
              left: tokens.spaceMd,
              top: tokens.spaceXs / 2,
              bottom: tokens.spaceXs / 2,
            ),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: tokens.hairline,
                  width: tokens.borderWidth * 3,
                ),
              ),
            ),
            child: _buildRichLine(
              context: context,
              tokens: tokens,
              text: trimmed.substring(2),
              baseStyle: tokens.bodySecondary.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('- ') ||
          trimmed.startsWith('* ') ||
          trimmed.startsWith('• ')) {
        flushParagraph();
        blocks.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: tokens.spaceXs,
                  right: tokens.spaceSm,
                ),
                child: Text('•', style: tokens.bodySecondary),
              ),
              Expanded(
                child: _buildRichLine(
                  context: context,
                  tokens: tokens,
                  text: trimmed.substring(2),
                  baseStyle: tokens.body,
                ),
              ),
            ],
          ),
        );
        continue;
      }

      final orderedMatch = _orderedListPattern.firstMatch(trimmed);
      if (orderedMatch != null) {
        flushParagraph();
        blocks.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: tokens.spaceXs,
                  right: tokens.spaceSm,
                ),
                child: Text(
                  '${orderedMatch.group(1)}.',
                  style: tokens.bodySecondary,
                ),
              ),
              Expanded(
                child: _buildRichLine(
                  context: context,
                  tokens: tokens,
                  text: orderedMatch.group(2) ?? '',
                  baseStyle: tokens.body,
                ),
              ),
            ],
          ),
        );
        continue;
      }

      paragraphLines.add(line);
    }
    flushParagraph();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          blocks[i],
          if (i != blocks.length - 1) SizedBox(height: tokens.spaceSm),
        ],
      ],
    );
  }

  Widget _buildRichLine({
    required BuildContext context,
    required LifeOsTokens tokens,
    required String text,
    required TextStyle baseStyle,
  }) {
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in _inlinePattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, match.start),
            style: baseStyle,
          ),
        );
      }

      final goalLabel = match.group(1);
      final goalId = match.group(2);
      final msLabel = match.group(3);
      final msId = match.group(4);
      final boldText = match.group(5);
      final codeText = match.group(6);
      final italicText = match.group(7);

      if (goalLabel != null && goalId != null) {
        final mention = JournalMention(
          type: JournalMentionType.goal,
          targetId: goalId,
          label: goalLabel,
          start: match.start,
          end: match.end,
        );
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _InlineMentionChip(
              mention: mention,
              displayLabel: mentionContext.resolveTitle(mention),
              onTap: () => onMentionTap(mention),
            ),
          ),
        );
      } else if (msLabel != null && msId != null) {
        final mention = JournalMention(
          type: JournalMentionType.milestone,
          targetId: msId,
          label: msLabel,
          start: match.start,
          end: match.end,
        );
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _InlineMentionChip(
              mention: mention,
              displayLabel: mentionContext.resolveTitle(mention),
              onTap: () => onMentionTap(mention),
            ),
          ),
        );
      } else if (boldText != null) {
        spans.add(
          TextSpan(
            text: JournalMentionParser.toPlainDisplayText(
              boldText,
              goalTitlesById: mentionContext.goalTitlesById,
              milestoneTitlesById: mentionContext.milestoneTitlesById,
            ),
            style: baseStyle.copyWith(fontWeight: FontWeight.w600),
          ),
        );
      } else if (codeText != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceXs,
                vertical: tokens.spaceXs / 4,
              ),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                border: Border.all(
                  color: tokens.hairline,
                  width: tokens.borderWidth,
                ),
              ),
              child: Text(codeText, style: tokens.mono),
            ),
          ),
        );
      } else if (italicText != null) {
        spans.add(
          TextSpan(
            text: JournalMentionParser.toPlainDisplayText(
              italicText,
              goalTitlesById: mentionContext.goalTitlesById,
              milestoneTitlesById: mentionContext.milestoneTitlesById,
            ),
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }

      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(cursor),
          style: baseStyle,
        ),
      );
    }

    return Text.rich(TextSpan(children: spans, style: baseStyle));
  }
}

class _InlineMentionChip extends StatelessWidget {
  const _InlineMentionChip({
    required this.mention,
    required this.displayLabel,
    required this.onTap,
  });

  final JournalMention mention;
  final String displayLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isGoal = mention.type == JournalMentionType.goal;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs / 2),
      child: Material(
        color: isGoal ? tokens.accentSoft : tokens.surfaceSubtle,
        shape: StadiumBorder(
          side: BorderSide(
            color: isGoal ? tokens.accent : tokens.hairline,
            width: tokens.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceSm,
              vertical: tokens.spaceXs / 2,
            ),
            child: Text(
              '${mention.type.sigil}$displayLabel',
              style: tokens.caption.copyWith(
                color: isGoal ? tokens.accent : tokens.inkPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
