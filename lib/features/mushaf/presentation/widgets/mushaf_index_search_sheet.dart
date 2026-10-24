import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../reader/domain/entities/surah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../../search/presentation/providers/verse_search_providers.dart';
import '../../domain/models/juz_hizb_metadata.dart';
import '../providers/mushaf_providers.dart';

class MushafIndexSearchSheet extends ConsumerStatefulWidget {
  final ValueChanged<int> onNavigateToPage;
  final void Function(int surah, int ayah, int page) onNavigateToAyah;

  const MushafIndexSearchSheet({
    super.key,
    required this.onNavigateToPage,
    required this.onNavigateToAyah,
  });

  @override
  ConsumerState<MushafIndexSearchSheet> createState() => _MushafIndexSearchSheetState();
}

class _MushafIndexSearchSheetState extends ConsumerState<MushafIndexSearchSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
    });
    if (_searchQuery.length >= 2) {
      ref.read(verseSearchQueryProvider.notifier).setImmediate(_searchQuery);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final isSearchingVerses = _searchQuery.length >= 2;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.88,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.90), // Liquid Glass
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              // 1. Sheet Grip
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: theme.goldAccent.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),

              // 2. Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(color: Colors.white, fontSize: 15.0),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن سورة، رقم، أو كلمة في الآيات...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13.5),
                    prefixIcon: Icon(Icons.search_rounded, color: theme.goldAccent),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, color: Colors.white70),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      borderSide: BorderSide(color: theme.goldAccent.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      borderSide: BorderSide(color: theme.goldAccent, width: 1.5),
                    ),
                  ),
                ),
              ),

              // 3. Search Results or 6 Tabs
              if (isSearchingVerses)
                Expanded(child: _buildSearchResultsView(theme))
              else ...[
                // Tabs Bar
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: theme.goldAccent,
                  indicatorWeight: 3.0,
                  labelColor: theme.goldAccent,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                  tabs: const [
                    Tab(text: 'السور'),
                    Tab(text: 'الأجزاء'),
                    Tab(text: 'الأحزاب'),
                    Tab(text: 'الفواصل'),
                    Tab(text: 'المفضلة'),
                    Tab(text: 'الملاحظات'),
                  ],
                ),
                const Divider(height: 1, color: Colors.white12),

                // Tab Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSurahsTab(theme),
                      _buildJuzTab(theme),
                      _buildHizbTab(theme),
                      _buildBookmarksTab(theme),
                      _buildFavoritesTab(theme),
                      _buildNotesTab(theme),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // --- Tab 1: Surahs List ---
  Widget _buildSurahsTab(dynamic theme) {
    final surahsAsync = ref.watch(surahListProvider);
    final favorites = ref.watch(favoriteSurahsProvider);

    return surahsAsync.when(
      data: (surahs) {
        return ListView.separated(
          padding: const EdgeInsets.all(12.0),
          itemCount: surahs.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
          itemBuilder: (context, index) {
            final surah = surahs[index];
            final isFav = favorites.contains(surah.number);

            return ListTile(
              leading: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.goldAccent.withValues(alpha: 0.5)),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Text(
                  '${surah.number}',
                  style: TextStyle(
                    color: theme.goldAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.0,
                  ),
                ),
              ),
              title: Text(
                'سورة ${surah.nameArabic}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15.0),
              ),
              subtitle: Text(
                '${surah.revelationTypeArabic}  •  ${surah.ayahCount} آية  •  صفحة ${surah.pageNumber}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12.0),
              ),
              trailing: IconButton(
                icon: Icon(
                  isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: isFav ? Colors.amber : Colors.white38,
                ),
                onPressed: () => ref.read(favoriteSurahsProvider.notifier).toggle(surah.number),
              ),
              onTap: () {
                Navigator.pop(context);
                widget.onNavigateToPage(surah.pageNumber);
              },
            );
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator(color: theme.goldAccent)),
      error: (e, _) => Center(child: Text('خطأ: $e', style: const TextStyle(color: Colors.white70))),
    );
  }

  // --- Tab 2: Juz List ---
  Widget _buildJuzTab(dynamic theme) {
    return ListView.separated(
      padding: const EdgeInsets.all(12.0),
      itemCount: QuranMetadata.juzList.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
      itemBuilder: (context, index) {
        final juz = QuranMetadata.juzList[index];
        return ListTile(
          leading: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.goldAccent.withValues(alpha: 0.15),
            ),
            child: Text(
              '${juz.number}',
              style: TextStyle(color: theme.goldAccent, fontWeight: FontWeight.bold),
            ),
          ),
          title: Text(
            juz.titleArabic,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15.0),
          ),
          subtitle: Text(
            'يبدأ من سورة ${juz.startSurahName} (آية ${juz.startAyah})  •  صفحة ${juz.pageNumber}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12.0),
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white38),
          onTap: () {
            Navigator.pop(context);
            widget.onNavigateToPage(juz.pageNumber);
          },
        );
      },
    );
  }

  // --- Tab 3: Hizb List ---
  Widget _buildHizbTab(dynamic theme) {
    return ListView.separated(
      padding: const EdgeInsets.all(12.0),
      itemCount: QuranMetadata.hizbList.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
      itemBuilder: (context, index) {
        final hizb = QuranMetadata.hizbList[index];
        return ListTile(
          leading: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            child: Text(
              '${hizb.number}',
              style: TextStyle(color: theme.goldAccent, fontWeight: FontWeight.bold),
            ),
          ),
          title: Text(
            hizb.titleArabic,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15.0),
          ),
          subtitle: Text(
            'سورة ${hizb.startSurahName} (آية ${hizb.startAyah})  •  الجزء ${hizb.juzNumber}  •  صفحة ${hizb.pageNumber}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12.0),
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white38),
          onTap: () {
            Navigator.pop(context);
            widget.onNavigateToPage(hizb.pageNumber);
          },
        );
      },
    );
  }

  // --- Tab 4: Bookmarks ---
  Widget _buildBookmarksTab(dynamic theme) {
    final bookmarksAsync = ref.watch(bookmarksStreamProvider);

    return bookmarksAsync.when(
      data: (bookmarks) {
        if (bookmarks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_outline_rounded, size: 48, color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                const Text(
                  'لا توجد فواصل محفوظة حتى الآن',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
                const SizedBox(height: 4),
                const Text(
                  'انقر على أي آية أثناء القراءة لحفظ فاصلة',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          );
        }

        final surahs = ref.watch(surahListProvider).asData?.value ?? [];

        return ListView.separated(
          padding: const EdgeInsets.all(12.0),
          itemCount: bookmarks.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
          itemBuilder: (context, index) {
            final b = bookmarks[index];
            final surahObj = surahs.cast<Surah?>().firstWhere(
                  (s) => s?.number == b.surahNumber,
                  orElse: () => null,
                );
            final page = surahObj?.pageNumber ?? 1;
            final surahName = surahObj?.nameArabic ?? '${b.surahNumber}';

            return ListTile(
              leading: Icon(Icons.bookmark_rounded, color: theme.goldAccent),
              title: Text(
                'سورة $surahName — آية ${b.ayahNumber}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'صفحة $page',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                onPressed: () {
                  ref.read(bookmarkRepositoryProvider).toggleBookmark(b.surahNumber, b.ayahNumber);
                },
              ),
              onTap: () {
                Navigator.pop(context);
                widget.onNavigateToAyah(b.surahNumber, b.ayahNumber, page);
              },
            );
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator(color: theme.goldAccent)),
      error: (e, _) => Center(child: Text('خطأ: $e', style: const TextStyle(color: Colors.white60))),
    );
  }

  // --- Tab 5: Favorites (Surahs) ---
  Widget _buildFavoritesTab(dynamic theme) {
    final favorites = ref.watch(favoriteSurahsProvider);
    final surahsAsync = ref.watch(surahListProvider);

    return surahsAsync.when(
      data: (surahs) {
        final favList = surahs.where((s) => favorites.contains(s.number)).toList();
        if (favList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_outline_rounded, size: 48, color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                const Text(
                  'لا توجد سور في المفضلة',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
                const SizedBox(height: 4),
                const Text(
                  'اضغط على رمز النجمة بجانب أي سورة لإضافتها للمفضلة',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12.0),
          itemCount: favList.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
          itemBuilder: (context, index) {
            final surah = favList[index];
            return ListTile(
              leading: const Icon(Icons.star_rounded, color: Colors.amber),
              title: Text(
                'سورة ${surah.nameArabic}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${surah.ayahCount} آية  •  صفحة ${surah.pageNumber}',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.star_rounded, color: Colors.amber),
                onPressed: () => ref.read(favoriteSurahsProvider.notifier).toggle(surah.number),
              ),
              onTap: () {
                Navigator.pop(context);
                widget.onNavigateToPage(surah.pageNumber);
              },
            );
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator(color: theme.goldAccent)),
      error: (e, _) => Center(child: Text('خطأ: $e', style: const TextStyle(color: Colors.white60))),
    );
  }

  // --- Tab 6: Notes ---
  Widget _buildNotesTab(dynamic theme) {
    final notes = ref.watch(userNotesProvider);

    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.edit_note_rounded, size: 48, color: Colors.white.withValues(alpha: 0.3)),
            const SizedBox(height: 12),
            const Text(
              'لا توجد ملاحظات وتدبرات مسجلة',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              'انقر على أي آية واضغط "ملاحظة شخصية" لتدوين تدبرك',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12.0),
      itemCount: notes.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
      itemBuilder: (context, index) {
        final note = notes[index];
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit_note_rounded, color: Colors.amber, size: 20),
          ),
          title: Text(
            'سورة ${note.surahNumber} — آية ${note.ayahNumber}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.5),
          ),
          subtitle: Text(
            note.noteText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
            onPressed: () => ref.read(userNotesProvider.notifier).deleteNote(note.surahNumber, note.ayahNumber),
          ),
          onTap: () {
            Navigator.pop(context);
            // Default jump to estimated page or open context
            widget.onNavigateToAyah(note.surahNumber, note.ayahNumber, 1);
          },
        );
      },
    );
  }

  // --- Search Results View (Verse Full Text Search) ---
  Widget _buildSearchResultsView(dynamic theme) {
    final resultsAsync = ref.watch(verseSearchResultsProvider);

    return resultsAsync.when(
      data: (results) {
        if (results.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded, size: 48, color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                Text(
                  'لم يتم العثور على نتائج للبحث "$_searchQuery"',
                  style: const TextStyle(color: Colors.white60, fontSize: 14),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              child: Text(
                'نتائج البحث: ${results.length} آية',
                style: TextStyle(color: theme.goldAccent, fontWeight: FontWeight.bold, fontSize: 13.0),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                itemCount: results.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white10),
                itemBuilder: (context, index) {
                  final item = results[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    title: Text(
                      item.textUthmani,
                      textDirection: TextDirection.rtl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uthmaniStyle(
                        fontSize: 16.0,
                        color: Colors.white,
                        height: 1.8,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        'سورة ${item.surahNameArabic}  •  آية ${item.ayahNumber}  •  صفحة ${item.pageNumber}',
                        style: TextStyle(color: theme.goldAccent, fontSize: 12.0),
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white38),
                    onTap: () {
                      Navigator.pop(context);
                      widget.onNavigateToAyah(item.surahNumber, item.ayahNumber, item.pageNumber);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => Center(child: CircularProgressIndicator(color: theme.goldAccent)),
      error: (e, _) => Center(child: Text('خطأ في البحث: $e', style: const TextStyle(color: Colors.white60))),
    );
  }
}
