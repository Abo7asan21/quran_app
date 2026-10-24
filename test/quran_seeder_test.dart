import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/db/app_database.dart';
import 'package:quran_app/core/db/quran_seeder.dart';
import 'package:quran_app/core/utils/quran_text_cleaner.dart';
import 'package:quran_app/features/reader/data/repositories/surah_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SurahRepositoryImpl repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = SurahRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('QuranSeeder seeds exactly 6,236 ayahs into database', () async {
    await QuranSeeder.ensureSeeded(db);

    final count = await QuranSeeder.getAyahCount(db);
    expect(count, equals(6236));
  });

  test('Surah Al-Baqarah (286 ayahs) loads authentic Uthmani verses', () async {
    final baqarahAyahs = await repository.getAyahsForSurah(2);
    expect(baqarahAyahs.length, equals(286));
    expect(baqarahAyahs.first.ayahNumber, equals(1));
    expect(baqarahAyahs.first.textUthmani, contains('الٓمٓ'));
    expect(baqarahAyahs.last.ayahNumber, equals(286));
  });

  test('QuranTextCleaner correctly strips Basmalah from Surah 2 Verse 1 but keeps Al-Fatihah intact', () {
    const rawFatihah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
    const rawBaqarah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ الٓمٓ';

    final cleanedFatihah = QuranTextCleaner.formatVerseText(
      surahNumber: 1,
      ayahNumber: 1,
      text: rawFatihah,
    );
    expect(cleanedFatihah, equals(rawFatihah));

    final cleanedBaqarah = QuranTextCleaner.formatVerseText(
      surahNumber: 2,
      ayahNumber: 1,
      text: rawBaqarah,
    );
    expect(cleanedBaqarah, equals('الٓمٓ'));
  });

  test('Surah Yasin (83 ayahs) loads authentic Uthmani verses', () async {
    final yasinAyahs = await repository.getAyahsForSurah(36);
    expect(yasinAyahs.length, equals(83));
    expect(yasinAyahs.first.textUthmani, contains('يس'));
  });

  test('Surah Al-Mulk (30 ayahs) loads authentic Uthmani verses', () async {
    final mulkAyahs = await repository.getAyahsForSurah(67);
    expect(mulkAyahs.length, equals(30));
    expect(mulkAyahs.first.textUthmani, contains('تَبَٰرَكَ ٱلَّذِى بِيَدِهِ ٱلْمُلْكُ'));
  });
}
