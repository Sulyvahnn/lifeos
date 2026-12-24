import 'package:material_ui/material_ui.dart';

import '../../core/theme/lifeos_tokens.dart';

/// Flat warm-paper container primitive backed strictly by [LifeOsTokens].
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.padding,
    this.subtle = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool subtle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final effectivePadding = padding ?? EdgeInsets.all(tokens.spaceLg);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.radiusMd),
      side: BorderSide(
        color: tokens.hairline,
        width: tokens.borderWidth,
      ),
    );

    final content = Padding(
      padding: effectivePadding,
      child: child,
    );

    return Material(
      color: subtle ? tokens.surfaceSubtle : tokens.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              child: content,
            ),
    );
  }
}
