import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../home/presentation/widgets/islamic_drawer.dart';
import '../../../search/presentation/providers/verse_search_providers.dart';
import '../../../search/presentation/widgets/verse_search_result_card.dart';
import '../providers/surah_providers.dart';
import '../widgets/surah_card.dart';

class QuranIndexScreen extends ConsumerStatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  ConsumerState<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends ConsumerState<QuranIndexScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final currentSurahQuery = ref.read(surahSearchQueryProvider);
    final currentVerseQuery = ref.read(verseSearchQueryProvider);

    final initialText = currentVerseQuery.isNotEmpty
        ? currentVerseQuery
        : currentSurahQuery;

    _searchController = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val, SearchTabMode tabMode) {
    if (tabMode == SearchTabMode.surahIndex) {
      ref.read(surahSearchQueryProvider.notifier).state = val;
    } else {
      ref.read(verseSearchQueryProvider.notifier).setQuery(val);
    }
  }

  void _clearSearch(SearchTabMode tabMode) {
    _searchController.clear();
    if (tabMode == SearchTabMode.surahIndex) {
      ref.read(surahSearchQueryProvider.notifier).state = '';
    } else {
      ref.read(verseSearchQueryProvider.notifier).clear();
    }
  }

  void _switchToVerseSearch(String query) {
    ref.read(searchTabModeProvider.notifier).state = SearchTabMode.verseSearch;
    _searchController.text = query;
    ref.read(verseSearchQueryProvider.notifier).setImmediate(query);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final activeThemeMode = ref.watch(themeModeProvider);
    final activeTab = ref.watch(searchTabModeProvider);

    final surahsAsync = ref.watch(filteredSurahListProvider);
    final surahQuery = ref.watch(surahSearchQueryProvider);

    final verseQuery = ref.watch(verseSearchQueryProvider);
    final verseResultsAsync = ref.watch(verseSearchResultsProvider);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      endDrawer: const IslamicDrawer(),
      appBar: AppBar(
        title: const Text(
          'فهرس السور',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.0),
        ),
        centerTitle: context.isTablet,
        actionsPadding: const EdgeInsets.symmetric(horizontal: 6.0),
        actions: [
          // Theme Switcher Menu Button
          PopupMenuButton<AppThemeMode>(
            icon: Icon(Icons.palette_outlined, color: theme.textPrimary, size: 21),
            tooltip: 'المظهر',
            padding: EdgeInsets.zero,
            initialValue: activeThemeMode,
            onSelected: (mode) {
              ref.read(themeModeProvider.notifier).setThemeMode(mode);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: AppThemeMode.light,
                child: Text('فاتح (Light)'),
              ),
              const PopupMenuItem(
                value: AppThemeMode.sepia,
                child: Text('سبيائي (Sepia)'),
              ),
              const PopupMenuItem(
                value: AppThemeMode.dark,
                child: Text('داكن (Dark)'),
              ),
              const PopupMenuItem(
                value: AppThemeMode.night,
                child: Text('ليلي (Night)'),
              ),
            ],
          ),

          // Button to open Full Mushaf Screen (604 pages)
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            icon: Icon(Icons.auto_stories_rounded, color: theme.goldAccent, size: 22),
            tooltip: 'فتح المصحف الشريف (604 صفحة)',
            onPressed: () => context.push('/reader'),
          ),

          // Menu Button (☰) to open Islamic Drawer
          Builder(
            builder: (ctx) => IconButton(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              icon: Icon(Icons.menu_rounded, color: theme.goldAccent, size: 22),
              tooltip: 'الحقيبة الإسلامية الشاملة',
              onPressed: () {
                Scaffold.of(ctx).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Tab Selector Bar (فهرس السور / البحث في الآيات)
          Container(
            margin: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 4.0),
            padding: const EdgeInsets.all(4.0),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(
                color: theme.borderColor.withValues(alpha: 0.6),
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                // Surah Index Tab Button
                Expanded(
                  child: InkWell(
                    onTap: () {
                      ref.read(searchTabModeProvider.notifier).state =
                          SearchTabMode.surahIndex;
                      _searchController.text = surahQuery;
                    },
                    borderRadius: BorderRadius.circular(9.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 9.0),
                      decoration: BoxDecoration(
                        color: activeTab == SearchTabMode.surahIndex
                            ? theme.goldAccent.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9.0),
                        border: activeTab == SearchTabMode.surahIndex
                            ? Border.all(
                                color: theme.goldAccent.withValues(alpha: 0.4),
                              )
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.format_list_bulleted_rounded,
                            size: 18.0,
                            color: activeTab == SearchTabMode.surahIndex
                                ? theme.goldAccent
                                : theme.textSecondary,
                          ),
                          const SizedBox(width: 6.0),
                          Text(
                            'فهرس السور',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: activeTab == SearchTabMode.surahIndex
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: activeTab == SearchTabMode.surahIndex
                                  ? theme.goldAccent
                                  : theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 4.0),

                // Verse Text Search Tab Button
                Expanded(
                  child: InkWell(
                    onTap: () {
                      ref.read(searchTabModeProvider.notifier).state =
                          SearchTabMode.verseSearch;
                      _searchController.text = verseQuery;
                    },
                    borderRadius: BorderRadius.circular(9.0),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 9.0),
                      decoration: BoxDecoration(
                        color: activeTab == SearchTabMode.verseSearch
                            ? theme.goldAccent.withValues(alpha: 0.18)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9.0),
                        border: activeTab == SearchTabMode.verseSearch
                            ? Border.all(
                                color: theme.goldAccent.withValues(alpha: 0.4),
                              )
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 18.0,
                            color: activeTab == SearchTabMode.verseSearch
                                ? theme.goldAccent
                                : theme.textSecondary,
                          ),
                          const SizedBox(width: 6.0),
                          Text(
                            'البحث في الآيات',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: activeTab == SearchTabMode.verseSearch
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: activeTab == SearchTabMode.verseSearch
                                  ? theme.goldAccent
                                  : theme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Search Input Field
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => _onSearchChanged(val, activeTab),
              style: TextStyle(color: theme.textPrimary),
              decoration: InputDecoration(
                hintText: activeTab == SearchTabMode.surahIndex
                    ? 'ابحث باسم السورة أو رقمها...'
                    : 'ابحث في نصوص 6,236 آية (مثال: الرحمن, الفردوس)...',
                hintStyle: TextStyle(
                  color: theme.textSecondary.withValues(alpha: 0.7),
                  fontSize: 13.5,
                ),
                prefixIcon: Icon(Icons.search, color: theme.goldAccent),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: theme.textSecondary),
                        onPressed: () => _clearSearch(activeTab),
                      )
                    : null,
                filled: true,
                fillColor: theme.surfaceColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: theme.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: theme.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: theme.goldAccent, width: 1.5),
                ),
              ),
            ),
          ),

          // Quick Switch Button to Verse Search if typed in Surah tab
          if (activeTab == SearchTabMode.surahIndex && surahQuery.trim().length >= 2)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 8.0),
              child: InkWell(
                onTap: () => _switchToVerseSearch(surahQuery),
                borderRadius: BorderRadius.circular(10.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(
                      color: theme.goldAccent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.manage_search_rounded, size: 18.0, color: theme.goldAccent),
                      const SizedBox(width: 8.0),
                      Flexible(
                        child: Text(
                          'بحث في نصوص الآيات عن "${surahQuery.trim()}"',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      Icon(Icons.arrow_forward_ios_rounded, size: 12.0, color: theme.goldAccent),
                    ],
                  ),
                ),
              ),
            ),

          // 3. Tab Body View (Surah Index List OR Verse Search Results)
          Expanded(
            child: activeTab == SearchTabMode.surahIndex
                ? _buildSurahIndexList(theme, surahsAsync)
                : _buildVerseSearchResults(theme, verseQuery, verseResultsAsync),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahIndexList(
    QuranThemeExtension theme,
    AsyncValue<List<dynamic>> surahsAsync,
  ) {
    return surahsAsync.when(
      data: (surahList) {
        if (surahList.isEmpty) {
          return Center(
            child: Text(
              'لا توجد نتائج للبحث في أسماء السور',
              style: TextStyle(
                fontSize: 16.0,
                color: theme.textSecondary,
              ),
            ),
          );
        }

        if (context.isTablet) {
          final crossAxisCount = context.screenWidth >= 1100 ? 3 : 2;
          return GridView.builder(
            itemCount: surahList.length,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0).copyWith(bottom: 24.0),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisExtent: 115.0,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
            ),
            itemBuilder: (context, index) {
              final surah = surahList[index];
              return SurahCard(
                surah: surah,
                onTap: () {
                  context.push('/mushaf/surah/${surah.number}');
                },
              );
            },
          );
        }

        return ListView.builder(
          itemCount: surahList.length,
          padding: const EdgeInsets.only(bottom: 24.0),
          itemBuilder: (context, index) {
            final surah = surahList[index];
            return SurahCard(
              surah: surah,
              onTap: () {
                context.push('/mushaf/surah/${surah.number}');
              },
            );
          },
        );
      },
      loading: () => Center(
        child: CircularProgressIndicator(
          color: theme.goldAccent,
        ),
      ),
      error: (err, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'حدث خطأ أثناء تحميل السور: $err',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildVerseSearchResults(
    QuranThemeExtension theme,
    String query,
    AsyncValue<List<VerseSearchResult>> resultsAsync,
  ) {
    if (query.trim().length < 2) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_rounded,
                size: 64.0,
                color: theme.goldAccent.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 16.0),
              Text(
                'البحث الشامل في نصوص الآيات',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: theme.goldAccent,
                ),
              ),
              const SizedBox(height: 8.0),
              Text(
                'اكتب كلمتين أو أكثر للبحث في كافة 6,236 آية مباركة (مثال: الرحمن, الفردوس, الذين آمنوا)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: theme.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return resultsAsync.when(
      data: (results) {
        if (results.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 54.0,
                    color: theme.textSecondary.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 12.0),
                  Text(
                    'لم يتم العثور على آيات تطابق "$query"',
                    style: TextStyle(
                      fontSize: 15.5,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            // Results Counter Badge
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 8.0),
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: theme.goldAccent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10.0),
                border: Border.all(
                  color: theme.goldAccent.withValues(alpha: 0.25),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 16.0,
                    color: theme.goldAccent,
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    'تم العثور على ${results.length} آية',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: theme.goldAccent,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'تصفح النتائج',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: theme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Results List
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                padding: const EdgeInsets.only(bottom: 24.0),
                itemBuilder: (context, index) {
                  final result = results[index];
                  return VerseSearchResultCard(
                    result: result,
                    searchQuery: query,
                    onTap: () {
                      context.push(
                        '/mushaf/surah/${result.surahNumber}?ayah=${result.ayahNumber}',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: theme.goldAccent),
            const SizedBox(height: 16.0),
            Text(
              'جاري البحث في 6,236 آية...',
              style: TextStyle(fontSize: 13.5, color: theme.textSecondary),
            ),
          ],
        ),
      ),
      error: (err, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'حدث خطأ أثناء البحث في الآيات: $err',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.textSecondary),
          ),
        ),
      ),
    );
  }
}
