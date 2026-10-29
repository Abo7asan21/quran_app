import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../providers/mushaf_providers.dart';
import 'ayah_ornament_widget.dart';
import 'mushaf_basmala_widget.dart';
import 'surah_header_frame_widget.dart';

class MushafPageTextView extends ConsumerWidget {
  final int pageNumber;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah>? onAyahLongPress;

  const MushafPageTextView({
    super.key,
    required this.pageNumber,
    required this.onAyahTap,
    this.onAyahLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final pageAyahsAsync = ref.watch(mushafPageAyahsProvider(pageNumber));
    final settings = ref.watch(mushafSettingsProvider);
    final selectedAyah = ref.watch(selectedAyahProvider);
    final audioState = ref.watch(audioPlayerProvider);
    final targetHighlight = ref.watch(highlightedAyahKeyProvider);

    return pageAyahsAsync.when(
      data: (ayahs) {
        if (ayahs.isEmpty) {
          return Center(
            child: Text(
              'لا توجد آيات في هذه الصفحة ($pageNumber)',
              style: TextStyle(color: theme.textSecondary),
            ),
          );
        }

        // Group ayahs on this page by surahNumber to properly handle surah transitions
        final Map<int, List<Ayah>> surahGroups = {};
        for (final ayah in ayahs) {
          surahGroups.putIfAbsent(ayah.surahNumber, () => []).add(ayah);
        }

        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: surahGroups.entries.map((entry) {
                final surahNum = entry.key;
                final surahAyahs = entry.value;
                final isFirstAyahInSurah = surahAyahs.first.ayahNumber == 1;

                final surahAsync = ref.watch(singleSurahProvider(surahNum));
                final surahName = surahAsync.when(
                  data: (s) => s?.nameArabic ?? '$surahNum',
                  loading: () => '$surahNum',
                  error: (_, __) => '$surahNum',
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Surah Header & Basmala if this page begins a new Surah
                    if (isFirstAyahInSurah) ...[
                      SurahHeaderFrameWidget(
                        surahNumber: surahNum,
                        surahName: surahName,
                      ),
                      if (MushafBasmalaWidget.shouldShowForSurah(surahNum)) ...[
                        MushafBasmalaWidget(
                          surahNumber: surahNum,
                          fontSize: (settings.fontSize * 0.85).clamp(20.0, 32.0),
                        ),
                        const SizedBox(height: 6.0),
                      ],
                    ],

                    // Verses rendering: Continuous text vs Separate line mode
                    if (settings.isContinuousText)
                      _buildContinuousTextView(
                        context: context,
                        ayahs: surahAyahs,
                        settings: settings,
                        theme: theme,
                        selectedAyah: selectedAyah,
                        audioState: audioState,
                        targetHighlight: targetHighlight,
                      )
                    else
                      _buildSeparatedLinesView(
                        context: context,
                        ayahs: surahAyahs,
                        settings: settings,
                        theme: theme,
                        selectedAyah: selectedAyah,
                        audioState: audioState,
                        targetHighlight: targetHighlight,
                      ),

                    const SizedBox(height: 16.0),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
      loading: () => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: theme.goldAccent),
            const SizedBox(height: 12),
            Text(
              'جاري تحميل نص الصفحة $pageNumber...',
              style: TextStyle(color: theme.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
      error: (err, _) => Center(
        child: Text(
          'تعذر تحميل الآيات: $err',
          style: TextStyle(color: theme.textSecondary),
        ),
      ),
    );
  }

  /// Mode 1: Continuous flowing text with natural word wrapping across lines
  Widget _buildContinuousTextView({
    required BuildContext context,
    required List<Ayah> ayahs,
    required dynamic settings,
    required dynamic theme,
    required Ayah? selectedAyah,
    required dynamic audioState,
    required (int, int)? targetHighlight,
  }) {
    final textSpans = <InlineSpan>[];

    for (int i = 0; i < ayahs.length; i++) {
      final ayah = ayahs[i];
      final isSelected = selectedAyah?.surahNumber == ayah.surahNumber &&
          selectedAyah?.ayahNumber == ayah.ayahNumber;
      final isPlaying = !audioState.isFullSurahMode &&
          audioState.isPlaying &&
          audioState.currentSurahNumber == ayah.surahNumber &&
          audioState.currentAyahNumber == ayah.ayahNumber;
      final isTarget = targetHighlight != null &&
          targetHighlight.$1 == ayah.surahNumber &&
          targetHighlight.$2 == ayah.ayahNumber;

      // Highlighting background color
      Color? highlightColor;
      if (isPlaying) {
        highlightColor = theme.goldAccent.withValues(alpha: 0.35); // Active recitation glow
      } else if (isTarget) {
        highlightColor = Colors.amber.withValues(alpha: 0.40); // Deep link / search result highlight
      } else if (isSelected) {
        highlightColor = theme.goldAccent.withValues(alpha: 0.18); // Selected ayah
      }

      // Verse Text Span (tappable words)
      textSpans.add(
        TextSpan(
          text: ayah.textUthmani,
          style: TextStyle(
            backgroundColor: highlightColor,
          ),
          recognizer: TapGestureRecognizer()..onTap = () => onAyahTap(ayah),
        ),
      );

      // Ornamental Ayah Number Separator
      textSpans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () => onAyahTap(ayah),
            child: AyahOrnamentWidget(
              ayahNumber: ayah.ayahNumber,
              size: (settings.fontSize * 0.95).clamp(22.0, 32.0),
              numberColor: isPlaying ? Colors.amberAccent : theme.goldAccent,
            ),
          ),
        ),
      );

      // Spacing
      textSpans.add(const TextSpan(text: ' '));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(children: textSpans),
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          style: AppTypography.uthmaniStyle(
            fontSize: settings.fontSize,
            color: Colors.white, // Crisp white / slightly ivory Quran text on black
            height: 2.15, // Line height >= 2.1 prevents diacritic clipping
          ),
        ),

        // Optional English Translations below flowing block
        if (settings.showTranslation) ...[
          const SizedBox(height: 12.0),
          const Divider(height: 16.0, thickness: 0.5),
          ...ayahs.map(
            (ayah) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                '${ayah.ayahNumber}. ${ayah.textEnglish ?? ''}',
                textDirection: TextDirection.ltr,
                style: AppTypography.latinStyle(
                  fontSize: 13.5,
                  color: theme.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Mode 2: Separated lines / paragraphs for each ayah
  Widget _buildSeparatedLinesView({
    required BuildContext context,
    required List<Ayah> ayahs,
    required dynamic settings,
    required dynamic theme,
    required Ayah? selectedAyah,
    required dynamic audioState,
    required (int, int)? targetHighlight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: ayahs.map((ayah) {
        final isSelected = selectedAyah?.surahNumber == ayah.surahNumber &&
            selectedAyah?.ayahNumber == ayah.ayahNumber;
        final isPlaying = !audioState.isFullSurahMode &&
            audioState.isPlaying &&
            audioState.currentSurahNumber == ayah.surahNumber &&
            audioState.currentAyahNumber == ayah.ayahNumber;
        final isTarget = targetHighlight != null &&
            targetHighlight.$1 == ayah.surahNumber &&
            targetHighlight.$2 == ayah.ayahNumber;

        Color? backgroundColor;
        if (isPlaying) {
          backgroundColor = theme.goldAccent.withValues(alpha: 0.28);
        } else if (isTarget) {
          backgroundColor = Colors.amber.withValues(alpha: 0.35);
        } else if (isSelected) {
          backgroundColor = theme.goldAccent.withValues(alpha: 0.15);
        }

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.transparent,
            borderRadius: BorderRadius.circular(10.0),
            border: (isPlaying || isTarget || isSelected)
                ? Border.all(
                    color: isPlaying ? theme.goldAccent : Colors.amber.withValues(alpha: 0.6),
                    width: 1.0,
                  )
                : null,
          ),
          child: InkWell(
            onTap: () => onAyahTap(ayah),
            onLongPress: onAyahLongPress != null ? () => onAyahLongPress!(ayah) : null,
            borderRadius: BorderRadius.circular(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        ayah.textUthmani,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.uthmaniStyle(
                          fontSize: settings.fontSize,
                          color: Colors.white,
                          height: 2.15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    AyahOrnamentWidget(
                      ayahNumber: ayah.ayahNumber,
                      size: (settings.fontSize * 1.25).clamp(28.0, 48.0),
                      numberColor: isPlaying ? Colors.amberAccent : theme.goldAccent,
                    ),
                  ],
                ),
                if (settings.showTranslation && ayah.textEnglish != null) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    ayah.textEnglish!,
                    textDirection: TextDirection.ltr,
                    style: AppTypography.latinStyle(
                      fontSize: 13.5,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
