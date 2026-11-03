import 'package:flutter/material.dart';

abstract final class QuranTypography {
  /// Font Family Names
  static const String uthmanicHafsFontFamily = 'UthmanicHafs';
  static const String amiriQuranFontFamily = 'AmiriQuran';

  /// Official Quran Verse Typography
  /// Configured with height: 2.15 to prevent any clipping of stacked tashkeel and waqf marks
  static TextStyle quranVerseStyle({
    required double fontSize,
    required Color color,
  }) =>
      TextStyle(
        fontFamily: uthmanicHafsFontFamily,
        fontFamilyFallback: const [amiriQuranFontFamily],
        fontSize: fontSize,
        color: color,
        height: 2.15, // Essential: prevents clipping of stacked tashkeel and waqf marks
        letterSpacing: 0.2,
      );
}
