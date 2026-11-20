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
  return repo.getArticles(category: category);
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
