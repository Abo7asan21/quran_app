import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/tafseer_database_helper.dart';
import '../../data/repositories/tafsir_repository_impl.dart';
import '../../data/tafseer_pack_manager.dart';
import '../../domain/entities/tafsir_item.dart';
import '../../domain/repositories/tafsir_repository.dart';

/// Tafseer database helper singleton provider
final tafseerDatabaseHelperProvider = Provider<TafseerDatabaseHelper>((ref) {
  return TafseerDatabaseHelper();
});

/// Tafseer pack manager singleton provider
final tafseerPackManagerProvider = Provider<TafseerPackManager>((ref) {
  final dbHelper = ref.watch(tafseerDatabaseHelperProvider);
  return TafseerPackManager(bundledDbHelper: dbHelper);
});

/// Tafseer repository singleton provider
final tafsirRepositoryProvider = Provider<TafsirRepository>((ref) {
  final packManager = ref.watch(tafseerPackManagerProvider);
  return TafsirRepositoryImpl(packManager: packManager);
});

/// Download status provider for a specific book
final isPackDownloadedProvider = FutureProvider.family<bool, String>((ref, bookId) async {
  final packManager = ref.watch(tafseerPackManagerProvider);
  return packManager.isPackDownloaded(bookId);
});

/// Download progress state (0.0 to 1.0, or null when idle)
final packDownloadProgressProvider = StateProvider.family<double?, String>((ref, bookId) => null);

/// Total storage used by downloaded tafseer packs in MB
final tafseerStorageUsageProvider = FutureProvider<double>((ref) async {
  final packManager = ref.watch(tafseerPackManagerProvider);
  return packManager.getTotalDownloadedMb();
});

/// Currently selected Tafseer Book ID (default: 'muyassar')
final selectedTafseerBookIdProvider = StateProvider<String>((ref) => 'muyassar');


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
