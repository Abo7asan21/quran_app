import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/design_system/app_typography.dart';
import '../providers/surah_providers.dart';

final pageAyahsProvider = FutureProvider.family<List<AyahData>, int>((ref, pageNumber) async {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.ayahs)
        ..where((t) => t.pageNumber.equals(pageNumber))
        ..orderBy([(t) => OrderingTerm.asc(t.ayahNumber)]))
      .get();
});

class MushafPageView extends ConsumerStatefulWidget {
  final int initialPage;
  final ValueChanged<int>? onPageChanged;

  const MushafPageView({
    super.key,
    required this.initialPage,
    this.onPageChanged,
  });

  @override
  ConsumerState<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends ConsumerState<MushafPageView> {
  late final PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, 604);
    _pageController = PageController(initialPage: _currentPage - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _formatArabicNumber(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((ch) {
      final digit = int.tryParse(ch);
      return digit != null ? arabicDigits[digit] : ch;
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return Directionality(
      textDirection: TextDirection.rtl, // RTL: Page 1 on right, swipe left advances
      child: PageView.builder(
        controller: _pageController,
        itemCount: 604,
        onPageChanged: (index) {
          final pageNum = index + 1;
          setState(() {
            _currentPage = pageNum;
          });
          widget.onPageChanged?.call(pageNum);
        },
        itemBuilder: (context, index) {
          final pageNumber = index + 1;
          final pageFormatted3 = pageNumber.toString().padLeft(3, '0');
          // Primary: King Saud University Ayat Quran Page repository
          final ksuUrl = 'https://quran.ksu.edu.sa/images/ayat/page_$pageFormatted3.png';

          final pageAyahsAsync = ref.watch(pageAyahsProvider(pageNumber));

          return Container(
            color: theme.backgroundColor,
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
            child: Column(
              children: [
                // 1. Ornate Page Top Header (Surah & Juz)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: theme.surfaceColor,
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(
                      color: theme.goldAccent.withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                  child: pageAyahsAsync.when(
                    data: (ayahs) {
                      final juzNum = ayahs.isNotEmpty ? ayahs.first.juzNumber : 1;
                      final surahNum = ayahs.isNotEmpty ? ayahs.first.surahNumber : 1;
                      final surahAsync = ref.watch(singleSurahProvider(surahNum));

                      final surahName = surahAsync.when(
                        data: (s) => s != null ? 'سورة ${s.nameArabic}' : 'سورة $surahNum',
                        loading: () => 'سورة $surahNum',
                        error: (_, __) => 'سورة $surahNum',
                      );

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            surahName,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: theme.goldAccent,
                            ),
                          ),
                          Text(
                            'الجزء ${_formatArabicNumber(juzNum)}',
                            style: TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w600,
                              color: theme.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('المصحف الشريف', style: TextStyle(color: theme.goldAccent, fontSize: 13)),
                        Text('صفحة $pageNumber', style: TextStyle(color: theme.textSecondary, fontSize: 13)),
                      ],
                    ),
                    error: (_, __) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('المصحف الشريف', style: TextStyle(color: theme.goldAccent, fontSize: 13)),
                        Text('صفحة $pageNumber', style: TextStyle(color: theme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 6.0),

                // 2. Mushaf Page Body with Golden Frame
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.surfaceColor,
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(
                        color: theme.goldAccent.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13.0),
                      child: InteractiveViewer(
                        maxScale: 2.5,
                        minScale: 1.0,
                        child: Image.network(
                          ksuUrl,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    color: theme.goldAccent,
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded /
                                            (loadingProgress.expectedTotalBytes ?? 1)
                                        : null,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'جاري تحميل صفحة $pageNumber...',
                                    style: TextStyle(fontSize: 12.5, color: theme.textSecondary),
                                  ),
                                ],
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            // Fallback when offline: render authentic Uthmani Ayahs from local database!
                            return pageAyahsAsync.when(
                              data: (ayahs) {
                                if (ayahs.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'صفحة $pageNumber',
                                      style: TextStyle(color: theme.textSecondary),
                                    ),
                                  );
                                }
                                return SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
                                  child: Column(
                                    children: [
                                      Text(
                                        ayahs.map((a) => '${a.textUthmani} ﴿${_formatArabicNumber(a.ayahNumber)}﴾').join(' '),
                                        textAlign: TextAlign.justify,
                                        style: AppTypography.uthmaniStyle(
                                          fontSize: 22.0,
                                          color: theme.textPrimary,
                                          height: 2.1,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              loading: () => Center(child: CircularProgressIndicator(color: theme.goldAccent)),
                              error: (_, __) => Center(
                                child: Text(
                                  'صفحة $pageNumber',
                                  style: TextStyle(color: theme.textSecondary),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6.0),

                // 3. Page Bottom Footer (Page Number Badge)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 3.0),
                        decoration: BoxDecoration(
                          color: theme.surfaceColor,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(
                            color: theme.goldAccent.withValues(alpha: 0.4),
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          '— ${_formatArabicNumber(pageNumber)} —',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
