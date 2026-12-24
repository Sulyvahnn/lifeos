import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Decoupled design-token contract powering LifeOS's warm, low-contrast paper
/// aesthetic across Light ("Warm Rag Paper") and Dark ("Warm Charcoal Paper")
/// modes.
///
/// Feature screens and shell chrome consume tokens strictly through
/// `context.tokens` so the Phase 4.1 Visual Graphic Design Specification can
/// drop in directly here without refactoring screens.
@immutable
class LifeOsTokens extends ThemeExtension<LifeOsTokens> {
  const LifeOsTokens({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.hairline,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.accent,
    required this.accentOnColor,
    required this.accentSoft,
    required this.scrim,
    required this.spaceXs,
    required this.spaceSm,
    required this.spaceMd,
    required this.spaceLg,
    required this.spaceXl,
    required this.space2xl,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusPill,
    required this.borderWidth,
    required this.displayTitle,
    required this.sectionTitle,
    required this.cardTitle,
    required this.body,
    required this.bodySecondary,
    required this.label,
    required this.caption,
    required this.mono,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color hairline;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color accent;
  final Color accentOnColor;
  final Color accentSoft;
  final Color scrim;

  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double space2xl;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusPill;
  final double borderWidth;

  final TextStyle displayTitle;
  final TextStyle sectionTitle;
  final TextStyle cardTitle;
  final TextStyle body;
  final TextStyle bodySecondary;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle mono;

  /// Light ("Warm Rag Paper") default palette from `docs/architecture_plan.md`.
  static const LifeOsTokens light = LifeOsTokens(
    canvas: Color(0xFFF7F4EE),
    surface: Color(0xFFEFECE4),
    surfaceSubtle: Color(0xFFF3EFE7),
    hairline: Color(0xFFE2DDD2),
    inkPrimary: Color(0xFF2A2723),
    inkSecondary: Color(0xFF6E685F),
    inkMuted: Color(0xFF948D82),
    accent: Color(0xFFB35C3E),
    accentOnColor: Color(0xFFFAF8F4),
    accentSoft: Color(0xFFF2E4DE),
    scrim: Color(0x402A2723),
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 24,
    space2xl: 32,
    radiusSm: 6,
    radiusMd: 10,
    radiusLg: 14,
    radiusPill: 999,
    borderWidth: 1.0,
    displayTitle: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w500,
      height: 1.2,
      letterSpacing: -0.4,
      color: Color(0xFF2A2723),
    ),
    sectionTitle: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.3,
      letterSpacing: -0.2,
      color: Color(0xFF2A2723),
    ),
    cardTitle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: Color(0xFF2A2723),
    ),
    body: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: Color(0xFF2A2723),
    ),
    bodySecondary: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: Color(0xFF6E685F),
    ),
    label: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.3,
      letterSpacing: 0.1,
      color: Color(0xFF6E685F),
    ),
    caption: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.35,
      color: Color(0xFF948D82),
    ),
    mono: TextStyle(
      fontFamily: 'monospace',
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: Color(0xFF6E685F),
    ),
  );

  /// Dark ("Warm Charcoal Paper") default palette from `docs/architecture_plan.md`.
  static const LifeOsTokens dark = LifeOsTokens(
    canvas: Color(0xFF1A1816),
    surface: Color(0xFF23201D),
    surfaceSubtle: Color(0xFF1F1C19),
    hairline: Color(0xFF332F2A),
    inkPrimary: Color(0xFFE8E3DA),
    inkSecondary: Color(0xFF9A9389),
    inkMuted: Color(0xFF6F6961),
    accent: Color(0xFFCC7A5C),
    accentOnColor: Color(0xFF1A1816),
    accentSoft: Color(0xFF352620),
    scrim: Color(0x80000000),
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 24,
    space2xl: 32,
    radiusSm: 6,
    radiusMd: 10,
    radiusLg: 14,
    radiusPill: 999,
    borderWidth: 1.0,
    displayTitle: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w500,
      height: 1.2,
      letterSpacing: -0.4,
      color: Color(0xFFE8E3DA),
    ),
    sectionTitle: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.3,
      letterSpacing: -0.2,
      color: Color(0xFFE8E3DA),
    ),
    cardTitle: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: Color(0xFFE8E3DA),
    ),
    body: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: Color(0xFFE8E3DA),
    ),
    bodySecondary: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: Color(0xFF9A9389),
    ),
    label: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.3,
      letterSpacing: 0.1,
      color: Color(0xFF9A9389),
    ),
    caption: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.35,
      color: Color(0xFF6F6961),
    ),
    mono: TextStyle(
      fontFamily: 'monospace',
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: Color(0xFF9A9389),
    ),
  );

  @override
  LifeOsTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? hairline,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? accent,
    Color? accentOnColor,
    Color? accentSoft,
    Color? scrim,
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceLg,
    double? spaceXl,
    double? space2xl,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusPill,
    double? borderWidth,
    TextStyle? displayTitle,
    TextStyle? sectionTitle,
    TextStyle? cardTitle,
    TextStyle? body,
    TextStyle? bodySecondary,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? mono,
  }) {
    return LifeOsTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      hairline: hairline ?? this.hairline,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      accent: accent ?? this.accent,
      accentOnColor: accentOnColor ?? this.accentOnColor,
      accentSoft: accentSoft ?? this.accentSoft,
      scrim: scrim ?? this.scrim,
      spaceXs: spaceXs ?? this.spaceXs,
      spaceSm: spaceSm ?? this.spaceSm,
      spaceMd: spaceMd ?? this.spaceMd,
      spaceLg: spaceLg ?? this.spaceLg,
      spaceXl: spaceXl ?? this.spaceXl,
      space2xl: space2xl ?? this.space2xl,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusPill: radiusPill ?? this.radiusPill,
      borderWidth: borderWidth ?? this.borderWidth,
      displayTitle: displayTitle ?? this.displayTitle,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      cardTitle: cardTitle ?? this.cardTitle,
      body: body ?? this.body,
      bodySecondary: bodySecondary ?? this.bodySecondary,
      label: label ?? this.label,
      caption: caption ?? this.caption,
      mono: mono ?? this.mono,
    );
  }

  @override
  LifeOsTokens lerp(ThemeExtension<LifeOsTokens>? other, double t) {
    if (other is! LifeOsTokens) {
      return this;
    }
    return LifeOsTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentOnColor: Color.lerp(accentOnColor, other.accentOnColor, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      spaceXs: lerpDouble(spaceXs, other.spaceXs, t)!,
      spaceSm: lerpDouble(spaceSm, other.spaceSm, t)!,
      spaceMd: lerpDouble(spaceMd, other.spaceMd, t)!,
      spaceLg: lerpDouble(spaceLg, other.spaceLg, t)!,
      spaceXl: lerpDouble(spaceXl, other.spaceXl, t)!,
      space2xl: lerpDouble(space2xl, other.space2xl, t)!,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t)!,
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t)!,
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t)!,
      radiusPill: lerpDouble(radiusPill, other.radiusPill, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      displayTitle: TextStyle.lerp(displayTitle, other.displayTitle, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodySecondary: TextStyle.lerp(bodySecondary, other.bodySecondary, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      mono: TextStyle.lerp(mono, other.mono, t)!,
    );
  }
}

extension LifeOsThemeContext on BuildContext {
  LifeOsTokens get tokens => Theme.of(this).extension<LifeOsTokens>()!;
}
