import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/tafseer_database_helper.dart';
import '../../data/repositories/tafsir_repository_impl.dart';
import '../../domain/entities/tafsir_item.dart';
import '../../domain/repositories/tafsir_repository.dart';

/// Tafseer database helper singleton provider
final tafseerDatabaseHelperProvider = Provider<TafseerDatabaseHelper>((ref) {
  return TafseerDatabaseHelper();
});

/// Tafseer repository singleton provider
final tafsirRepositoryProvider = Provider<TafsirRepository>((ref) {
  final dbHelper = ref.watch(tafseerDatabaseHelperProvider);
  return TafsirRepositoryImpl(dbHelper: dbHelper);
});

/// Currently selected Tafseer Book ID (default: 'amthal')
final selectedTafseerBookIdProvider = StateProvider<String>((ref) => 'amthal');

/// Tafseer reading font size controller (default: 17.5, bounds: 14.0 - 28.0)
final tafseerFontSizeProvider = StateProvider<double>((ref) => 17.5);

/// Active in-text search query for highlighting inside tafseer body
final tafseerSearchQueryProvider = StateProvider<String>((ref) => '');

/// Query tafseer content for specific book, surah, and ayah
final tafseerQueryProvider = FutureProvider.family<String, ({String bookId, int surah, int ayah})>(
  (ref, params) async {
    final repo = ref.watch(tafsirRepositoryProvider);
    return repo.getTafseer(
      bookId: params.bookId,
      surah: params.surah,
      ayah: params.ayah,
    );
  },
);

/// Legacy compatibility provider for single ayah lookup
final tafsirForAyahProvider = FutureProvider.family<TafsirItem?, (int surahNumber, int ayahNumber)>(
  (ref, key) async {
    final repository = ref.watch(tafsirRepositoryProvider);
    return repository.getTafsirForAyah(key.$1, key.$2);
  },
);
