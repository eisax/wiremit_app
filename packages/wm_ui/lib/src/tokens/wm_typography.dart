import 'package:flutter/material.dart';


abstract final class WmTypography {

  static const String fontFamily = 'Poppins';
  
  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: -0.5,
  );
}