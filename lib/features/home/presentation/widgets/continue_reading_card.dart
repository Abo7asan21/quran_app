import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_typography.dart';
import '../providers/home_providers.dart';

class ContinueReadingCard extends ConsumerWidget {
  const ContinueReadingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastRead = ref.watch(lastReadProvider);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primaryDeepGreen,
            AppColors.primaryDeepGreenDark,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeepGreen.withValues(alpha: 0.25),
            blurRadius: 12.0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Content Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.book_rounded,
                      size: 16.0,
                      color: AppColors.goldAccent,
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      'متابعة القراءة',
                      style: AppTypography.latinStyle(
                        fontSize: 13.0,
                        color: AppColors.goldAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Text(
                  'سورة ${lastRead.surahNameArabic}',
                  style: AppTypography.tafsirStyle(
                    fontSize: 24.0,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  'آية ${lastRead.ayahNumber}  •  ${lastRead.surahNameEnglish}',
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 14.0),

                // Resume Action Button
                ElevatedButton.icon(
                  onPressed: () {
                    context.push('/mushaf/surah/${lastRead.surahNumber}?ayah=${lastRead.ayahNumber}');
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18.0),
                  label: const Text('انتقل للقراءة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.goldAccent,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Decorative Quran Icon / Pattern
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 48.0,
              color: AppColors.goldAccent,
            ),
          ),
        ],
      ),
    );
  }
}
