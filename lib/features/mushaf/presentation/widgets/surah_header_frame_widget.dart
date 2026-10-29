import 'package:flutter/material.dart';
import '../../../../core/design_system/app_typography.dart';

class SurahHeaderFrameWidget extends StatelessWidget {
  final int surahNumber;
  final String surahName;
  final String? revelationType;
  final int? ayahCount;

  const SurahHeaderFrameWidget({
    super.key,
    required this.surahNumber,
    required this.surahName,
    this.revelationType,
    this.ayahCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 600.0,
            maxHeight: 110.0,
          ),
          child: AspectRatio(
            aspectRatio: 1289 / 538,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. The exact cropped surah-title frame asset (tight bounding box)
                Image.asset(
                  'assets/images/mushaf/surah_title_frame.png',
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                ),

                // 2. Surah name in crisp white inside the central black area
                FractionallySizedBox(
                  widthFactor: 0.46, // Perfectly sized inside the central plaque without covering sides
                  heightFactor: 0.58,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'سُورَةُ $surahName',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.tafsirStyle(
                          fontSize: 24.0,
                          color: Colors.white,
                          height: 1.1,
                        ).copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          shadows: const [
                            Shadow(
                              color: Colors.black87,
                              blurRadius: 4.0,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
