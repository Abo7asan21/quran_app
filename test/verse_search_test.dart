import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/db/app_database.dart';
import 'package:quran_app/core/db/quran_seeder.dart';
import 'package:quran_app/core/utils/arabic_search_normalizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArabicSearchNormalizer Tests', () {
    test('Strips diacritics and tashkeel correctly', () {
      const rawText = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      final normalized = ArabicSearchNormalizer.normalize(rawText);
      expect(normalized, contains('بسم الله الرحمن الرحيم'));
    });

    test('Harmonizes Alef variations (أ, إ, آ, ٱ -> ا)', () {
      expect(ArabicSearchNormalizer.normalize('إبراهيم'), equals('ابراهيم'));
      expect(ArabicSearchNormalizer.normalize('أحمد'), equals('احمد'));
      expect(ArabicSearchNormalizer.normalize('آمنوا'), equals('امنوا'));
    });

    test('Harmonizes Ya and Ta Marbuta (ى -> ي, ة -> ه)', () {
      expect(ArabicSearchNormalizer.normalize('على'), equals('علي'));
      expect(ArabicSearchNormalizer.normalize('رحمة'), equals('رحمه'));
    });
  });

  group('Global Quran Verse Search DB Tests', () {
    late AppDatabase db;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await QuranSeeder.ensureSeeded(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Searching "الرحمن" returns authentic matches instantly under 100ms', () async {
      final stopwatch = Stopwatch()..start();
      final results = await db.searchVerses('الرحمن');
      stopwatch.stop();

      expect(stopwatch.elapsedMilliseconds, lessThan(100));
      expect(results, isNotEmpty);

      // Verify Surah Al-Fatihah Ayah 1 is found
      final fatihahAyah1 = results.firstWhere(
        (r) => r.surahNumber == 1 && r.ayahNumber == 1,
      );
      expect(fatihahAyah1.surahNameArabic, equals('الفاتحة'));
      expect(fatihahAyah1.textUthmani, contains('ٱلرَّحْمَٰنِ'));
    });

    test('Searching "الفردوس" returns authentic verses from Surah Al-Kahf & Al-Mu\'minun', () async {
      final results = await db.searchVerses('الفردوس');

      expect(results, isNotEmpty);
      // Surah Al-Kahf (18:107) and Surah Al-Mu'minun (23:11) contain "الفردوس"
      final kahfAyah = results.firstWhere((r) => r.surahNumber == 18);
      expect(kahfAyah.ayahNumber, equals(107));
      expect(kahfAyah.surahNameArabic, equals('الكهف'));
    });

    test('Searching with short query (< 2 chars) returns empty list', () async {
      final results = await db.searchVerses('ا');
      expect(results, isEmpty);
    });
  });
}
