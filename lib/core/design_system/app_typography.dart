import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography configuration specified in PRD Section 4.1
abstract final class AppTypography {
  // Font Family Names
  static const String uthmanicHafsFontFamily = 'UthmanicHafs';
  static const String surahNamesFontFamily = 'QPCSurahNames';

  /// Arabic UI TextTheme powered by Tajawal
  static TextTheme uiTextTheme([TextTheme? base]) {
    final theme = base ?? ThemeData.light().textTheme;
    return GoogleFonts.tajawalTextTheme(theme).copyWith(
      displayLarge: GoogleFonts.tajawal(fontWeight: FontWeight.bold, fontSize: 32),
      displayMedium: GoogleFonts.tajawal(fontWeight: FontWeight.bold, fontSize: 28),
      titleLarge: GoogleFonts.tajawal(fontWeight: FontWeight.w700, fontSize: 20),
      titleMedium: GoogleFonts.tajawal(fontWeight: FontWeight.w600, fontSize: 16),
      bodyLarge: GoogleFonts.tajawal(fontWeight: FontWeight.normal, fontSize: 16),
      bodyMedium: GoogleFonts.tajawal(fontWeight: FontWeight.normal, fontSize: 14),
      labelLarge: GoogleFonts.tajawal(fontWeight: FontWeight.w600, fontSize: 14),
    );
  }

  /// Tafsir and long-form research body style powered by Amiri
  static TextStyle tafsirStyle({
    double fontSize = 18.0,
    Color? color,
    double height = 1.8,
  }) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      color: color,
      height: height,
      fontWeight: FontWeight.normal,
    );
  }

  /// Official Quran Verse Typography
  /// Configured with height: 2.15 to prevent any clipping of stacked tashkeel and waqf marks
  static TextStyle quranVerseStyle({
    required double fontSize,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: uthmanicHafsFontFamily,
      fontFamilyFallback: const ['AmiriQuran'],
      fontSize: fontSize,
      color: color,
      height: 2.15, // Essential: prevents clipping of stacked tashkeel and waqf marks
      letterSpacing: 0.2,
    );
  }

  /// Verse view Uthmani text style powered by Amiri Quran font with line height >= 2.15 to prevent diacritic clipping
  static TextStyle uthmaniStyle({
    double fontSize = 26.0,
    Color? color,
    double height = 2.15,
  }) {
    return TextStyle(
      fontFamily: uthmanicHafsFontFamily,
      fontFamilyFallback: const ['AmiriQuran'],
      fontSize: fontSize,
      color: color,
      height: height,
      letterSpacing: 0.2,
    );
  }

  /// Latin translation text style powered by Inter
  static TextStyle latinStyle({
    double fontSize = 14.0,
    Color? color,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
    );
  }
}
