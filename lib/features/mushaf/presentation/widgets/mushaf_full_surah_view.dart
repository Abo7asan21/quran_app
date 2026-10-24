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

class MushafFullSurahView extends ConsumerStatefulWidget {
  final int surahNumber;
  final int? initialAyah;
  final ValueChanged<Ayah> onAyahTap;

  const MushafFullSurahView({
    super.key,
    required this.surahNumber,
    this.initialAyah,
    required this.onAyahTap,
  });

  @override
  ConsumerState<MushafFullSurahView> createState() => _MushafFullSurahViewState();
}

class _MushafFullSurahViewState extends ConsumerState<MushafFullSurahView> {
  final ScrollController _scrollController = ScrollController();
  bool _hasAutoScrolled = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _checkAutoScroll(int ayahCount) {
    if (_hasAutoScrolled || widget.initialAyah == null || widget.initialAyah! <= 1) {
      return;
    }
    _hasAutoScrolled = true;
    final targetAyah = widget.initialAyah!.clamp(1, ayahCount);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (!mounted || !_scrollController.hasClients) return;
        final maxScroll = _scrollController.position.maxScrollExtent;
        final targetOffset = (180.0 + (targetAyah - 1) * 140.0).clamp(0.0, maxScroll);
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOutCubic,
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final surahAsync = ref.watch(singleSurahProvider(widget.surahNumber));
    final ayahsAsync = ref.watch(surahVersesProvider(widget.surahNumber));
    final settings = ref.watch(mushafSettingsProvider);
    final selectedAyah = ref.watch(selectedAyahProvider);
    final audioState = ref.watch(audioPlayerProvider);
    final targetHighlight = ref.watch(highlightedAyahKeyProvider);

    return ayahsAsync.when(
      data: (ayahs) {
        if (ayahs.isEmpty) {
          return Center(
            child: Text(
              'لم يتم العثور على آيات السورة ${widget.surahNumber}',
              style: TextStyle(color: theme.textSecondary),
            ),
          );
        }

        _checkAutoScroll(ayahs.length);

        final surahName = surahAsync.when(
          data: (s) => s?.nameArabic ?? '${widget.surahNumber}',
          loading: () => '${widget.surahNumber}',
          error: (_, __) => '${widget.surahNumber}',
        );

        return Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Ornate Surah Header Frame
                SurahHeaderFrameWidget(
                  surahNumber: widget.surahNumber,
                  surahName: surahName,
                ),

                // 2. Basmala
                MushafBasmalaWidget(
                  surahNumber: widget.surahNumber,
                  fontSize: (settings.fontSize * 0.85).clamp(20.0, 34.0),
                ),
                const SizedBox(height: 12.0),

                // 3. Verses Rendering (Continuous Flow or Separate)
                if (settings.isContinuousText)
                  _buildContinuous(
                    ayahs: ayahs,
                    settings: settings,
                    theme: theme,
                    selectedAyah: selectedAyah,
                    audioState: audioState,
                    targetHighlight: targetHighlight,
                  )
                else
                  _buildSeparated(
                    ayahs: ayahs,
                    settings: settings,
                    theme: theme,
                    selectedAyah: selectedAyah,
                    audioState: audioState,
                    targetHighlight: targetHighlight,
                  ),

                const SizedBox(height: 40.0),
              ],
            ),
          ),
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(color: theme.goldAccent),
      ),
      error: (err, _) => Center(
        child: Text('خطأ: $err', style: TextStyle(color: theme.textSecondary)),
      ),
    );
  }

  Widget _buildContinuous({
    required List<Ayah> ayahs,
    required dynamic settings,
    required dynamic theme,
    required Ayah? selectedAyah,
    required dynamic audioState,
    required (int, int)? targetHighlight,
  }) {
    final spans = <InlineSpan>[];

    for (final ayah in ayahs) {
      final isSelected = selectedAyah?.surahNumber == ayah.surahNumber &&
          selectedAyah?.ayahNumber == ayah.ayahNumber;
      final isPlaying = !audioState.isFullSurahMode &&
          audioState.isPlaying &&
          audioState.currentSurahNumber == ayah.surahNumber &&
          audioState.currentAyahNumber == ayah.ayahNumber;
      final isTarget = targetHighlight != null &&
          targetHighlight.$1 == ayah.surahNumber &&
          targetHighlight.$2 == ayah.ayahNumber;

      Color? highlightColor;
      if (isPlaying) {
        highlightColor = theme.goldAccent.withValues(alpha: 0.35);
      } else if (isTarget) {
        highlightColor = Colors.amber.withValues(alpha: 0.40);
      } else if (isSelected) {
        highlightColor = theme.goldAccent.withValues(alpha: 0.18);
      }

      spans.add(
        TextSpan(
          text: ayah.textUthmani,
          style: TextStyle(backgroundColor: highlightColor),
          recognizer: TapGestureRecognizer()..onTap = () => widget.onAyahTap(ayah),
        ),
      );

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () => widget.onAyahTap(ayah),
            child: AyahOrnamentWidget(
              ayahNumber: ayah.ayahNumber,
              size: (settings.fontSize * 1.25).clamp(28.0, 48.0),
              numberColor: isPlaying ? Colors.amberAccent : theme.goldAccent,
            ),
          ),
        ),
      );

      spans.add(const TextSpan(text: ' '));
    }

    return SelectableText.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
      style: AppTypography.uthmaniStyle(
        fontSize: settings.fontSize,
        color: Colors.white,
        height: 2.15,
      ),
    );
  }

  Widget _buildSeparated({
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
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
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
            onTap: () => widget.onAyahTap(ayah),
            borderRadius: BorderRadius.circular(10.0),
            child: Row(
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
          ),
        );
      }).toList(),
    );
  }
}
