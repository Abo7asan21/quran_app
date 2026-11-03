import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/db/app_database.dart';
import '../../data/repositories/surah_repository_impl.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/reader_view_mode.dart';
import '../../domain/entities/surah.dart';
import '../../domain/repositories/surah_repository.dart';

export '../../domain/entities/reader_view_mode.dart';

/// AppDatabase singleton provider
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// SurahRepository provider
final surahRepositoryProvider = Provider<SurahRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SurahRepositoryImpl(db);
});

/// Search Query StateProvider
final surahSearchQueryProvider = StateProvider<String>((ref) => '');

/// All Surahs FutureProvider
final surahListProvider = FutureProvider<List<Surah>>((ref) async {
  final repository = ref.watch(surahRepositoryProvider);
  return repository.getAllSurahs();
});

/// Single Surah FutureProvider by number
final singleSurahProvider = FutureProvider.family<Surah?, int>((ref, surahNumber) async {
  final repository = ref.watch(surahRepositoryProvider);
  return repository.getSurahByNumber(surahNumber);
});

/// Verses FutureProvider by Surah number
final surahVersesProvider = FutureProvider.family<List<Ayah>, int>((ref, surahNumber) async {
  final repository = ref.watch(surahRepositoryProvider);
  return repository.getAyahsForSurah(surahNumber);
});

/// Reader active view mode: strictly Cards or Mushaf
final readerViewModeProvider = StateProvider<ReaderViewMode>((ref) => ReaderViewMode.cards);

/// Reader font size setting (range: 22.0 to 42.0 pt)
final fontSizeProvider = StateProvider<double>((ref) => 26.0);

/// Reader toggle for showing/hiding English translations
final showTranslationProvider = StateProvider<bool>((ref) => true);

/// Filtered Surahs Provider based on search query
final filteredSurahListProvider = Provider<AsyncValue<List<Surah>>>((ref) {
  final surahsAsync = ref.watch(surahListProvider);
  final query = ref.watch(surahSearchQueryProvider).trim().toLowerCase();

  return surahsAsync.whenData((list) {
    if (query.isEmpty) return list;

    final numberQuery = int.tryParse(query);
    return list.where((surah) {
      if (numberQuery != null) {
        return surah.number == numberQuery;
      }
      return surah.nameArabic.contains(query) ||
          surah.nameEnglish.toLowerCase().contains(query) ||
          surah.nameTranslation.toLowerCase().contains(query);
    }).toList();
  });
});

