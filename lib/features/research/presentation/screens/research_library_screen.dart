import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../providers/research_providers.dart';
import '../widgets/research_article_card.dart';

class ResearchLibraryScreen extends ConsumerStatefulWidget {
  const ResearchLibraryScreen({super.key});

  @override
  ConsumerState<ResearchLibraryScreen> createState() => _ResearchLibraryScreenState();
}

class _ResearchLibraryScreenState extends ConsumerState<ResearchLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<String> categories = [
    'الكل',
    'علوم القرآن',
    'القرآن وأهل البيت',
    'قصص القرآن',
    'أعلام القرآن',
    'أسباب النزول',
    'مفردات القرآن',
    'تاريخ القرآن',
    'علم التجويد',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(paginatedArticlesProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final isGrid = ref.watch(isResearchGridViewProvider);
    final countsAsync = ref.watch(categoryCountsProvider);
    final paginatedState = ref.watch(paginatedArticlesProvider);

    final counts = countsAsync.value ?? {};
    final currentCount = counts[selectedCategory] ?? 0;
    final articles = paginatedState.articles;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'الأبحاث والمكتبة القرآنية',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.goldAccent,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.goldAccent),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        actions: [
          // View Mode Switcher (شبكة / مختصر)
          IconButton(
            tooltip: isGrid ? 'عرض مختصر' : 'عرض شبكي',
            icon: Icon(
              isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded,
              color: theme.goldAccent,
            ),
            onPressed: () {
              ref.read(isResearchGridViewProvider.notifier).state = !isGrid;
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.borderColor),
                ),
                child: TextField(
                  controller: _searchController,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 14, color: theme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'ابحث في العناوين والبحوث...',
                    hintStyle: TextStyle(fontSize: 13, color: theme.textSecondary),
                    prefixIcon: Icon(Icons.search_rounded, color: theme.goldAccent, size: 22),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded, color: theme.textSecondary, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              ref.read(researchSearchQueryProvider.notifier).state = '';
                              ref.read(paginatedArticlesProvider.notifier).setQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onChanged: (val) {
                    ref.read(researchSearchQueryProvider.notifier).state = val;
                    ref.read(paginatedArticlesProvider.notifier).setQuery(val);
                    setState(() {});
                  },
                ),
              ),
            ),

            // Horizontal Scrollable Category Chips
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = cat == selectedCategory;
                  final catCount = counts[cat];

                  return FilterChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cat),
                        if (catCount != null && catCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.black.withValues(alpha: 0.25)
                                  : theme.goldAccent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$catCount',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : theme.goldAccent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    selected: isSelected,
                    onSelected: (_) {
                      ref.read(selectedCategoryProvider.notifier).state = cat;
                      ref.read(paginatedArticlesProvider.notifier).setCategory(cat);
                      if (_scrollController.hasClients) {
                        _scrollController.jumpTo(0);
                      }
                    },
                    selectedColor: theme.goldAccent,
                    backgroundColor: theme.cardColor,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.black : theme.textPrimary,
                    ),
                    side: BorderSide(
                      color: isSelected ? theme.goldAccent : theme.borderColor,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  );
                },
              ),
            ),

            // Subtitle Row: "كل موضوعات: {category} ({count})" + Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Row(
                children: [
                  Text(
                    'كل موضوعات: $selectedCategory ($currentCount)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: theme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    isGrid ? 'عرض شبكة' : 'عرض قائمة',
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.goldAccent,
                    ),
                  ),
                ],
              ),
            ),

            // Articles Grid/List View
            Expanded(
              child: Builder(
                builder: (context) {
                  if (paginatedState.isLoading && articles.isEmpty) {
                    return Center(
                      child: CircularProgressIndicator(color: theme.goldAccent),
                    );
                  }

                  if (paginatedState.error != null && articles.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          'حدث خطأ في تحميل الأبحاث: ${paginatedState.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.textSecondary),
                        ),
                      ),
                    );
                  }

                  if (articles.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 54, color: theme.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            'لم يتم العثور على أبحاث مطابقة',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'جرب البحث بكلمات أخرى أو اختر قسماً آخر',
                            style: TextStyle(fontSize: 12, color: theme.textSecondary),
                          ),
                        ],
                      ),
                    );
                  }

                  return ResponsiveContainer(
                    maxWidth: 1200,
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        if (isGrid)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            sliver: SliverGrid(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: context.isTablet ? 3 : 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: context.isTablet ? 0.76 : 0.68,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return ResearchArticleCard(
                                    article: articles[index],
                                    isGrid: true,
                                  );
                                },
                                childCount: articles.length,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: ResearchArticleCard(
                                      article: articles[index],
                                      isGrid: false,
                                    ),
                                  );
                                },
                                childCount: articles.length,
                              ),
                            ),
                          ),
                        // Subtle infinite scroll loader indicator
                        if (paginatedState.isLoadingMore)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: theme.goldAccent,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (!paginatedState.hasMore && articles.length > 20)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'تم عرض جميع الأبحاث (${articles.length})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.textSecondary.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
