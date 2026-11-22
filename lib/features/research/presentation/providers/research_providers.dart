import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/research_repository.dart';
import '../../domain/models/research_article.dart';

final researchRepositoryProvider = Provider<ResearchRepository>((ref) {
  return ResearchRepository();
});

final selectedCategoryProvider = StateProvider<String>((ref) => 'الكل');

final researchSearchQueryProvider = StateProvider<String>((ref) => '');

final isResearchGridViewProvider = StateProvider<bool>((ref) => true);

final researchFontSizeProvider = StateProvider<double>((ref) => 18.0);

final categoryCountsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repo = ref.watch(researchRepositoryProvider);
  return repo.getCategoryCounts();
});

final researchArticlesProvider = FutureProvider<List<ResearchArticle>>((ref) async {
  final repo = ref.watch(researchRepositoryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(researchSearchQueryProvider);

  if (query.trim().isNotEmpty) {
    return repo.searchArticles(query);
  }
  return repo.getArticles(category: category, limit: 1000);
});

class PaginatedArticlesState {
  final List<ResearchArticle> articles;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final int offset;
  final String category;
  final String query;

  const PaginatedArticlesState({
    this.articles = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.offset = 0,
    this.category = 'الكل',
    this.query = '',
  });

  PaginatedArticlesState copyWith({
    List<ResearchArticle>? articles,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    int? offset,
    String? category,
    String? query,
  }) {
    return PaginatedArticlesState(
      articles: articles ?? this.articles,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      offset: offset ?? this.offset,
      category: category ?? this.category,
      query: query ?? this.query,
    );
  }
}

class PaginatedArticlesNotifier extends StateNotifier<PaginatedArticlesState> {
  final ResearchRepository _repo;
  static const int pageSize = 50;

  PaginatedArticlesNotifier(this._repo) : super(const PaginatedArticlesState()) {
    loadFirstBatch();
  }

  Future<void> loadFirstBatch({String? category, String? query}) async {
    final cat = category ?? state.category;
    final q = query ?? state.query;

    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: true,
      offset: 0,
      articles: [],
      error: null,
      category: cat,
      query: q,
    );

    try {
      final List<ResearchArticle> results;
      if (q.trim().isNotEmpty) {
        results = await _repo.searchArticles(q, limit: 100);
        state = state.copyWith(
          articles: results,
          isLoading: false,
          hasMore: false,
          offset: results.length,
        );
      } else {
        results = await _repo.getArticles(
          category: cat,
          limit: pageSize,
          offset: 0,
        );
        state = state.copyWith(
          articles: results,
          isLoading: false,
          hasMore: results.length >= pageSize,
          offset: results.length,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore || state.query.trim().isNotEmpty) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);

    try {
      final nextBatch = await _repo.getArticles(
        category: state.category,
        limit: pageSize,
        offset: state.offset,
      );

      final updatedArticles = [...state.articles, ...nextBatch];
      state = state.copyWith(
        articles: updatedArticles,
        isLoadingMore: false,
        hasMore: nextBatch.length >= pageSize,
        offset: state.offset + nextBatch.length,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingMore: false,
        error: e.toString(),
      );
    }
  }

  void setCategory(String category) {
    if (state.category == category && state.query.isEmpty && state.articles.isNotEmpty) return;
    loadFirstBatch(category: category, query: '');
  }

  void setQuery(String query) {
    if (state.query == query) return;
    loadFirstBatch(query: query);
  }
}

final paginatedArticlesProvider =
    StateNotifierProvider<PaginatedArticlesNotifier, PaginatedArticlesState>((ref) {
  final repo = ref.watch(researchRepositoryProvider);
  return PaginatedArticlesNotifier(repo);
});

final articleDetailProvider = FutureProvider.family<ResearchArticle?, String>((ref, id) async {
  final repo = ref.watch(researchRepositoryProvider);
  return repo.getArticleById(id);
});

class BookmarkedArticlesNotifier extends StateNotifier<Set<String>> {
  BookmarkedArticlesNotifier() : super({}) {
    _loadBookmarks();
  }

  static const _key = 'bookmarked_articles';

  Future<void> _loadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? [];
      state = list.toSet();
    } catch (_) {}
  }

  Future<void> toggleBookmark(String articleId) async {
    final next = Set<String>.from(state);
    if (next.contains(articleId)) {
      next.remove(articleId);
    } else {
      next.add(articleId);
    }
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, next.toList());
    } catch (_) {}
  }

  bool isBookmarked(String articleId) => state.contains(articleId);
}

final bookmarkedArticlesProvider =
    StateNotifierProvider<BookmarkedArticlesNotifier, Set<String>>((ref) {
  return BookmarkedArticlesNotifier();
});
