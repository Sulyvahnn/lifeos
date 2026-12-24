import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/age_calculator.dart';
import '../../../core/time/logical_date.dart';
import '../../atlas/application/atlas_providers.dart';

/// Phase 1.1 shell for the `Today` tab displaying the live [LogicalDate]
/// header and rollover status, ready for Phase 1.4 sparse journaling.
class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});

  String _formatRolloverHour(int hour) {
    if (hour == 0) {
      return '12:00 AM';
    }
    return '$hour:00 AM';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final rolloverHour = ref.watch(dayRolloverHourProvider);
    final profileName = ref.watch(profileNameProvider);
    final profileBirthdateRaw = ref.watch(profileBirthdateProvider);
    final today = LogicalDate.today(
      rolloverHour: rolloverHour,
      clock: ref.watch(atlasClockProvider),
    );

    final birthDate = profileBirthdateRaw == null
        ? null
        : LogicalDate.tryParse(profileBirthdateRaw);
    final ageSummary = birthDate == null
        ? null
        : AgeCalculator.calculate(
            birthDate: birthDate,
            targetDate: today,
          ).formatShort();
    final identityParts = <String>[
      if (profileName != null && profileName.isNotEmpty) profileName,
      ?ageSummary,
    ];
    final identityLine = identityParts.isEmpty ? null : identityParts.join(' · ');

    return ListView(
      padding: EdgeInsets.all(tokens.spaceLg),
      children: [
        Text('Today', style: tokens.label),
        SizedBox(height: tokens.spaceXs),
        Text(today.toIsoString(), style: tokens.displayTitle),
        if (identityLine != null) ...[
          SizedBox(height: tokens.spaceXs),
          Text(identityLine, style: tokens.bodySecondary),
        ],
        if (rolloverHour > 0) ...[
          SizedBox(height: tokens.spaceXs),
          Text(
            'Logical day rolls over at ${_formatRolloverHour(rolloverHour)}',
            style: tokens.caption,
          ),
        ],
        SizedBox(height: tokens.spaceXl),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sparse Daily Journal', style: tokens.sectionTitle),
              SizedBox(height: tokens.spaceSm),
              Text(
                'Your paper page is ready. Sparse birth-to-future navigation, '
                'inline @goal and #milestone mentions, attached Log Nodes, and '
                'the "On This Day" echo arrive in Phase 1.4.',
                style: tokens.bodySecondary,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceMd),
        PaperCard(
          subtle: true,
          child: Row(
            children: [
              Icon(Icons.storage_outlined, color: tokens.inkSecondary),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Local SQLite + FTS5 Ready', style: tokens.cardTitle),
                    Text(
                      'Offline-first Drift schema, HLC clock, and design tokens '
                      'are initialized.',
                      style: tokens.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
