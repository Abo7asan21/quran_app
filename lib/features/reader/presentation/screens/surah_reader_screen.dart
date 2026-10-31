import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../audio/presentation/widgets/surah_download_button.dart';
import '../../domain/entities/surah.dart';
import '../providers/surah_providers.dart';
import '../widgets/ayah_card.dart';
import '../widgets/basmalah_banner.dart';
import '../widgets/mushaf_page_view.dart';
import '../widgets/reader_settings_sheet.dart';

class SurahReaderScreen extends ConsumerStatefulWidget {
  final int surahNumber;
  final int? initialAyah;

  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.initialAyah,
  });

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _hasAutoScrolled = false;
  bool _isPageViewMode = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToInitialAyah(int ayahCount) {
    if (_hasAutoScrolled || widget.initialAyah == null || widget.initialAyah! <= 1) {
      return;
    }

    _hasAutoScrolled = true;
    final ayahNum = widget.initialAyah!.clamp(1, ayahCount);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted || !_scrollController.hasClients) return;

        final double maxExtent = _scrollController.position.hasContentDimensions
            ? _scrollController.position.maxScrollExtent
            : 50000.0;
        final double targetOffset = (220.0 + (ayahNum - 1) * 165.0).clamp(0.0, maxExtent);

        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      });
    });
  }

  void _showAudioModeSelectionSheet(BuildContext context, Surah surah) {
    final theme = context.quranTheme;
    final isTablet = context.isTablet;
    final audioState = ref.read(audioPlayerProvider);
    final reciterName = audioState.currentReciter.nameArabic;

    showAdaptiveModal(
      context: context,
      backgroundColor: theme.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: isTablet
            ? BorderRadius.circular(24.0)
            : const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isTablet)
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    width: 40.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: theme.textSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                ),
              Text(
                'اختر طريقة استماع سورة ${surah.nameArabic}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.goldAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'بصوت القارئ: $reciterName',
                style: TextStyle(
                  fontSize: 13,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.stream_rounded, color: theme.goldAccent),
                ),
                title: const Text('تلاوة متواصلة (ملف كامل للسورة)'),
                subtitle: Text('تشغيل السورة كاملاً بصوت $reciterName بدون توقف'),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(audioPlayerProvider.notifier).playFullSurah(
                        surahNumber: surah.number,
                        surahName: surah.nameArabic,
                        totalAyahs: surah.ayahCount,
                      );
                },
              ),
              const Divider(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.format_list_numbered_rtl_rounded, color: theme.goldAccent),
                ),
                title: const Text('تلاوة آية بآية (مع تتبع الآيات)'),
                subtitle: const Text('الانتقال التلقائي بين الآيات وتظليل النص أثناء القراءة'),
                onTap: () {
                  Navigator.pop(context);
                  ref.read(audioPlayerProvider.notifier).playSurah(
                        surahNumber: surah.number,
                        surahName: surah.nameArabic,
                        totalAyahs: surah.ayahCount,
                      );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final surahAsync = ref.watch(singleSurahProvider(widget.surahNumber));
    final versesAsync = ref.watch(surahVersesProvider(widget.surahNumber));
    final fontSize = ref.watch(fontSizeProvider);
    final showTranslation = ref.watch(showTranslationProvider);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: surahAsync.when(
          data: (surah) => surah != null
              ? Text('سورة ${surah.nameArabic}')
              : Text('سورة ${widget.surahNumber}'),
          loading: () => Text('سورة ${widget.surahNumber}'),
          error: (_, __) => Text('سورة ${widget.surahNumber}'),
        ),
        centerTitle: true,
        actions: [
          // Full Mushaf Screen Action
          IconButton(
            icon: Icon(Icons.auto_stories_rounded, color: theme.goldAccent),
            tooltip: 'فتح شاشة المصحف الشريف الكاملة',
            onPressed: () {
              final surah = surahAsync.asData?.value;
              final page = surah?.pageNumber ?? 1;
              context.push('/reader?page=$page&surah=${widget.surahNumber}');
            },
          ),
          IconButton(
            icon: Icon(
              _isPageViewMode ? Icons.format_list_bulleted_rounded : Icons.menu_book_rounded,
              color: theme.goldAccent,
            ),
            tooltip: _isPageViewMode ? 'عرض الآيات (قائمة)' : 'عرض صفحات المصحف (604 صفحة)',
            onPressed: () {
              setState(() {
                _isPageViewMode = !_isPageViewMode;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.tune_outlined, color: theme.textPrimary),
            tooltip: 'إعدادات القراءة',
            onPressed: () {
              showAdaptiveModal(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (context) => const ReaderSettingsSheet(),
              );
            },
          ),
        ],
      ),
      body: surahAsync.when(
        data: (surah) {
          if (surah == null) {
            return Center(
              child: Text(
                'لم يتم العثور على السورة',
                style: TextStyle(color: theme.textSecondary),
              ),
            );
          }

          if (_isPageViewMode) {
            return MushafPageView(initialPage: surah.pageNumber);
          }

          return SafeArea(
            child: ResponsiveContainer(
              maxWidth: 900.0,
              child: Column(
                children: [
                  Expanded(
                    child: versesAsync.when(
                      data: (verses) {
                        _scrollToInitialAyah(verses.length);

                        return ListView.builder(
                          controller: _scrollController,
                          itemCount: verses.length + 2, // 0: Surah Header, 1: Basmalah, 2..: Ayahs
                          padding: const EdgeInsets.only(bottom: 24.0),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              // Surah Ornamental Header Banner
                              return Container(
                                width: double.infinity,
                                margin: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 4.0),
                                padding: const EdgeInsets.all(18.0),
                                decoration: BoxDecoration(
                                  color: theme.surfaceColor,
                                  borderRadius: BorderRadius.circular(16.0),
                              border: Border.all(
                                color: theme.goldAccent.withValues(alpha: 0.3),
                                width: 1.0,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  surah.nameArabic,
                                  style: AppTypography.tafsirStyle(
                                    fontSize: 30.0,
                                    color: theme.goldAccent,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  '${surah.nameEnglish} — ${surah.nameTranslation}',
                                  style: AppTypography.latinStyle(
                                    fontSize: 14.0,
                                    color: theme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8.0),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${surah.revelationTypeArabic}  •  ${surah.ayahCount} آية  •  صفحة ${surah.pageNumber}',
                                      style: TextStyle(
                                        fontSize: 12.0,
                                        color: theme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12.0),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _showAudioModeSelectionSheet(context, surah),
                                      style: TextButton.styleFrom(
                                        backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                                        foregroundColor: theme.goldAccent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                      ),
                                      icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
                                      label: Text(
                                        'استماع للسورة بالكامل',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: theme.goldAccent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SurahDownloadButton(
                                      surahNumber: surah.number,
                                      surahName: surah.nameArabic,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }

                        if (index == 1) {
                          // Decorative Basmalah Banner
                          return BasmalahBanner(surahNumber: surah.number);
                        }

                        // Ayah Item Card
                        final ayah = verses[index - 2];
                        final isTarget = widget.initialAyah == ayah.ayahNumber;

                        return AyahCard(
                          ayah: ayah,
                          surahName: surah.nameArabic,
                          fontSize: fontSize,
                          showTranslation: showTranslation,
                          totalAyahs: surah.ayahCount,
                          isTargetHighlighted: isTarget,
                        );
                      },
                    );
                  },
                  loading: () => Center(
                    child: CircularProgressIndicator(color: theme.goldAccent),
                  ),
                  error: (err, stack) => Center(
                    child: Text(
                      'خطأ أثناء تحميل الآيات: $err',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
        loading: () => Center(
          child: CircularProgressIndicator(color: theme.goldAccent),
        ),
        error: (err, stack) => Center(
          child: Text(
            'خطأ أثناء تحميل بيانات السورة: $err',
            style: TextStyle(color: theme.textSecondary),
          ),
        ),
      ),
    );
  }
}
