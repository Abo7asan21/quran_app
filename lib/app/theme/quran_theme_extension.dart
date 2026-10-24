import 'package:flutter/material.dart';
import '../../core/design_system/app_colors.dart';

/// ThemeExtension providing Quran app-specific color tokens for Light, Sepia, Dark, and Night modes.
@immutable
class QuranThemeExtension extends ThemeExtension<QuranThemeExtension> {
  final Color backgroundColor;
  final Color surfaceColor;
  final Color cardColor;
  final Color textPrimary;
  final Color textSecondary;
  final Color goldAccent;
  final Color ayahHighlight;
  final Color borderColor;
  final bool isDark;

  const QuranThemeExtension({
    required this.backgroundColor,
    required this.surfaceColor,
    required this.cardColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.goldAccent,
    required this.ayahHighlight,
    required this.borderColor,
    required this.isDark,
  });

  static const QuranThemeExtension light = QuranThemeExtension(
    backgroundColor: AppColors.lightBackground,
    surfaceColor: AppColors.lightSurface,
    cardColor: AppColors.lightCard,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    goldAccent: AppColors.goldAccent,
    ayahHighlight: AppColors.lightAyahHighlight,
    borderColor: AppColors.lightBorder,
    isDark: false,
  );

  static const QuranThemeExtension sepia = QuranThemeExtension(
    backgroundColor: AppColors.sepiaBackground,
    surfaceColor: AppColors.sepiaSurface,
    cardColor: AppColors.sepiaCard,
    textPrimary: AppColors.sepiaTextPrimary,
    textSecondary: AppColors.sepiaTextSecondary,
    goldAccent: AppColors.goldAccentDark,
    ayahHighlight: AppColors.sepiaAyahHighlight,
    borderColor: AppColors.sepiaBorder,
    isDark: false,
  );

  static const QuranThemeExtension dark = QuranThemeExtension(
    backgroundColor: AppColors.darkBackground,
    surfaceColor: AppColors.darkSurface,
    cardColor: AppColors.darkCard,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    goldAccent: AppColors.goldAccent,
    ayahHighlight: AppColors.darkAyahHighlight,
    borderColor: AppColors.darkBorder,
    isDark: true,
  );

  static const QuranThemeExtension night = QuranThemeExtension(
    backgroundColor: AppColors.nightBackground,
    surfaceColor: AppColors.nightSurface,
    cardColor: AppColors.nightCard,
    textPrimary: AppColors.nightTextPrimary,
    textSecondary: AppColors.nightTextSecondary,
    goldAccent: AppColors.goldAccent,
    ayahHighlight: AppColors.nightAyahHighlight,
    borderColor: AppColors.nightBorder,
    isDark: true,
  );

  @override
  QuranThemeExtension copyWith({
    Color? backgroundColor,
    Color? surfaceColor,
    Color? cardColor,
    Color? textPrimary,
    Color? textSecondary,
    Color? goldAccent,
    Color? ayahHighlight,
    Color? borderColor,
    bool? isDark,
  }) {
    return QuranThemeExtension(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      cardColor: cardColor ?? this.cardColor,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      goldAccent: goldAccent ?? this.goldAccent,
      ayahHighlight: ayahHighlight ?? this.ayahHighlight,
      borderColor: borderColor ?? this.borderColor,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  QuranThemeExtension lerp(ThemeExtension<QuranThemeExtension>? other, double t) {
    if (other is! QuranThemeExtension) return this;
    return QuranThemeExtension(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t)!,
      cardColor: Color.lerp(cardColor, other.cardColor, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t)!,
      ayahHighlight: Color.lerp(ayahHighlight, other.ayahHighlight, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension QuranThemeBuildContextX on BuildContext {
  QuranThemeExtension get quranTheme =>
      Theme.of(this).extension<QuranThemeExtension>() ?? QuranThemeExtension.light;
}
