import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/utils/quran_text_cleaner.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../providers/mushaf_providers.dart';
import 'ayah_action_popover.dart';
import 'mushaf_basmala_widget.dart';
import 'mushaf_page_frame.dart';
import 'surah_header_frame_widget.dart';

class MushafPageTextView extends ConsumerWidget {
  final int pageNumber;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah>? onAyahLongPress;
  final VoidCallback? onSearchTap;
  final VoidCallback? onSettingsTap;

  const MushafPageTextView({
    super.key,
    required this.pageNumber,
    required this.onAyahTap,
    this.onAyahLongPress,
    this.onSearchTap,
    this.onSettingsTap,
  });

  void _handleAyahTap(
    BuildContext context,
    WidgetRef ref,
    Ayah ayah,
    String surahName,
    List<Ayah> pageAyahs,
  ) {
    onAyahTap(ayah);
    ref.read(selectedAyahProvider.notifier).state = ayah;

    AyahActionPopover.show(
      context,
      ayah: ayah,
      surahName: surahName,
      pageAyahs: pageAyahs,
      onDismissed: () {
        ref.read(selectedAyahProvider.notifier).state = null;
      },
    );
  }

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

        final firstAyah = ayahs.first;
        final juzNum = firstAyah.juzNumber;
        final hizbNum = firstAyah.hizbNumber;
        final primarySurahNum = firstAyah.surahNumber;

        final surahAsync = ref.watch(singleSurahProvider(primarySurahNum));
        final primarySurahName = surahAsync.when(
          data: (s) => s?.nameArabic ?? '$primarySurahNum',
          loading: () => '$primarySurahNum',
          error: (_, __) => '$primarySurahNum',
        );

        final isPageBookmarked = ref.watch(isBookmarkedProvider((firstAyah.surahNumber, firstAyah.ayahNumber)));

        // Group ayahs on this page by surahNumber to properly handle surah transitions
        final Map<int, List<Ayah>> surahGroups = {};
        for (final ayah in ayahs) {
          surahGroups.putIfAbsent(ayah.surahNumber, () => []).add(ayah);
        }

        return MushafPageFrame(
          pageNumber: pageNumber,
          surahName: primarySurahName,
          juzNumber: juzNum,
          hizbNumber: hizbNum,
          isBookmarked: isPageBookmarked,
          onSearchTap: onSearchTap,
          onSettingsTap: onSettingsTap,
          onCardsModeTap: () => context.push('/mushaf/surah/$primarySurahNum?ayah=1'),
          onHomeTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
          onToggleBookmark: () async {
            final repo = ref.read(bookmarkRepositoryProvider);
            await repo.toggleBookmark(firstAyah.surahNumber, firstAyah.ayahNumber);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isPageBookmarked
                        ? 'تمت إزالة الفاصلة من صفحة $pageNumber'
                        : 'تم حفظ فاصلة صفحة $pageNumber بنجاح',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            }
          },
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: surahGroups.entries.map((entry) {
                  final surahNum = entry.key;
                  final surahAyahs = entry.value;
                  final isFirstAyahInSurah = surahAyahs.first.ayahNumber == 1;

                  final currentSurahAsync = ref.watch(singleSurahProvider(surahNum));
                  final currentSurahName = currentSurahAsync.when(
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
                          surahName: currentSurahName,
                        ),
                        if (MushafBasmalaWidget.shouldShowForSurah(surahNum)) ...[
                          MushafBasmalaWidget(
                            surahNumber: surahNum,
                            fontSize: (settings.fontSize * 0.85).clamp(20.0, 30.0),
                          ),
                          const SizedBox(height: 2.0),
                        ],
                      ],

                      // Flowing Quranic Text
                      _buildFlowingQuranicText(
                        context: context,
                        ref: ref,
                        ayahs: surahAyahs,
                        pageAyahs: ayahs,
                        surahName: currentSurahName,
                        settings: settings,
                        selectedAyah: selectedAyah,
                        audioState: audioState,
                        targetHighlight: targetHighlight,
                        theme: theme,
                      ),

                      const SizedBox(height: 8.0),
                    ],
                  );
                }).toList(),
              ),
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

  /// Flowing Quranic text using RichText / Text.rich with UthmanicHafs font and seamless ayah end markers
  Widget _buildFlowingQuranicText({
    required BuildContext context,
    required WidgetRef ref,
    required List<Ayah> ayahs,
    required List<Ayah> pageAyahs,
    required String surahName,
    required dynamic settings,
    required Ayah? selectedAyah,
    required dynamic audioState,
    required (int, int)? targetHighlight,
    required dynamic theme,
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

      // Golden Ayah highlight on tap matching specification: Color(0xFF3D321A)
      Color? highlightColor;
      Color textColor = Colors.white;

      if (isPlaying) {
        highlightColor = const Color(0xFFD4AF37).withValues(alpha: 0.35); // Active recitation glow
        textColor = const Color(0xFFFFE082);
      } else if (isTarget) {
        highlightColor = Colors.amber.withValues(alpha: 0.40); // Deep link / search highlight
        textColor = const Color(0xFFFFE082);
      } else if (isSelected) {
        highlightColor = const Color(0xFF3D321A); // Warm golden/amber rounded background box
        textColor = const Color(0xFFFFD54F);
      }

      final cleanText = QuranTextCleaner.formatVerseText(
        surahNumber: ayah.surahNumber,
        ayahNumber: ayah.ayahNumber,
        text: ayah.textUthmani,
      );

      // Seamlessly combine verse text and ornamental ayah end marker in the same TextSpan
      textSpans.add(
        TextSpan(
          text: '$cleanText${ayah.ayahEndSymbol} ',
          style: AppTypography.quranVerseStyle(
            fontSize: settings.fontSize,
            color: textColor,
          ).copyWith(
            backgroundColor: highlightColor,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _handleAyahTap(context, ref, ayah, surahName, pageAyahs),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(children: textSpans),
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          style: AppTypography.quranVerseStyle(
            fontSize: settings.fontSize,
            color: Colors.white,
          ),
        ),

        // Optional English Translations below flowing block
        if (settings.showTranslation) ...[
          const SizedBox(height: 12.0),
          const Divider(height: 16.0, thickness: 0.5, color: Colors.white12),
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
}
