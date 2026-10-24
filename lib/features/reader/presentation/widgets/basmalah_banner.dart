import 'package:flutter/material.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';

class BasmalahBanner extends StatelessWidget {
  final int surahNumber;

  const BasmalahBanner({
    super.key,
    required this.surahNumber,
  });

  @override
  Widget build(BuildContext context) {
    // Special rule: Surah 9 (At-Tawbah) has no Basmalah header.
    // Surah 1 (Al-Fatihah) includes Basmalah as Ayah 1.
    if (surahNumber == 9 || surahNumber == 1) {
      return const SizedBox.shrink();
    }

    final theme = context.quranTheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: theme.borderColor, width: 1.0),
      ),
      child: Column(
        children: [
          Text(
            'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
            textAlign: TextAlign.center,
            style: AppTypography.uthmaniStyle(
              fontSize: 24.0,
              color: theme.textPrimary,
              height: 1.9,
            ),
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }
}
