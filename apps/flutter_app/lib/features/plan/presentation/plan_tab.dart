import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';

/// Phase 1.1 shell for the `Plan` tab (Phase 1.5 target).
class PlanTab extends StatelessWidget {
  const PlanTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ListView(
      padding: EdgeInsets.all(tokens.spaceLg),
      children: [
        Text('Plan', style: tokens.displayTitle),
        SizedBox(height: tokens.spaceXs),
        Text(
          'Native calendar, appointments, and clean to-do lists.',
          style: tokens.bodySecondary,
        ),
        SizedBox(height: tokens.spaceXl),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Phase 1.5 — Scheduled', style: tokens.sectionTitle),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Month / Week / Agenda views, Inbox & Scheduled tasks with '
                'recurrence and auto-rollover, exact Android alarms, and '
                'zero-storage photo date links will live here.',
                style: tokens.bodySecondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
