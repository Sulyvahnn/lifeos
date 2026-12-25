import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../domain/journal_models.dart';

/// Quiet collapsible "On This Day" memory echo card listing prior-year journal
/// pages, logs, and completed milestones sharing the viewed month/day.
class OnThisDayCard extends StatefulWidget {
  const OnThisDayCard({
    super.key,
    required this.groups,
    required this.onSelectDate,
  });

  final List<OnThisDayYearGroup> groups;
  final ValueChanged<String> onSelectDate;

  @override
  State<OnThisDayCard> createState() => _OnThisDayCardState();
}

class _OnThisDayCardState extends State<OnThisDayCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final totalMemories = widget.groups.fold<int>(
      0,
      (sum, group) => sum + group.entries.length,
    );

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(tokens.radiusSm),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
              child: Row(
                children: [
                  Icon(
                    Icons.history_edu_outlined,
                    size: 18,
                    color: tokens.inkSecondary,
                  ),
                  SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: Text('On This Day', style: tokens.sectionTitle),
                  ),
                  AtlasBadge(
                    label: totalMemories == 1
                        ? '1 memory'
                        : '$totalMemories memories',
                    muted: true,
                  ),
                  SizedBox(width: tokens.spaceXs),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: tokens.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            SizedBox(height: tokens.spaceSm),
            for (var g = 0; g < widget.groups.length; g++) ...[
              _buildYearGroup(tokens, widget.groups[g]),
              if (g != widget.groups.length - 1)
                SizedBox(height: tokens.spaceMd),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildYearGroup(LifeOsTokens tokens, OnThisDayYearGroup group) {
    final agoText = group.yearsAgo == 1
        ? '1 year ago'
        : '${group.yearsAgo} years ago';
    final headerParts = <String>[
      '${group.year}',
      agoText,
      ?group.ageLabel,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: tokens.spaceXs),
          child: Text(headerParts.join(' · '), style: tokens.label),
        ),
        for (var i = 0; i < group.entries.length; i++) ...[
          _OnThisDayEntryTile(
            entry: group.entries[i],
            onTap: () => widget.onSelectDate(group.entries[i].logicalDate),
          ),
          if (i != group.entries.length - 1) SizedBox(height: tokens.spaceXs),
        ],
      ],
    );
  }
}

class _OnThisDayEntryTile extends StatelessWidget {
  const _OnThisDayEntryTile({
    required this.entry,
    required this.onTap,
  });

  final OnThisDayEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return PaperCard(
      padding: EdgeInsets.all(tokens.spaceMd),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AtlasBadge(label: entry.badgeLabel),
              if (entry.isLeapDayFallback)
                const AtlasBadge(label: 'Feb 29', muted: true),
              if (entry.isPrivate)
                const AtlasBadge(
                  label: 'Private',
                  icon: Icons.lock_outline,
                  muted: true,
                ),
              Text(entry.logicalDate, style: tokens.mono),
            ],
          ),
          if (entry.kind != 'journal') ...[
            SizedBox(height: tokens.spaceXs),
            Text(entry.title, style: tokens.cardTitle),
          ],
          if (entry.preview.isNotEmpty) ...[
            SizedBox(height: tokens.spaceXs),
            Text(
              entry.preview,
              style: tokens.bodySecondary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
