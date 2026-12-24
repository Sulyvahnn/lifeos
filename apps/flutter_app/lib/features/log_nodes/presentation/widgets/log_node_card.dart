import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../domain/log_schema_models.dart';
import '../../domain/starter_log_schemas.dart';

/// Compact warm-paper summary card for any logged entry or future appointment.
class LogNodeCard extends StatelessWidget {
  const LogNodeCard({
    super.key,
    required this.view,
    this.onTap,
    this.onComplete,
    this.showDate = false,
  });

  final LogNodeEntryView view;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final status = view.status;
    final isAppointment = view.nodeKind == LogNodeKind.appointment;
    final iconData = resolveLogSchemaIcon(view.schema?.iconKey ?? 'notes');
    final isMuted = status == LogNodeStatus.canceled;

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            child: Icon(
              iconData,
              size: 18,
              color: isAppointment && status == LogNodeStatus.scheduled
                  ? tokens.accent
                  : tokens.inkSecondary,
            ),
          ),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  view.displayTitle,
                  style: isMuted
                      ? tokens.cardTitle.copyWith(
                          color: tokens.inkMuted,
                          decoration: TextDecoration.lineThrough,
                        )
                      : tokens.cardTitle,
                ),
                if (view.summaryText.isNotEmpty) ...[
                  SizedBox(height: tokens.spaceXs / 2),
                  Text(
                    view.summaryText,
                    style: tokens.bodySecondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: tokens.spaceXs),
                Wrap(
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (view.schema != null)
                      AtlasBadge(label: view.schema!.name, muted: true),
                    if (showDate)
                      Text(view.node.logicalDate, style: tokens.mono),
                    if (isAppointment)
                      AtlasBadge(
                        label: status.label,
                        highlighted: status == LogNodeStatus.scheduled,
                        muted: status == LogNodeStatus.canceled,
                      ),
                    if (view.node.isPrivate)
                      const AtlasBadge(
                        label: 'Private',
                        icon: Icons.lock_outline,
                        muted: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (onComplete != null &&
              isAppointment &&
              status == LogNodeStatus.scheduled)
            IconButton(
              tooltip: 'Mark completed',
              onPressed: onComplete,
              icon: Icon(Icons.check_circle_outline, color: tokens.accent),
            )
          else
            Icon(Icons.chevron_right, size: 18, color: tokens.inkMuted),
        ],
      ),
    );
  }
}
