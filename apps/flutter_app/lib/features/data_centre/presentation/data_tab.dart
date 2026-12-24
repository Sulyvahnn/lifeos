import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';

/// Phase 1.1 shell for the `Data` tab (Phase 2 target).
class DataTab extends StatelessWidget {
  const DataTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return ListView(
      padding: EdgeInsets.all(tokens.spaceLg),
      children: [
        Text('Data', style: tokens.displayTitle),
        SizedBox(height: tokens.spaceXs),
        Text(
          'Tables, visual analytics, saved views, and birth-to-future timeline.',
          style: tokens.bodySecondary,
        ),
        SizedBox(height: tokens.spaceXl),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Phase 2 — Data Centre & Timeline', style: tokens.sectionTitle),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Per-schema spreadsheet tables, charts, calendar heatmaps, '
                'correlations, Saved Views, and the 120fps zoomable '
                'Birth-to-Future timeline will live here.',
                style: tokens.bodySecondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
