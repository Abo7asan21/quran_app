import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../domain/models/mushaf_reading_mode.dart';
import '../providers/mushaf_providers.dart';
import '../widgets/ayah_action_popover.dart';
import '../widgets/floating_audio_player_overlay.dart';
import '../widgets/microphone_recitation_sheet.dart';
import '../widgets/mushaf_full_surah_view.dart';
import '../widgets/mushaf_index_search_sheet.dart';
import '../widgets/mushaf_page_image_view.dart';
import '../widgets/mushaf_page_text_view.dart';
import '../widgets/mushaf_range_playback_sheet.dart';
import '../widgets/mushaf_reading_settings_sheet.dart';

class MushafScreen extends ConsumerStatefulWidget {
  final int? initialPage;
  final int? initialSurah;
  final int? initialAyah;

  const MushafScreen({
    super.key,
    this.initialPage,
    this.initialSurah,
    this.initialAyah,
  });

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> {
  late PageController _pageController;
  late PageController _spreadPageController;
  late int _currentPage;
  int _currentSurah = 1;
  bool _isInit = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _currentPage = (widget.initialPage ?? 1).clamp(1, 604);
    _currentSurah = (widget.initialSurah ?? 1).clamp(1, 114);
    _pageController = PageController(initialPage: _currentPage - 1);
    _spreadPageController = PageController(initialPage: (_currentPage - 1) ~/ 2);

    // If initial ayah is specified, briefly highlight it
    if (widget.initialSurah != null && widget.initialAyah != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(highlightedAyahKeyProvider.notifier).state =
            (widget.initialSurah!, widget.initialAyah!);
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            ref.read(highlightedAyahKeyProvider.notifier).state = null;
          }
        });
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      _isInit = true;
      // If no page was passed, check if there is a saved reading location
      if (widget.initialPage == null) {
        final settings = ref.read(mushafSettingsProvider);
        if (settings.lastReadPage > 1 && settings.lastReadPage <= 604) {
          setState(() {
            _currentPage = settings.lastReadPage;
            _currentSurah = settings.lastReadSurah;
          });
          _pageController.jumpToPage(_currentPage - 1);
          _spreadPageController.jumpToPage((_currentPage - 1) ~/ 2);
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _spreadPageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final pageNum = index + 1;
    setState(() {
      _currentPage = pageNum;
    });
    ref.read(mushafCurrentPageProvider.notifier).state = pageNum;
    if (_spreadPageController.hasClients) {
      _spreadPageController.jumpToPage((pageNum - 1) ~/ 2);
    }

    // Auto save last visited page
    ref.read(mushafSettingsProvider.notifier).updateLastRead(
          page: pageNum,
          surah: _currentSurah,
          ayah: 1,
        );
  }

  void _onSpreadPageChanged(int spreadIndex) {
    final pageNum = (spreadIndex * 2 + 1).clamp(1, 604);
    setState(() {
      _currentPage = pageNum;
    });
    ref.read(mushafCurrentPageProvider.notifier).state = pageNum;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(pageNum - 1);
    }

    ref.read(mushafSettingsProvider.notifier).updateLastRead(
          page: pageNum,
          surah: _currentSurah,
          ayah: 1,
        );
  }

  void _jumpToPage(int page) {
    final clamped = page.clamp(1, 604);
    setState(() {
      _currentPage = clamped;
    });
    ref.read(mushafCurrentPageProvider.notifier).state = clamped;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(clamped - 1);
    }
    if (_spreadPageController.hasClients) {
      _spreadPageController.jumpToPage((clamped - 1) ~/ 2);
    }

    ref.read(mushafSettingsProvider.notifier).updateLastRead(
          page: clamped,
          surah: _currentSurah,
          ayah: 1,
        );
  }

  void _navigateToAyah(int surah, int ayah, int page) {
    final clampedPage = page.clamp(1, 604);
    setState(() {
      _currentSurah = surah;
      _currentPage = clampedPage;
    });
    ref.read(mushafCurrentPageProvider.notifier).state = clampedPage;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(clampedPage - 1);
    }
    if (_spreadPageController.hasClients) {
      _spreadPageController.jumpToPage((clampedPage - 1) ~/ 2);
    }

    // Highlight target verse
    ref.read(highlightedAyahKeyProvider.notifier).state = (surah, ayah);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        ref.read(highlightedAyahKeyProvider.notifier).state = null;
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _onAyahTapped(Ayah ayah) {
    ref.read(selectedAyahProvider.notifier).state = ayah;

    final surahAsync = ref.read(singleSurahProvider(ayah.surahNumber));
    final surahName = surahAsync.when(
      data: (s) => s?.nameArabic ?? '${ayah.surahNumber}',
      loading: () => '${ayah.surahNumber}',
      error: (_, __) => '${ayah.surahNumber}',
    );

    AyahActionPopover.show(
      context,
      ayah: ayah,
      surahName: surahName,
      onDismissed: () {
        if (mounted) {
          ref.read(selectedAyahProvider.notifier).state = null;
        }
      },
    );
  }

  void _openAyahMenuWithPageAyahs(Ayah ayah, List<Ayah> pageAyahs) {
    ref.read(selectedAyahProvider.notifier).state = ayah;

    final surahAsync = ref.read(singleSurahProvider(ayah.surahNumber));
    final surahName = surahAsync.when(
      data: (s) => s?.nameArabic ?? '${ayah.surahNumber}',
      loading: () => '${ayah.surahNumber}',
      error: (_, __) => '${ayah.surahNumber}',
    );

    AyahActionPopover.show(
      context,
      ayah: ayah,
      surahName: surahName,
      pageAyahs: pageAyahs,
      onDismissed: () {
        if (mounted) {
          ref.read(selectedAyahProvider.notifier).state = null;
        }
      },
    );
  }

  Future<void> _togglePageBookmark(List<Ayah> pageAyahs, bool isPageBookmarked) async {
    if (pageAyahs.isEmpty) return;
    final firstAyah = pageAyahs.first;
    final repo = ref.read(bookmarkRepositoryProvider);
    await repo.toggleBookmark(firstAyah.surahNumber, firstAyah.ayahNumber);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPageBookmarked
                ? 'تمت إزالة الفاصلة من صفحة $_currentPage'
                : 'تم حفظ فاصلة صفحة $_currentPage بنجاح',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _openRangePlaybackSheet(Ayah ayah, String surahName) {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MushafRangePlaybackSheet(
        initialSurah: ayah.surahNumber,
        initialSurahName: surahName,
        initialAyah: ayah.ayahNumber,
      ),
    );
  }

  void _openIndexAndSearchSheet() {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MushafIndexSearchSheet(
        onNavigateToPage: _jumpToPage,
        onNavigateToAyah: _navigateToAyah,
      ),
    );
  }

  void _openReadingSettingsSheet() {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MushafReadingSettingsSheet(
        onJumpToPage: _jumpToPage,
        onOpenRandomLocation: () {
          final randomPage = math.Random().nextInt(604) + 1;
          _jumpToPage(randomPage);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('انتقال إلى صفحة عشوائية: $randomPage'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _openMicrophoneSheet() {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const MicrophoneRecitationSheet(),
    );
  }

  String _formatArabicNumber(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((ch) {
      final digit = int.tryParse(ch);
      return digit != null ? arabicDigits[digit] : ch;
    }).join();
  }

  String _formatHizbInfo(int hizb, int rub) {
    final quarterInHizb = rub > 4 ? (((rub - 1) % 4) + 1) : rub;
    final hizbStr = 'الحزب ${_formatArabicNumber(hizb)}';
    switch (quarterInHizb) {
      case 2:
        return '$hizbStr (ربع)';
      case 3:
        return '$hizbStr (نصف)';
      case 4:
        return '$hizbStr (ثلاثة أرباع)';
      default:
        return hizbStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final settings = ref.watch(mushafSettingsProvider);
    final isMadinahMode = settings.readingMode == MushafReadingMode.madinahPages;
    final isTwoPageSpread = settings.isTwoPageDisplay ||
        (context.isLandscape && (context.isTablet || context.screenWidth >= 720));
    final isFocusMode = settings.isFocusMode || (isMadinahMode && !_showControls);
    final pageAyahsAsync = ref.watch(mushafPageAyahsProvider(_currentPage));
    final pageAyahs = pageAyahsAsync.asData?.value ?? [];

    final bookmarksAsync = ref.watch(bookmarksStreamProvider);
    final isPageBookmarked = bookmarksAsync.when(
      data: (bookmarks) => pageAyahs.any(
        (ayah) => bookmarks.any(
          (b) => b.surahNumber == ayah.surahNumber && b.ayahNumber == ayah.ayahNumber,
        ),
      ),
      loading: () => false,
      error: (_, __) => false,
    );

    final surahNum = pageAyahs.isNotEmpty ? pageAyahs.first.surahNumber : _currentSurah;
    final juzNum = pageAyahs.isNotEmpty ? pageAyahs.first.juzNumber : 1;
    final hizbNum = pageAyahs.isNotEmpty ? pageAyahs.first.hizbNumber : 1;
    final rubNum = pageAyahs.isNotEmpty ? pageAyahs.first.rubNumber : 1;

    final surahAsync = ref.watch(singleSurahProvider(surahNum));
    final surahName = surahAsync.when(
      data: (s) => s?.nameArabic ?? '$surahNum',
      loading: () => '$surahNum',
      error: (_, __) => '$surahNum',
    );

    if (isMadinahMode) {
      // --- MODE 3: AUTHENTIC MADINAH MUSHAF EXPERIENCE (Matching Ayah App) ---
      return Scaffold(
        backgroundColor: const Color(0xFFF7F4EB), // Authentic warm Madinah Mushaf paper cream
        body: SafeArea(
          top: !isFocusMode,
          bottom: !isFocusMode,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. High-Resolution Authentic Mushaf PageView (Single Page vs Two-Page Spread)
              isTwoPageSpread
                  ? Directionality(
                      textDirection: TextDirection.ltr,
                      child: PageView.builder(
                        controller: _spreadPageController,
                        itemCount: 302,
                        reverse: true, // natural RTL swipe: swipe left advances to next spread
                        onPageChanged: _onSpreadPageChanged,
                        itemBuilder: (context, spreadIndex) {
                          final leftPage = ((spreadIndex + 1) * 2).clamp(1, 604);
                          final rightPage = (leftPage - 1).clamp(1, 604);
                          return Directionality(
                            textDirection: TextDirection.rtl, // First child on Right (N-1), second on Left (N)
                            child: Row(
                              children: [
                                // Right Page: Page N-1
                                Expanded(
                                  child: Center(
                                    child: AspectRatio(
                                      aspectRatio: 0.66,
                                      child: MushafPageImageView(
                                        pageNumber: rightPage,
                                        onAyahTap: _onAyahTapped,
                                        onAyahLongPress: (ayah) => _openAyahMenuWithPageAyahs(ayah, pageAyahs),
                                        onToggleControls: _toggleControls,
                                      ),
                                    ),
                                  ),
                                ),
                                // Elegant central spine shadow divider
                                Container(
                                  width: 2.0,
                                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                                  decoration: BoxDecoration(
                                    color: Colors.brown.withValues(alpha: 0.22),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.08),
                                        blurRadius: 4.0,
                                      ),
                                    ],
                                  ),
                                ),
                                // Left Page: Page N
                                Expanded(
                                  child: Center(
                                    child: AspectRatio(
                                      aspectRatio: 0.66,
                                      child: MushafPageImageView(
                                        pageNumber: leftPage,
                                        onAyahTap: _onAyahTapped,
                                        onAyahLongPress: (ayah) => _openAyahMenuWithPageAyahs(ayah, pageAyahs),
                                        onToggleControls: _toggleControls,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  : Directionality(
                      textDirection: TextDirection.ltr,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: 604,
                        reverse: true, // natural RTL swipe: swipe left advances to next page
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) {
                          final pageNum = index + 1;
                          return MushafPageImageView(
                            pageNumber: pageNum,
                            onAyahTap: _onAyahTapped,
                            onAyahLongPress: (ayah) => _openAyahMenuWithPageAyahs(ayah, pageAyahs),
                            onToggleControls: _toggleControls,
                          );
                        },
                      ),
                    ),

              // 2. Top App Bar (Deep Islamic Teal `#185C46`, Matching Image 2)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeInOut,
                top: _showControls ? 0 : -80.0,
                left: 0,
                right: 0,
                child: Container(
                  height: 56.0,
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  decoration: const BoxDecoration(
                    color: Color(0xFF185C46), // Deep Islamic Teal/Green
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4.0,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Right-aligned: Back button & Surah Name + Juz Title
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: Colors.white,
                                size: 19.0,
                              ),
                              tooltip: 'رجوع',
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              },
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              'سورة $surahName، الجزء ${_formatArabicNumber(juzNum)}',
                              style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),

                        // Left-aligned actions: Switch to Cards, Search & Bookmark Toggle
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.format_list_bulleted_rounded, color: Colors.white, size: 22.0),
                              tooltip: 'الانتقال إلى وضع البطاقات',
                              onPressed: () {
                                ref.read(readerViewModeProvider.notifier).state = ReaderViewMode.cards;
                                context.push('/mushaf/surah/$_currentSurah?ayah=1');
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.search_rounded, color: Colors.white, size: 24.0),
                              tooltip: 'البحث في القرآن الكريم',
                              onPressed: _openIndexAndSearchSheet,
                            ),
                            IconButton(
                              icon: Icon(
                                isPageBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                color: isPageBookmarked ? const Color(0xFFFFD700) : Colors.white,
                                size: 24.0,
                              ),
                              tooltip: isPageBookmarked ? 'إزالة الفاصلة' : 'حفظ فاصلة للصفحة',
                              onPressed: () => _togglePageBookmark(pageAyahs, isPageBookmarked),
                            ),
                            IconButton(
                              icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 22.0),
                              tooltip: 'إعدادات القراءة',
                              onPressed: _openReadingSettingsSheet,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Bottom Controls Bar (Deep Islamic Teal `#185C46`, Slider & Page badge)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeInOut,
                bottom: _showControls ? 0 : -145.0,
                left: 0,
                right: 0,
                child: Container(
                  height: 106.0,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  decoration: const BoxDecoration(
                    color: Color(0xFF185C46), // Deep Islamic Teal/Green
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6.0,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Quick Page Slider (1 to 604)
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: const Color(0xFFE2C98A),
                            inactiveTrackColor: Colors.white24,
                            thumbColor: Colors.white,
                            overlayColor: const Color(0xFFE2C98A).withValues(alpha: 0.2),
                            trackHeight: 3.5,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
                          ),
                          child: SizedBox(
                            height: 32.0,
                            child: Slider(
                              value: _currentPage.toDouble().clamp(1.0, 604.0),
                              min: 1.0,
                              max: 604.0,
                              divisions: 603,
                              onChanged: (val) {
                                setState(() {
                                  _currentPage = val.round();
                                });
                              },
                              onChangeEnd: (val) {
                                _jumpToPage(val.round());
                              },
                            ),
                          ),
                        ),

                        // Info row: Hizb/Quarter, Page Badge, Page Chevrons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Hizb & Quarter info
                            Text(
                              _formatHizbInfo(hizbNum, rubNum),
                              style: const TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),

                            // Center refined Page Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: const Color(0xFFE2C98A).withValues(alpha: 0.5),
                                  width: 1.0,
                                ),
                              ),
                              child: Text(
                                isTwoPageSpread
                                    ? 'صفحتا ${_formatArabicNumber(((_currentPage - 1) ~/ 2) * 2 + 1)} - ${_formatArabicNumber((((_currentPage - 1) ~/ 2) * 2 + 2).clamp(1, 604))}'
                                    : 'صفحة ${_formatArabicNumber(_currentPage)}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE2C98A),
                                ),
                              ),
                            ),

                            // Chevrons for Previous/Next Page
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
                                  tooltip: 'الصفحة السابقة',
                                  onPressed: _currentPage > 1
                                      ? () => _jumpToPage(isTwoPageSpread
                                          ? math.max(1, _currentPage - 2)
                                          : _currentPage - 1)
                                      : null,
                                ),
                                const SizedBox(width: 12.0),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 28),
                                  tooltip: 'الصفحة التالية',
                                  onPressed: _currentPage < 604
                                      ? () => _jumpToPage(isTwoPageSpread
                                          ? math.min(604, _currentPage + 2)
                                          : _currentPage + 1)
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 4. Dedicated Overlay: Draggable Floating Audio Player
              FloatingAudioPlayerOverlay(
                onOpenAudioSettings: () {
                  final firstAyah = pageAyahs.firstOrNull;
                  _openRangePlaybackSheet(
                    firstAyah ??
                        Ayah(
                          id: 1,
                          surahNumber: _currentSurah,
                          ayahNumber: 1,
                          textUthmani: '',
                          textSimple: '',
                          pageNumber: _currentPage,
                          juzNumber: 1,
                        ),
                    surahName,
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    // --- MODES 1 & 2: TEXT & FULL SURAH VIEW ---
    final showOuterToolbars = !isFocusMode && settings.readingMode != MushafReadingMode.decoratedText;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0E), // High contrast dark Mushaf canvas
      body: SafeArea(
        top: !isFocusMode,
        bottom: !isFocusMode,
        child: Stack(
          children: [
            // 1. Quran Reading Surface
            Column(
              children: [
                // Top spacing when toolbar is visible
                if (showOuterToolbars) const SizedBox(height: 56.0),

                // Main Reading Area based on reading mode
                Expanded(
                  child: settings.readingMode == MushafReadingMode.fullSurah
                      ? MushafFullSurahView(
                          surahNumber: _currentSurah,
                          initialAyah: widget.initialAyah,
                          onAyahTap: _onAyahTapped,
                        )
                      : isTwoPageSpread
                          ? Directionality(
                              textDirection: TextDirection.rtl,
                              child: PageView.builder(
                                controller: _spreadPageController,
                                itemCount: 302,
                                onPageChanged: _onSpreadPageChanged,
                                itemBuilder: (context, spreadIndex) {
                                  final leftPage = ((spreadIndex + 1) * 2).clamp(1, 604);
                                  final rightPage = (leftPage - 1).clamp(1, 604);
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: MushafPageTextView(
                                          pageNumber: rightPage,
                                          onAyahTap: _onAyahTapped,
                                          onSearchTap: _openIndexAndSearchSheet,
                                          onSettingsTap: _openReadingSettingsSheet,
                                        ),
                                      ),
                                      Container(
                                        width: 1.0,
                                        margin: const EdgeInsets.symmetric(vertical: 16.0),
                                        color: Colors.white24,
                                      ),
                                      Expanded(
                                        child: MushafPageTextView(
                                          pageNumber: leftPage,
                                          onAyahTap: _onAyahTapped,
                                          onSearchTap: _openIndexAndSearchSheet,
                                          onSettingsTap: _openReadingSettingsSheet,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            )
                          : Directionality(
                              textDirection: TextDirection.rtl, // RTL: Right to Left PageView
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: 604,
                                onPageChanged: _onPageChanged,
                                itemBuilder: (context, index) {
                                  final pageNum = index + 1;
                                  return MushafPageTextView(
                                    pageNumber: pageNum,
                                    onAyahTap: _onAyahTapped,
                                    onSearchTap: _openIndexAndSearchSheet,
                                    onSettingsTap: _openReadingSettingsSheet,
                                  );
                                },
                              ),
                            ),
                ),

                // Bottom spacing when footer is visible
                if (showOuterToolbars) const SizedBox(height: 48.0),
              ],
            ),

            // 2. Top Liquid Glass Compact Toolbar
            if (showOuterToolbars)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                    child: Container(
                      height: 54.0,
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.70),
                        border: Border(
                          bottom: BorderSide(
                            color: theme.goldAccent.withValues(alpha: 0.25),
                            width: 1.0,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Left actions: Home & Index/Search
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.home_outlined, color: Colors.white, size: 22),
                                tooltip: 'الرئيسية',
                                onPressed: () {
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go('/');
                                  }
                                },
                              ),
                              IconButton(
                                icon: Icon(Icons.menu_book_rounded, color: theme.goldAccent, size: 22),
                                tooltip: 'الفهرس والبحث',
                                onPressed: _openIndexAndSearchSheet,
                              ),
                              IconButton(
                                icon: const Icon(Icons.format_list_bulleted_rounded, color: Colors.white, size: 22),
                                tooltip: 'الانتقال إلى وضع البطاقات',
                                onPressed: () {
                                  ref.read(readerViewModeProvider.notifier).state = ReaderViewMode.cards;
                                  context.push('/mushaf/surah/$_currentSurah?ayah=1');
                                },
                              ),
                            ],
                          ),

                          // Center Surah & Juz Discreet Indicator
                          Text(
                            'سورة $surahName  •  الجزء ${_formatArabicNumber(juzNum)}',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: theme.goldAccent,
                            ),
                          ),

                          // Right actions: Mic, Audio range, Settings
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.mic_none_rounded, color: Colors.white, size: 22),
                                tooltip: 'التلاوة بالمايكروفون',
                                onPressed: _openMicrophoneSheet,
                              ),
                              IconButton(
                                icon: Icon(Icons.headset_rounded, color: theme.goldAccent, size: 22),
                                tooltip: 'استماع وتحديد النطاق',
                                onPressed: () {
                                  final firstAyah = pageAyahs.firstOrNull;
                                  _openRangePlaybackSheet(
                                    firstAyah ??
                                        Ayah(
                                          id: 1,
                                          surahNumber: _currentSurah,
                                          ayahNumber: 1,
                                          textUthmani: '',
                                          textSimple: '',
                                          pageNumber: _currentPage,
                                          juzNumber: 1,
                                        ),
                                    surahName,
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
                                tooltip: 'إعدادات القراءة',
                                onPressed: _openReadingSettingsSheet,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 3. Bottom Discreet Liquid Glass Page Indicator & Controls
            if (showOuterToolbars)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                    child: Container(
                      height: 46.0,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.70),
                        border: Border(
                          top: BorderSide(
                            color: theme.goldAccent.withValues(alpha: 0.25),
                            width: 1.0,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Previous Page Button
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.chevron_left_rounded, color: Colors.white70, size: 28),
                            tooltip: 'الصفحة السابقة',
                            onPressed: _currentPage > 1 ? () => _jumpToPage(_currentPage - 1) : null,
                          ),

                          // Center Page Number Pill (Tapping opens direct page jump)
                          GestureDetector(
                            onTap: _openReadingSettingsSheet,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: theme.goldAccent.withValues(alpha: 0.4),
                                  width: 1.0,
                                ),
                              ),
                              child: Text(
                                '—  صفحة ${_formatArabicNumber(_currentPage)}  —',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: theme.goldAccent,
                                ),
                              ),
                            ),
                          ),

                          // Next Page Button
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 28),
                            tooltip: 'الصفحة التالية',
                            onPressed: _currentPage < 604 ? () => _jumpToPage(_currentPage + 1) : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // 4. Focus Mode Exit Button (Floating when Focus Mode is active)
            if (isFocusMode)
              Positioned(
                top: 16,
                right: 16,
                child: FloatingActionButton.small(
                  backgroundColor: Colors.black87,
                  foregroundColor: theme.goldAccent,
                  tooltip: 'إلغاء وضع التركيز وإظهار الأدوات',
                  onPressed: () => ref.read(mushafSettingsProvider.notifier).toggleFocusMode(),
                  child: const Icon(Icons.fullscreen_exit_rounded),
                ),
              ),

            // 5. Dedicated Overlay: Draggable Floating Audio Player
            FloatingAudioPlayerOverlay(
              onOpenAudioSettings: () {
                final firstAyah = pageAyahs.firstOrNull;
                _openRangePlaybackSheet(
                  firstAyah ??
                      Ayah(
                        id: 1,
                        surahNumber: _currentSurah,
                        ayahNumber: 1,
                        textUthmani: '',
                        textSimple: '',
                        pageNumber: _currentPage,
                        juzNumber: 1,
                      ),
                  surahName,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
