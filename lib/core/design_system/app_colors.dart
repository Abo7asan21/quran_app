import 'package:flutter/material.dart';

/// App color palette and reading theme tokens specified in PRD Section 4.3
abstract final class AppColors {
  // Brand Deep Green & Gold Accent
  static const Color primaryDeepGreen = Color(0xFF185C46);
  static const Color primaryDeepGreenDark = Color(0xFF114232);
  static const Color goldAccent = Color(0xFFC9A84C);
  static const Color goldAccentDark = Color(0xFFA88934);

  // 1. Light Theme Tokens
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF8F9FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF6C757D);
  static const Color lightAyahHighlight = Color(0xFFFFF8E1);
  static const Color lightBorder = Color(0xFFE9ECEF);

  // 2. Sepia Theme Tokens (Mushaf paper)
  static const Color sepiaBackground = Color(0xFFF5F0E8);
  static const Color sepiaSurface = Color(0xFFEFE8DC);
  static const Color sepiaCard = Color(0xFFFAF6F0);
  static const Color sepiaTextPrimary = Color(0xFF2B2118);
  static const Color sepiaTextSecondary = Color(0xFF756252);
  static const Color sepiaAyahHighlight = Color(0xFFE8DBB8);
  static const Color sepiaBorder = Color(0xFFE2D6C5);

  // 3. Dark Theme Tokens (Maa AlQuran identity)
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color darkSurface = Color(0xFF161616);
  static const Color darkCard = Color(0xFF1C1C1E);
  static const Color darkTextPrimary = Color(0xFFE8E2D6);
  static const Color darkTextSecondary = Color(0xFF9E9A90);
  static const Color darkAyahHighlight = Color(0xFF2A2415);
  static const Color darkBorder = Color(0xFF2C2C2E);

  // 4. Night / Eye-Protection Tokens (OLED black)
  static const Color nightBackground = Color(0xFF000000);
  static const Color nightSurface = Color(0xFF121212);
  static const Color nightCard = Color(0xFF181818);
  static const Color nightTextPrimary = Color(0xFFD9C9A3);
  static const Color nightTextSecondary = Color(0xFF8A7E64);
  static const Color nightAyahHighlight = Color(0xFF231F14);
  static const Color nightBorder = Color(0xFF222222);
}
