import 'package:flutter/material.dart';

/// Typography scale using the bundled Poppins font family.
abstract final class WmTypography {
  static const String fontFamily = 'Poppins';

  /// 32 / 40 SemiBold — Amounts and balances (tabular figures).
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: -0.5,
  );

  /// 22 / 28 SemiBold — Screen titles, liveness prompts.
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// 17 / 24 Medium — Section headings, app bar.
  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w500,
  );

  /// 15 / 22 Regular — Default text.
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
  );

  /// 13 / 18 Regular — Hints, labels, metadata.
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
  );

  /// 15 / 20 SemiBold — Buttons.
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );
}
