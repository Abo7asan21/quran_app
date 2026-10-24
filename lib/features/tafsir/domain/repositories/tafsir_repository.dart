import '../entities/tafsir_item.dart';

abstract class TafsirRepository {
  Future<TafsirItem?> getTafsirForAyah(int surahNumber, int ayahNumber);
}
