import 'package:flutter/material.dart';

/// Colours from docs/designs/morning-screens.html (after the binder's cover).
class RiseColors {
  static const sky = Color(0xFFFFF8EC);
  static const paper = Color(0xFFFFFFFF);

  /// Warm dark brown, the binder's outline colour (softer than black).
  static const ink = Color(0xFF3B3330);
  static const muted = Color(0xFF6B7690);
  static const sun = Color(0xFFFFB627);
  static const sunSoft = Color(0xFFFFF1CC);
  static const orange = Color(0xFFF08A2B);
  static const blue = Color(0xFF5B8DEF);
  static const blueSoft = Color(0xFFE6EEFF);
  static const green = Color(0xFF3FB27F);
  static const greenSoft = Color(0xFFE2F6EC);
  static const line = Color(0xFFE7E2D6);
  static const dash = Color(0xFFB9C3D8);

  /// For removing things (grown-up area only).
  static const red = Color(0xFFC0473A);
}

class RiseSizes {
  /// Smallest touch target for a child (adults: 48).
  static const double childTouch = 64;
  static const double card = 84;
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    // The binder's friendly handwriting font (SIL OFL). Thai letters use the
    // tablet's own Thai font.
    fontFamily: 'Playpen Sans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: RiseColors.blue,
      surface: RiseColors.sky,
    ).copyWith(primary: RiseColors.blue, onSurface: RiseColors.ink),
    scaffoldBackgroundColor: RiseColors.sky,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
