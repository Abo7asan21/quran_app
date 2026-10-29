import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/utils/quran_text_cleaner.dart';
import '../providers/home_providers.dart';

class DailyAyahCard extends ConsumerWidget {
  const DailyAyahCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final dailyAyahAsync = ref.watch(dailyAyahProvider);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: theme.borderColor, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 18.0,
                    color: theme.goldAccent,
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    'آية اليوم',
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.bold,
                      color: theme.goldAccent,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          // Content
          dailyAyahAsync.when(
            data: (data) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Uthmani Text Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      color: theme.surfaceColor,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Text(
                      '${QuranTextCleaner.formatVerseText(surahNumber: data.ayah.surahNumber, ayahNumber: data.ayah.ayahNumber, text: data.ayah.textUthmani)}${data.ayah.ayahEndSymbol}',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.uthmaniStyle(
                        fontSize: 22.0,
                        color: theme.textPrimary,
                        height: 2.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // Footer: Reference & Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'سورة ${data.surahName} — آية ${data.ayah.ayahNumber}',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: theme.textSecondary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          context.push('/mushaf/surah/${data.ayah.surahNumber}?ayah=${data.ayah.ayahNumber}');
                        },
                        icon: Icon(Icons.open_in_new_rounded, size: 16.0, color: theme.goldAccent),
                        label: Text(
                          'قراءة الآية',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
            loading: () => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: CircularProgressIndicator(color: theme.goldAccent),
              ),
            ),
            error: (_, __) => Text(
              'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              style: AppTypography.uthmaniStyle(color: theme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
