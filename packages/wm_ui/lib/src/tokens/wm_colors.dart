import 'package:flutter/material.dart';

/// Semantic color tokens for the Wiremit design system.
///
/// Anchored in Wiremit's brand palette (Deep Teal `#022731`, Dark Gradient
/// `#000506` -> `#00262E`, Vibrant Green `#17CF17`, Neon Lime `#63E45B`),
/// with every text/background pairing meeting WCAG AA contrast (>= 4.5:1).
@immutable
class WmColors extends ThemeExtension<WmColors> {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.error,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.accentBlue,
  });

  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color error;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color accentBlue;

  static const light = WmColors(
    primary: Color(0xFF17CF17),
    primaryPressed: Color(0xFF12A812),
    onPrimary: Color(0xFF022731),
    background: Color(0xFFF4F4F4),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFEAF1F2),
    textPrimary: Color(0xFF022731),
    textSecondary: Color(0xFF646D70),
    border: Color(0xFFCFCFCF),
    success: Color(0xFF15D24A),
    successContainer: Color(0xFFD9FFE5),
    onSuccessContainer: Color(0xFF022731),
    warning: Color(0xFFFFA400),
    warningContainer: Color(0xFFFFF1D6),
    onWarningContainer: Color(0xFF4A2E00),
    error: Color(0xFFD31E2B),
    errorContainer: Color(0xFFFFE2E4),
    onErrorContainer: Color(0xFF7A0B14),
    accentBlue: Color(0xFF3A91E2),
  );

  static const dark = WmColors(
    primary: Color(0xFF63E45B),
    primaryPressed: Color(0xFF17CF17),
    onPrimary: Color(0xFF022731),
    background: Color(0xFF000506),
    surface: Color(0xFF001920),
    surfaceVariant: Color(0xFF022731),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA3A3A3),
    border: Color(0xFF133E4A),
    success: Color(0xFF15D24A),
    successContainer: Color(0xFF053B1A),
    onSuccessContainer: Color(0xFF8BFFAC),
    warning: Color(0xFFFFA400),
    warningContainer: Color(0xFF3D2800),
    onWarningContainer: Color(0xFFFFD68A),
    error: Color(0xFFF7323F),
    errorContainer: Color(0xFF450A10),
    onErrorContainer: Color(0xFFFFB3B8),
    accentBlue: Color(0xFF3A91E2),
  );

  @override
  WmColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? error,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? accentBlue,
  }) {
    return WmColors(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      error: error ?? this.error,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      accentBlue: accentBlue ?? this.accentBlue,
    );
  }

  @override
  WmColors lerp(ThemeExtension<WmColors>? other, double t) {
    if (other is! WmColors) return this;
    return WmColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      error: Color.lerp(error, other.error, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(
        onErrorContainer,
        other.onErrorContainer,
        t,
      )!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
    );
  }
}

extension WmColorsContext on BuildContext {
  WmColors get wmColors =>
      Theme.of(this).extension<WmColors>() ?? WmColors.light;
}
