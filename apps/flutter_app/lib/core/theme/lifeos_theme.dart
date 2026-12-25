import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'lifeos_tokens.dart';

/// Builds flat, low-contrast Material 3 [ThemeData] backed strictly by
/// [LifeOsTokens].
abstract final class LifeOsTheme {
  static ThemeData light({LifeOsTokens tokens = LifeOsTokens.light}) {
    return _buildTheme(brightness: Brightness.light, tokens: tokens);
  }

  static ThemeData dark({LifeOsTokens tokens = LifeOsTokens.dark}) {
    return _buildTheme(brightness: Brightness.dark, tokens: tokens);
  }

  static SystemUiOverlayStyle systemOverlayStyleFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: const Color(0x00000000),
      systemNavigationBarDividerColor: const Color(0x00000000),
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required LifeOsTokens tokens,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.accentOnColor,
      primaryContainer: tokens.accentSoft,
      onPrimaryContainer: tokens.inkPrimary,
      secondary: tokens.inkSecondary,
      onSecondary: tokens.canvas,
      secondaryContainer: tokens.surface,
      onSecondaryContainer: tokens.inkPrimary,
      error: tokens.accent,
      onError: tokens.accentOnColor,
      surface: tokens.canvas,
      onSurface: tokens.inkPrimary,
      onSurfaceVariant: tokens.inkSecondary,
      outline: tokens.hairline,
      outlineVariant: tokens.hairline,
      surfaceContainerLowest: tokens.canvas,
      surfaceContainerLow: tokens.surfaceSubtle,
      surfaceContainer: tokens.surface,
      surfaceContainerHigh: tokens.surface,
      surfaceContainerHighest: tokens.surface,
    );

    final borderSide = BorderSide(
      color: tokens.hairline,
      width: tokens.borderWidth,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      canvasColor: tokens.canvas,
      dividerColor: tokens.hairline,
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: tokens.borderWidth,
        space: tokens.borderWidth,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.canvas,
        foregroundColor: tokens.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: const Color(0x00000000),
        centerTitle: false,
        titleTextStyle: tokens.sectionTitle,
        systemOverlayStyle: systemOverlayStyleFor(brightness),
        shape: Border(bottom: borderSide),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: const Color(0x00000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          side: borderSide,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        surfaceTintColor: const Color(0x00000000),
        indicatorColor: tokens.accentSoft,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: tokens.accent);
          }
          return IconThemeData(color: tokens.inkSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return tokens.label.copyWith(color: tokens.inkPrimary);
          }
          return tokens.caption.copyWith(color: tokens.inkSecondary);
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.surface,
        elevation: 0,
        indicatorColor: tokens.accentSoft,
        selectedIconTheme: IconThemeData(color: tokens.accent),
        unselectedIconTheme: IconThemeData(color: tokens.inkSecondary),
        selectedLabelTextStyle: tokens.label.copyWith(color: tokens.inkPrimary),
        unselectedLabelTextStyle:
            tokens.caption.copyWith(color: tokens.inkSecondary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.accent,
        foregroundColor: tokens.accentOnColor,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.surface,
        modalBackgroundColor: tokens.surface,
        surfaceTintColor: const Color(0x00000000),
        modalBarrierColor: tokens.scrim,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.radiusLg),
          ),
          side: borderSide,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.inkPrimary,
        contentTextStyle: tokens.bodySecondary.copyWith(color: tokens.canvas),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surfaceSubtle,
        hintStyle: tokens.bodySecondary.copyWith(color: tokens.inkMuted),
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spaceMd,
          vertical: tokens.spaceMd,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          borderSide: borderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          borderSide: BorderSide(
            color: tokens.accent,
            width: tokens.borderWidth,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          borderSide: borderSide,
        ),
      ),
      textTheme: TextTheme(
        displaySmall: tokens.displayTitle,
        headlineSmall: tokens.sectionTitle,
        titleMedium: tokens.cardTitle,
        bodyLarge: tokens.body,
        bodyMedium: tokens.bodySecondary,
        labelLarge: tokens.label,
        bodySmall: tokens.caption,
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }
}
