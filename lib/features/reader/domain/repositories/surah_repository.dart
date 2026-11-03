import '../../../../core/db/app_database.dart';
import '../entities/ayah.dart';
import '../entities/surah.dart';

abstract class SurahRepository {
  Future<List<Surah>> getAllSurahs();
  Future<Surah?> getSurahByNumber(int number);
  Future<List<Surah>> searchSurahs(String query);
  Future<List<Ayah>> getAyahsForSurah(int surahNumber);
  Future<List<Ayah>> getVersesBySurah(int surahNumber);
  Future<List<VerseSearchResult>> searchVerses(String query, {int limit = 100});
}


