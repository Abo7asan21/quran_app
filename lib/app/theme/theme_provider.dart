import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_theme.dart';

class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  ThemeModeNotifier() : super(AppThemeMode.light);

  void setThemeMode(AppThemeMode mode) {
    state = mode;
  }

  ThemeData get currentTheme {
    switch (state) {
      case AppThemeMode.light:
        return AppTheme.lightTheme;
      case AppThemeMode.sepia:
        return AppTheme.sepiaTheme;
      case AppThemeMode.dark:
        return AppTheme.darkTheme;
      case AppThemeMode.night:
        return AppTheme.nightTheme;
    }
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, AppThemeMode>((ref) {
  return ThemeModeNotifier();
});

final currentThemeProvider = Provider<ThemeData>((ref) {
  final mode = ref.watch(themeModeProvider);
  switch (mode) {
    case AppThemeMode.light:
      return AppTheme.lightTheme;
    case AppThemeMode.sepia:
      return AppTheme.sepiaTheme;
    case AppThemeMode.dark:
      return AppTheme.darkTheme;
    case AppThemeMode.night:
      return AppTheme.nightTheme;
  }
});
