import '../../domain/entities/tafsir_item.dart';
import '../../domain/models/tafseer_book.dart';
import '../../domain/repositories/tafsir_repository.dart';
import '../datasources/tafseer_database_helper.dart';
import '../tafseer_pack_manager.dart';

class TafsirRepositoryImpl implements TafsirRepository {
  final TafseerPackManager _packManager;

  TafsirRepositoryImpl({
    TafseerPackManager? packManager,
    TafseerDatabaseHelper? dbHelper,
  }) : _packManager = packManager ?? TafseerPackManager(bundledDbHelper: dbHelper);

  @override
  Future<String> getTafseer({
    required String bookId,
    required int surah,
    required int ayah,
  }) async {
    final localText = await _packManager.getAyahTafseer(
      bookId: bookId,
      surah: surah,
      ayah: ayah,
    );

    if (localText != null && localText.trim().isNotEmpty) {
      return localText.trim();
    }

    return '';
  }

  @override
  Future<TafsirItem?> getTafsirForAyah(int surahNumber, int ayahNumber) async {
    String text = await getTafseer(
      bookId: 'amthal',
      surah: surahNumber,
      ayah: ayahNumber,
    );
    String usedBookId = 'amthal';

    // If not in amthal, fallback to canonical Al-Muyassar
    if (text.isEmpty) {
      text = await getTafseer(
        bookId: 'muyassar',
        surah: surahNumber,
        ayah: ayahNumber,
      );
      usedBookId = 'muyassar';
    }

    if (text.isEmpty) return null;

    final book = TafseerBook.getById(usedBookId);

    return TafsirItem(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      tafsirText: text,
      tafsirBookName: book.title,
      bookId: book.id,
      author: book.author,
    );
  }
}
