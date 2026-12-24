# LifeOS — Visual Graphic Design Specification

> **Status**: Placeholder (scheduled for **Phase 4.1**).

This document will hold the formal Visual Graphic Design Specification for LifeOS: typography pairings, spacing/rhythm adjustments, paper surface treatments, iconography guidelines, and subtle micro-motion rules.

## Token Integration Point

All Flutter UI widgets consume design tokens exclusively through `LifeOsTokens` (`ThemeExtension<LifeOsTokens>`):

- [`apps/flutter_app/lib/core/theme/lifeos_tokens.dart`](../apps/flutter_app/lib/core/theme/lifeos_tokens.dart)
- [`apps/flutter_app/lib/core/theme/lifeos_theme.dart`](../apps/flutter_app/lib/core/theme/lifeos_theme.dart)

No feature screen or shared shell widget hardcodes colors, text styles, or spacing literals. When the formal Visual Graphic Design Specification is finalized, updated palette, typography, radius, and spacing values drop straight into `LifeOsTokens.light` and `LifeOsTokens.dark` without refactoring screens.

## Current Placeholder Palette

- **Light ("Warm Rag Paper")**: Canvas `#F7F4EE`, Surface `#EFECE4`, Hairline `#E2DDD2`, Primary Ink `#2A2723`, Secondary Ink `#6E685F`, Rare Accent `#B35C3E`
- **Dark ("Warm Charcoal Paper")**: Canvas `#1A1816`, Surface `#23201D`, Hairline `#332F2A`, Primary Ink `#E8E3DA`, Secondary Ink `#9A9389`, Rare Accent `#CC7A5C`
