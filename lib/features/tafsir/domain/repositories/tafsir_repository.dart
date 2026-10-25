import '../entities/tafsir_item.dart';

abstract class TafsirRepository {
  /// Fetches tafseer text for specific book, surah, and ayah from local database
  Future<String> getTafseer({
    required String bookId,
    required int surah,
    required int ayah,
  });

  /// Compatibility method for single ayah lookup
  Future<TafsirItem?> getTafsirForAyah(int surahNumber, int ayahNumber);
}
