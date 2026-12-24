import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';

/// Phase 1.1 shell for the `Atlas` tab (Phase 1.2 target).
class AtlasTab extends StatelessWidget {
  const AtlasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ListView(
      padding: EdgeInsets.all(tokens.spaceLg),
      children: [
        Text('Atlas', style: tokens.displayTitle),
        SizedBox(height: tokens.spaceXs),
        Text(
          'Long-horizon life regions, goals, milestones, and eras.',
          style: tokens.bodySecondary,
        ),
        SizedBox(height: tokens.spaceXl),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Phase 1.2 — Coming Next', style: tokens.sectionTitle),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Regions, Goals with manual / milestone / log-metric rollups, '
                'Milestones, Life Chapters, and reverse activity timelines '
                'will live here.',
                style: tokens.bodySecondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
