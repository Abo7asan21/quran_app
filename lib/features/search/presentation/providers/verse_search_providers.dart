import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/db/app_database.dart';
import '../../../reader/presentation/providers/surah_providers.dart';

enum SearchTabMode {
  surahIndex,
  verseSearch,
}

/// Active tab mode in Quran Index / Search view
final searchTabModeProvider = StateProvider<SearchTabMode>((ref) => SearchTabMode.surahIndex);

/// Debounced search notifier with 300ms delay for verse text searching
class VerseSearchQueryNotifier extends StateNotifier<String> {
  VerseSearchQueryNotifier() : super('');

  Timer? _debounceTimer;

  void setQuery(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        state = query.trim();
      }
    });
  }

  void setImmediate(String query) {
    _debounceTimer?.cancel();
    state = query.trim();
  }

  void clear() {
    _debounceTimer?.cancel();
    state = '';
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

/// Provider for debounced verse search query
final verseSearchQueryProvider =
    StateNotifierProvider<VerseSearchQueryNotifier, String>((ref) {
  return VerseSearchQueryNotifier();
});

/// Verse Search Results FutureProvider
final verseSearchResultsProvider =
    FutureProvider<List<VerseSearchResult>>((ref) async {
  final query = ref.watch(verseSearchQueryProvider);

  if (query.length < 2) {
    return [];
  }

  final repository = ref.watch(surahRepositoryProvider);
  return repository.searchVerses(query, limit: 100);
});
