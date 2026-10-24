import 'package:flutter/material.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';

class MushafBasmalaWidget extends StatelessWidget {
  final int surahNumber;
  final double fontSize;

  const MushafBasmalaWidget({
    super.key,
    required this.surahNumber,
    this.fontSize = 24.0,
  });

  static bool shouldShowForSurah(int surahNumber) => surahNumber != 1 && surahNumber != 9;

  @override
  Widget build(BuildContext context) {
    // Al-Fatihah has Basmala as Ayah 1; At-Tawbah has no Basmala.
    if (!shouldShowForSurah(surahNumber)) {
      return const SizedBox.shrink();
    }

    final theme = context.quranTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0),
      alignment: Alignment.center,
      child: Text(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: AppTypography.uthmaniStyle(
          fontSize: fontSize,
          color: theme.goldAccent,
          height: 1.8,
        ),
      ),
    );
  }
}
