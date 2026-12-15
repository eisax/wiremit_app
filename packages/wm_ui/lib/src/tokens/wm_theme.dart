import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'wm_colors.dart';
import 'wm_layout.dart';
import 'wm_typography.dart';

/// Builds [ThemeData] for Light and Dark modes from Wiremit tokens.
abstract final class WmTheme {
  static ThemeData light() => _build(Brightness.light, WmColors.light);
  static ThemeData dark() => _build(Brightness.dark, WmColors.dark);

  static ThemeData _build(Brightness brightness, WmColors colors) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.primary,
      onSecondary: colors.onPrimary,
      error: colors.error,
      onError: colors.onPrimary,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      outline: colors.border,
      surfaceContainerHighest: colors.surfaceVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: WmTypography.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: WmTypography.heading.copyWith(
          color: colors.textPrimary,
        ),
      ),
      iconTheme: IconThemeData(
        color: colors.textPrimary,
        size: WmSpacing.iconSize,
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        displayLarge: WmTypography.display.copyWith(color: colors.textPrimary),
        headlineMedium: WmTypography.title.copyWith(color: colors.textPrimary),
        titleMedium: WmTypography.heading.copyWith(color: colors.textPrimary),
        bodyLarge: WmTypography.body.copyWith(color: colors.textPrimary),
        bodyMedium: WmTypography.body.copyWith(color: colors.textPrimary),
        bodySmall: WmTypography.caption.copyWith(color: colors.textSecondary),
        labelLarge: WmTypography.button.copyWith(color: colors.onPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.lg,
          vertical: WmSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: WmRadius.inputBorder,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: WmRadius.inputBorder,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: WmRadius.inputBorder,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: WmRadius.inputBorder,
          borderSide: BorderSide(color: colors.error),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.onPrimary;
          return colors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.primary;
          return colors.surfaceVariant;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        trackOutlineWidth: WidgetStateProperty.all(0),
      ),
    );
  }
}
