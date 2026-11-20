import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../providers/surah_providers.dart';

class ReaderSettingsSheet extends ConsumerWidget {
  const ReaderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final fontSize = ref.watch(fontSizeProvider);
    final showTranslation = ref.watch(showTranslationProvider);
    final activeThemeMode = ref.watch(themeModeProvider);
    final isTablet = context.isTablet;

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: isTablet
            ? BorderRadius.circular(24.0)
            : const BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar (phones only)
            if (!isTablet) ...[
              Center(
                child: Container(
                  width: 40.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
            ],

            // Sheet Title
            Text(
              'إعدادات القراءة',
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 20.0),

            // Font Size Slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'حجم الخط العربي',
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  '${fontSize.toInt()} pt',
                  style: TextStyle(
                    fontSize: 14.0,
                    color: theme.goldAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Slider(
              value: fontSize.clamp(22.0, 42.0),
              min: 22.0,
              max: 42.0,
              divisions: 20,
              activeColor: theme.goldAccent,
              inactiveColor: theme.borderColor,
              onChanged: (val) {
                ref.read(fontSizeProvider.notifier).state = val;
              },
            ),

            const SizedBox(height: 16.0),

            // Translation Toggle Switch
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'عرض الترجمة الإنجليزية',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w600,
                  color: theme.textPrimary,
                ),
              ),
              activeTrackColor: theme.goldAccent,
              value: showTranslation,
              onChanged: (val) {
                ref.read(showTranslationProvider.notifier).state = val;
              },
            ),

            const SizedBox(height: 16.0),

            // Reading Theme Selection Chips
            Text(
              'مظهر القراءة',
              style: TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
            const SizedBox(height: 10.0),

            Wrap(
              spacing: 8.0,
              children: AppThemeMode.values.map((mode) {
                final isSelected = activeThemeMode == mode;
                return ChoiceChip(
                  label: Text(_getThemeLabel(mode)),
                  selected: isSelected,
                  selectedColor: theme.goldAccent,
                  backgroundColor: theme.cardColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : theme.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }

  String _getThemeLabel(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'فاتح';
      case AppThemeMode.sepia:
        return 'سبيائي';
      case AppThemeMode.dark:
        return 'داكن';
      case AppThemeMode.night:
        return 'ليلي';
    }
  }
}
