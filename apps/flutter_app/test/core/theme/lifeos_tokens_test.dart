import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/theme/lifeos_theme.dart';
import 'package:lifeos_app/core/theme/lifeos_tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('LifeOsTokens', () {
    test('matches exact warm paper Light and Dark palette hex values', () {
      expect(LifeOsTokens.light.canvas, const Color(0xFFF7F4EE));
      expect(LifeOsTokens.light.surface, const Color(0xFFEFECE4));
      expect(LifeOsTokens.light.hairline, const Color(0xFFE2DDD2));
      expect(LifeOsTokens.light.inkPrimary, const Color(0xFF2A2723));
      expect(LifeOsTokens.light.inkSecondary, const Color(0xFF6E685F));
      expect(LifeOsTokens.light.accent, const Color(0xFFB35C3E));

      expect(LifeOsTokens.dark.canvas, const Color(0xFF1A1816));
      expect(LifeOsTokens.dark.surface, const Color(0xFF23201D));
      expect(LifeOsTokens.dark.hairline, const Color(0xFF332F2A));
      expect(LifeOsTokens.dark.inkPrimary, const Color(0xFFE8E3DA));
      expect(LifeOsTokens.dark.inkSecondary, const Color(0xFF9A9389));
      expect(LifeOsTokens.dark.accent, const Color(0xFFCC7A5C));
    });

    test('supports copyWith and lerp endpoints cleanly', () {
      final overridden = LifeOsTokens.light.copyWith(
        accent: const Color(0xFF334455),
        spaceLg: 20,
      );
      expect(overridden.accent, const Color(0xFF334455));
      expect(overridden.spaceLg, 20);
      expect(overridden.canvas, LifeOsTokens.light.canvas);

      final atStart = LifeOsTokens.light.lerp(LifeOsTokens.dark, 0.0);
      final atMid = LifeOsTokens.light.lerp(LifeOsTokens.dark, 0.5);
      final atEnd = LifeOsTokens.light.lerp(LifeOsTokens.dark, 1.0);

      expect(atStart.canvas, LifeOsTokens.light.canvas);
      expect(atEnd.canvas, LifeOsTokens.dark.canvas);
      expect(
        atMid.canvas,
        Color.lerp(LifeOsTokens.light.canvas, LifeOsTokens.dark.canvas, 0.5),
      );
      expect(atMid.accent, isNot(equals(LifeOsTokens.light.accent)));
    });

    test('wires LifeOsTheme.light and LifeOsTheme.dark to matching tokens', () {
      final lightTheme = LifeOsTheme.light();
      final darkTheme = LifeOsTheme.dark();

      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.scaffoldBackgroundColor, LifeOsTokens.light.canvas);
      expect(lightTheme.extension<LifeOsTokens>(), LifeOsTokens.light);

      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.scaffoldBackgroundColor, LifeOsTokens.dark.canvas);
      expect(darkTheme.extension<LifeOsTokens>(), LifeOsTokens.dark);
    });
  });
}
