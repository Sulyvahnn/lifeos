import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';

/// Flat warm-paper linear progress indicator backed strictly by [LifeOsTokens].
class AtlasProgressBar extends StatelessWidget {
  const AtlasProgressBar({
    super.key,
    required this.fraction,
    this.muted = false,
    this.height = 6,
  });

  final double fraction;
  final bool muted;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final clamped = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;

    return Semantics(
      label: 'Progress ${(clamped * 100).round()} percent',
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: tokens.hairline,
          borderRadius: BorderRadius.circular(tokens.radiusPill),
        ),
        clipBehavior: Clip.antiAlias,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: clamped,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: muted ? tokens.inkMuted : tokens.accent,
              borderRadius: BorderRadius.circular(tokens.radiusPill),
            ),
          ),
        ),
      ),
    );
  }
}

/// Low-contrast pill badge consuming [LifeOsTokens] exclusively.
class AtlasBadge extends StatelessWidget {
  const AtlasBadge({
    super.key,
    required this.label,
    this.icon,
    this.highlighted = false,
    this.muted = false,
  });

  final String label;
  final IconData? icon;
  final bool highlighted;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final background = highlighted ? tokens.accentSoft : tokens.surfaceSubtle;
    final borderColor = highlighted ? tokens.accent : tokens.hairline;
    final foreground = highlighted
        ? tokens.accent
        : (muted ? tokens.inkMuted : tokens.inkSecondary);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceSm,
        vertical: tokens.spaceXs / 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        border: Border.all(
          color: borderColor,
          width: tokens.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            SizedBox(width: tokens.spaceXs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.caption.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared bottom-sheet drag handle for Atlas modal editors.
class AtlasSheetHandle extends StatelessWidget {
  const AtlasSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Container(
        width: tokens.space2xl,
        height: tokens.spaceXs,
        decoration: BoxDecoration(
          color: tokens.hairline,
          borderRadius: BorderRadius.circular(tokens.radiusPill),
        ),
      ),
    );
  }
}

/// Opens a date picker and returns a strict `YYYY-MM-DD` string.
Future<String?> pickAtlasLogicalDate(
  BuildContext context, {
  String? initialIsoDate,
  required LogicalDate today,
}) async {
  final initialParsed =
      initialIsoDate == null ? null : LogicalDate.tryParse(initialIsoDate);
  final initialDate = (initialParsed ?? today).toLocalMidnight();
  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(1900, 1, 1),
    lastDate: DateTime(2120, 12, 31),
  );
  if (picked == null) {
    return null;
  }
  return LogicalDate(picked.year, picked.month, picked.day).toIsoString();
}
