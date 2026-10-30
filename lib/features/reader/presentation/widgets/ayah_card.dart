import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../../core/utils/quran_text_cleaner.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../domain/entities/ayah.dart';
import 'ayah_action_sheet.dart';

class AyahCard extends ConsumerWidget {
  final Ayah ayah;
  final String surahName;
  final double fontSize;
  final bool showTranslation;
  final int totalAyahs;
  final bool isTargetHighlighted;

  const AyahCard({
    super.key,
    required this.ayah,
    required this.surahName,
    required this.fontSize,
    required this.showTranslation,
    this.totalAyahs = 114,
    this.isTargetHighlighted = false,
  });

  void _openActionSheet(BuildContext context) {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AyahActionSheet(
        ayah: ayah,
        surahName: surahName,
      ),
    );
  }

  String _getFormattedUthmaniText() {
    return QuranTextCleaner.formatVerseText(
      surahNumber: ayah.surahNumber,
      ayahNumber: ayah.ayahNumber,
      text: ayah.textUthmani,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final isBookmarked = ref.watch(isBookmarkedProvider((ayah.surahNumber, ayah.ayahNumber)));
    final audioState = ref.watch(audioPlayerProvider);

    final isPlayingThisAyah = audioState.hasActiveAudio &&
        audioState.currentSurahNumber == ayah.surahNumber &&
        audioState.currentAyahNumber == ayah.ayahNumber;

    final bool isHighlighted = isPlayingThisAyah || isTargetHighlighted;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: isHighlighted
            ? theme.goldAccent.withValues(alpha: 0.15)
            : theme.cardColor,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: isHighlighted
              ? theme.goldAccent
              : (isBookmarked ? theme.goldAccent.withValues(alpha: 0.6) : theme.borderColor),
          width: isHighlighted ? 2.0 : (isBookmarked ? 1.5 : 1.0),
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: theme.goldAccent.withValues(alpha: 0.25),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onLongPress: () => _openActionSheet(context),
          borderRadius: BorderRadius.circular(14.0),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Ayah Number Badge & Action Items
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Ayah Number Badge + Live Playing Indicator
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                          decoration: BoxDecoration(
                            color: theme.goldAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Text(
                            'آية ${ayah.ayahNumber}',
                            style: TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                              color: theme.goldAccent,
                            ),
                          ),
                        ),
                        if (isPlayingThisAyah) ...[
                          const SizedBox(width: 8.0),
                          Icon(
                            audioState.isPlaying
                                ? Icons.graphic_eq_rounded
                                : Icons.pause_circle_filled_rounded,
                            size: 18.0,
                            color: theme.goldAccent,
                          ),
                        ],
                      ],
                    ),

                    // Quick Action Buttons (Audio Play, Copy, Bookmark, More Menu)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            isPlayingThisAyah && audioState.isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                            size: 22.0,
                            color: isPlayingThisAyah ? theme.goldAccent : theme.textSecondary,
                          ),
                          tooltip: 'استماع للآية',
                          onPressed: () {
                            if (isPlayingThisAyah) {
                              ref.read(audioPlayerProvider.notifier).togglePlayPause();
                            } else {
                              ref.read(audioPlayerProvider.notifier).playAyah(
                                    surahNumber: ayah.surahNumber,
                                    surahName: surahName,
                                    ayahNumber: ayah.ayahNumber,
                                    totalAyahs: totalAyahs,
                                  );
                            }
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.copy_rounded, size: 18.0, color: theme.textSecondary),
                          tooltip: 'نسخ الآية',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: '${ayah.textUthmani} [$surahName: ${ayah.ayahNumber}]'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ الآية إلى الحافظة'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            size: 20.0,
                            color: isBookmarked ? theme.goldAccent : theme.textSecondary,
                          ),
                          tooltip: isBookmarked ? 'إزالة الفاصلة' : 'حفظ الفاصلة',
                          onPressed: () async {
                            final repo = ref.read(bookmarkRepositoryProvider);
                            await repo.toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isBookmarked ? 'تمت إزالة الفاصلة' : 'تم حفظ الآية في الفواصل',
                                  ),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.more_vert_rounded, size: 18.0, color: theme.textSecondary),
                          tooltip: 'خيارات أكثر',
                          onPressed: () => _openActionSheet(context),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12.0),

                // Middle: Uthmani Text with line height >= 2.1 & End Symbol
                Container(
                  width: double.infinity,
                  alignment: Alignment.centerRight,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _getFormattedUthmaniText(),
                          style: AppTypography.uthmaniStyle(
                            fontSize: fontSize,
                            color: theme.textPrimary,
                            height: 2.1,
                          ),
                        ),
                        TextSpan(
                          text: ayah.ayahEndSymbol,
                          style: TextStyle(
                            fontSize: fontSize * 0.85,
                            color: theme.goldAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                  ),
                ),

                // Bottom: English Translation (Conditional)
                if (showTranslation && ayah.textEnglish != null && ayah.textEnglish!.isNotEmpty) ...[
                  const SizedBox(height: 14.0),
                  Divider(color: theme.borderColor.withValues(alpha: 0.6), height: 1.0),
                  const SizedBox(height: 10.0),
                  Text(
                    ayah.textEnglish!,
                    style: AppTypography.latinStyle(
                      fontSize: fontSize * 0.55 < 13.0 ? 13.0 : fontSize * 0.55,
                      color: theme.textSecondary,
                      fontWeight: FontWeight.normal,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
