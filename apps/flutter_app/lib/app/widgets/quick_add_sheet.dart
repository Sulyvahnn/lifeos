import 'package:material_ui/material_ui.dart';

import '../../core/theme/lifeos_tokens.dart';
import 'paper_card.dart';

@immutable
class _QuickAddOption {
  const _QuickAddOption({
    required this.label,
    required this.subtitle,
    required this.phaseNote,
    required this.icon,
  });

  final String label;
  final String subtitle;
  final String phaseNote;
  final IconData icon;
}

const List<_QuickAddOption> _quickAddOptions = <_QuickAddOption>[
  _QuickAddOption(
    label: 'Sleep',
    subtitle: 'Duration, quality, bedtime & wake time',
    phaseNote: 'Sleep logging arrives in Phase 1.3.',
    icon: Icons.bedtime_outlined,
  ),
  _QuickAddOption(
    label: 'Workout',
    subtitle: 'Session & repeatable exercise rows',
    phaseNote: 'Workout logging arrives in Phase 1.3.',
    icon: Icons.fitness_center_outlined,
  ),
  _QuickAddOption(
    label: 'Appointment',
    subtitle: 'Future-dated log node with reminders',
    phaseNote: 'Appointments & exact alarms arrive in Phase 1.3–1.5.',
    icon: Icons.event_outlined,
  ),
  _QuickAddOption(
    label: 'Life Event',
    subtitle: 'Significant moment for the timeline',
    phaseNote: 'Life Event logging arrives in Phase 1.3.',
    icon: Icons.auto_awesome_outlined,
  ),
  _QuickAddOption(
    label: 'Task',
    subtitle: 'Inbox, scheduled, due & recurrence',
    phaseNote: 'Task capture arrives in Phase 1.5.',
    icon: Icons.check_circle_outline,
  ),
  _QuickAddOption(
    label: 'Journal Snippet',
    subtitle: 'Append Markdown with @goal mentions',
    phaseNote: 'Journal editing arrives in Phase 1.4.',
    icon: Icons.edit_note_outlined,
  ),
];

/// Persistent 2-tap Quick-Add paper sheet triggered by the global FAB.
class QuickAddSheet extends StatelessWidget {
  const QuickAddSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const QuickAddSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: tokens.space2xl,
              height: tokens.spaceXs,
              decoration: BoxDecoration(
                color: tokens.hairline,
                borderRadius: BorderRadius.circular(tokens.radiusPill),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceLg),
          Text('Quick Add', style: tokens.sectionTitle),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Starter Log Nodes, tasks, and journal snippets.',
            style: tokens.bodySecondary,
          ),
          SizedBox(height: tokens.spaceLg),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _quickAddOptions.length; i++) ...[
                    _QuickAddTile(option: _quickAddOptions[i]),
                    if (i != _quickAddOptions.length - 1)
                      SizedBox(height: tokens.spaceSm),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({required this.option});

  final _QuickAddOption option;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return PaperCard(
      subtle: true,
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceMd,
      ),
      onTap: () {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('${option.label}: ${option.phaseNote}')),
          );
      },
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(tokens.spaceSm),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(
                color: tokens.hairline,
                width: tokens.borderWidth,
              ),
            ),
            child: Icon(option.icon, color: tokens.inkPrimary),
          ),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(option.label, style: tokens.cardTitle),
                Text(option.subtitle, style: tokens.caption),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tokens.inkMuted),
        ],
      ),
    );
  }
}
