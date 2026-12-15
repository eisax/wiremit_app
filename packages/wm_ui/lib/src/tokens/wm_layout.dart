import 'package:flutter/material.dart';

/// 4 pt spacing grid and layout constants.
abstract final class WmSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const double screenPadding = 20;
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double iconSize = 24;
}

/// Corner radius tokens.
abstract final class WmRadius {
  static const double input = 8;
  static const double card = 12;
  static const double pill = 999;

  static final BorderRadius inputBorder = BorderRadius.circular(input);
  static final BorderRadius cardBorder = BorderRadius.circular(card);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
}

/// Motion tokens (200 ms, ease-out, respecting system reduce-motion).
abstract final class WmMotion {
  static const Duration duration = Duration(milliseconds: 200);
  static const Curve curve = Curves.easeOut;

  static Duration durationOf(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return reduce ? Duration.zero : duration;
  }
}
