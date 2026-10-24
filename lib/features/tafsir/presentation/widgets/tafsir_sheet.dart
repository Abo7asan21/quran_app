import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../providers/tafsir_providers.dart';

class TafsirSheet extends ConsumerWidget {
  final Ayah ayah;
  final String surahName;

  const TafsirSheet({
    super.key,
    required this.ayah,
    required this.surahName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final tafsirAsync = ref.watch(tafsirForAyahProvider((ayah.surahNumber, ayah.ayahNumber)));

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
          ),
          child: Column(
            children: [
              // Handle bar
              Padding(
                padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
                child: Container(
                  width: 40.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    color: theme.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2.0),
                  ),
                ),
              ),

              // Title Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'التفسير الميسر',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                    Text(
                      'سورة $surahName — آية ${ayah.ayahNumber}',
                      style: TextStyle(
                        fontSize: 13.0,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Content Area
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20.0),
                  children: [
                    // Highlighted Ayah Banner
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: theme.goldAccent.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '${ayah.textUthmani}${ayah.ayahEndSymbol}',
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.uthmaniStyle(
                          fontSize: 22.0,
                          color: theme.textPrimary,
                          height: 2.0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20.0),

                    // Tafsir Body
                    tafsirAsync.when(
                      data: (item) {
                        return Text(
                          item?.tafsirText ?? 'لا يوجد تفسير متوفر حالياً.',
                          textAlign: TextAlign.justify,
                          textDirection: TextDirection.rtl,
                          style: AppTypography.tafsirStyle(
                            fontSize: 18.0,
                            color: theme.textPrimary,
                            height: 1.9,
                          ),
                        );
                      },
                      loading: () => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: CircularProgressIndicator(color: theme.goldAccent),
                        ),
                      ),
                      error: (err, _) => Text(
                        'حدث خطأ في تحميل التفسير: $err',
                        style: TextStyle(color: theme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
