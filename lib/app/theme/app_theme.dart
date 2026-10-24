import 'package:flutter/material.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_typography.dart';
import 'quran_theme_extension.dart';

/// Reading theme modes enum as specified in PRD Section 4.3
enum AppThemeMode {
  light,
  sepia,
  dark,
  night;

  String get id => name;
}

abstract final class AppTheme {
  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        quranTheme: QuranThemeExtension.light,
      );

  static ThemeData get sepiaTheme => _buildTheme(
        brightness: Brightness.light,
        quranTheme: QuranThemeExtension.sepia,
      );

  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        quranTheme: QuranThemeExtension.dark,
      );

  static ThemeData get nightTheme => _buildTheme(
        brightness: Brightness.dark,
        quranTheme: QuranThemeExtension.night,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required QuranThemeExtension quranTheme,
  }) {
    final baseTextTheme = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: quranTheme.backgroundColor,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primaryDeepGreen,
        onPrimary: Colors.white,
        secondary: quranTheme.goldAccent,
        onSecondary: quranTheme.isDark ? Colors.black : Colors.white,
        error: Colors.redAccent,
        onError: Colors.white,
        surface: quranTheme.surfaceColor,
        onSurface: quranTheme.textPrimary,
      ),
      cardTheme: CardThemeData(
        color: quranTheme.cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: quranTheme.borderColor, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: quranTheme.surfaceColor,
        foregroundColor: quranTheme.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: quranTheme.surfaceColor,
        selectedItemColor: quranTheme.goldAccent,
        unselectedItemColor: quranTheme.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(
        color: quranTheme.borderColor,
        thickness: 1,
      ),
      textTheme: AppTypography.uiTextTheme(baseTextTheme).apply(
        bodyColor: quranTheme.textPrimary,
        displayColor: quranTheme.textPrimary,
      ),
      extensions: [quranTheme],
    );
  }
}
