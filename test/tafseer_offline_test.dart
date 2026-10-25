import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/reader/domain/entities/ayah.dart';
import 'package:quran_app/features/tafsir/data/datasources/tafseer_database_helper.dart';
import 'package:quran_app/features/tafsir/data/repositories/tafsir_repository_impl.dart';
import 'package:quran_app/features/tafsir/domain/entities/tafsir_item.dart';
import 'package:quran_app/features/tafsir/domain/models/tafseer_book.dart';
import 'package:quran_app/features/tafsir/domain/repositories/tafsir_repository.dart';
import 'package:quran_app/features/tafsir/presentation/providers/tafsir_providers.dart';
import 'package:quran_app/features/tafsir/presentation/screens/tafseer_detail_sheet.dart';
import 'package:sqlite3/sqlite3.dart';

class FakeTafsirRepository implements TafsirRepository {
  @override
  Future<String> getTafseer({
    required String bookId,
    required int surah,
    required int ayah,
  }) async {
    final book = TafseerBook.getById(bookId);
    return 'تفسير كتاب «${book.title}» للآية $ayah من سورة $surah: نص تفسيري موثق وشامل.';
  }

  @override
  Future<TafsirItem?> getTafsirForAyah(int surahNumber, int ayahNumber) async {
    return TafsirItem(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      tafsirText: 'تفسير تجريبي للآية $ayahNumber',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tafseer Catalogue (8 Books)', () {
    test('Contains exactly the 8 classical and contemporary Shia works', () {
      expect(TafseerBook.allBooks.length, 8);
      final bookIds = TafseerBook.allBooks.map((b) => b.id).toList();
      expect(bookIds, [
        'amthal',
        'mizan',
        'majma',
        'burhan',
        'tibyan',
        'mawahib',
        'bayan',
        'muyassar',
      ]);

      // Verify specific titles and authors
      final amthal = TafseerBook.getById('amthal');
      expect(amthal.title, contains('الأمثل'));
      expect(amthal.author, contains('ناصر مكارم الشيرازي'));

      final mizan = TafseerBook.getById('mizan');
      expect(mizan.title, contains('الميزان'));
      expect(mizan.author, contains('الطباطبائي'));

      final majma = TafseerBook.getById('majma');
      expect(majma.title, contains('مجمع البيان'));
      expect(majma.author, contains('الطبرسي'));

      final burhan = TafseerBook.getById('burhan');
      expect(burhan.title, contains('البرهان'));
      expect(burhan.author, contains('البحراني'));

      final tibyan = TafseerBook.getById('tibyan');
      expect(tibyan.title, contains('التبيان'));
      expect(tibyan.author, contains('الطوسي'));

      final mawahib = TafseerBook.getById('mawahib');
      expect(mawahib.title, contains('مواهب الرحمن'));
      expect(mawahib.author, contains('السبزواري'));

      final bayan = TafseerBook.getById('bayan');
      expect(bayan.title, contains('البيان'));
      expect(bayan.author, contains('الخوئي'));

      final muyassar = TafseerBook.getById('muyassar');
      expect(muyassar.title, contains('الميسر'));
    });
  });

  group('Tafseer Local Database & Repository Tests', () {
    late Database testDb;
    late TafseerDatabaseHelper helper;
    late TafsirRepositoryImpl repository;

    setUp(() {
      testDb = sqlite3.openInMemory();
      testDb.execute('''
        CREATE TABLE IF NOT EXISTS tafseer_content (
            book_id TEXT NOT NULL,
            surah INTEGER NOT NULL,
            ayah INTEGER NOT NULL,
            text TEXT NOT NULL,
            PRIMARY KEY (book_id, surah, ayah)
        );
        CREATE INDEX IF NOT EXISTS idx_tafseer_lookup ON tafseer_content (book_id, surah, ayah);
      ''');

      final bundledFile = File('assets/database/tafseer.db');
      if (bundledFile.existsSync()) {
        final diskDb = sqlite3.open(bundledFile.path);
        final rows = diskDb.select('SELECT book_id, surah, ayah, text FROM tafseer_content;');
        final stmt = testDb.prepare('INSERT INTO tafseer_content (book_id, surah, ayah, text) VALUES (?, ?, ?, ?);');
        for (final row in rows) {
          stmt.execute([row['book_id'], row['surah'], row['ayah'], row['text']]);
        }
        stmt.dispose();
        diskDb.dispose();
      }

      helper = TafseerDatabaseHelper(db: testDb);
      repository = TafsirRepositoryImpl(dbHelper: helper);
    });

    tearDown(() {
      testDb.dispose();
    });

    test('Loads authentic tafseer for Surah 1 Ayah 1 across Al-Amthal, Al-Mizan, and Majma al-Bayan', () async {
      final diskFile = File('assets/database/tafseer.db');
      expect(diskFile.existsSync(), true, reason: 'assets/database/tafseer.db must exist');

      final diskDb = sqlite3.open(diskFile.path);

      // 1. Al-Amthal (الشيخ ناصر مكارم الشيرازي)
      final amthalRows = diskDb.select(
        'SELECT text FROM tafseer_content WHERE book_id = ? AND surah = 1 AND ayah = 1;',
        ['amthal'],
      );
      expect(amthalRows.isNotEmpty, true);
      expect(amthalRows.first['text'], contains('بِسْمِ اللَّهِ'));

      // 2. Al-Mizan (العلامة الطباطبائي)
      final mizanRows = diskDb.select(
        'SELECT text FROM tafseer_content WHERE book_id = ? AND surah = 1 AND ayah = 1;',
        ['mizan'],
      );
      expect(mizanRows.isNotEmpty, true);
      expect(mizanRows.first['text'], contains('الاسم الشريف'));

      // 3. Majma' al-Bayan (الشيخ الطبرسي)
      final majmaRows = diskDb.select(
        'SELECT text FROM tafseer_content WHERE book_id = ? AND surah = 1 AND ayah = 1;',
        ['majma'],
      );
      expect(majmaRows.isNotEmpty, true);
      expect(majmaRows.first['text'], contains('القراءة واللغة'));

      // 4. Ayat al-Kursi (Surah 2 Ayah 255)
      final kursiRows = diskDb.select(
        'SELECT text FROM tafseer_content WHERE book_id = ? AND surah = 2 AND ayah = 255;',
        ['amthal'],
      );
      expect(kursiRows.isNotEmpty, true);
      expect(kursiRows.first['text'], contains('آية الكرسي'));

      diskDb.dispose();
    });

    test('Unseeded verses in classical Shia books return empty string (honest empty state)', () async {
      // Surah 10 (Yunus) has not yet been fetched for Mizan, and Surah 114 has not been fetched for Tibyan
      final unseededMizan = await repository.getTafseer(
        bookId: 'mizan',
        surah: 10,
        ayah: 1,
      );
      expect(unseededMizan, isEmpty);

      final unseededTibyan = await repository.getTafseer(
        bookId: 'tibyan',
        surah: 114,
        ayah: 1,
      );
      expect(unseededTibyan, isEmpty);
    });

    test('Al-Muyassar contains authentic canonical text for Surah Yasin (36:1)', () async {
      final yasinText = await repository.getTafseer(
        bookId: 'muyassar',
        surah: 36,
        ayah: 1,
      );
      expect(yasinText, contains('سبق الكلام على الحروف المقط'));
    });
  });

  group('TafseerDetailSheet UI Widget Tests', () {
    const testAyah1 = Ayah(
      id: 1,
      surahNumber: 1,
      ayahNumber: 1,
      textUthmani: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      textSimple: 'بسم الله الرحمن الرحيم',
      pageNumber: 1,
      juzNumber: 1,
    );

    const testAyah2 = Ayah(
      id: 2,
      surahNumber: 1,
      ayahNumber: 2,
      textUthmani: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      textSimple: 'الحمد لله رب العالمين',
      pageNumber: 1,
      juzNumber: 1,
    );

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          tafsirRepositoryProvider.overrideWithValue(FakeTafsirRepository()),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: TafseerDetailSheet(
              initialAyah: testAyah1,
              surahName: 'الفاتحة',
              pageAyahs: [testAyah1, testAyah2],
            ),
          ),
        ),
      );
    }

    testWidgets('Renders TafseerDetailSheet with Header, Ayah card, and 8 book chips', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Check Surah & Ayah title
      expect(find.text('سورة الفاتحة — آية 1'), findsOneWidget);

      // Check highlighted Ayah card
      expect(find.text(testAyah1.textUthmani), findsOneWidget);

      // Check initial chips in horizontal list
      expect(find.text('الأمثل'), findsOneWidget);
      expect(find.text('الميزان'), findsOneWidget);
      expect(find.text('مجمع البيان'), findsOneWidget);
      expect(find.text('البرهان'), findsOneWidget);

      // Scroll ListView horizontally to view remaining chips
      await tester.drag(find.byType(ListView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('البيان'), findsOneWidget);
      expect(find.text('الميسر'), findsOneWidget);

      // Check bottom navigation controls
      expect(find.text('الآية السابقة'), findsOneWidget);
      expect(find.text('الآية التالية'), findsOneWidget);
    });

    testWidgets('Tapping book chip switches active book instantly', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Tap on "الميزان"
      await tester.tap(find.text('الميزان'));
      await tester.pumpAndSettle();

      // Title should reflect Al-Mizan
      expect(find.text('الميزان في تفسير القرآن'), findsWidgets);

      // Tap on "مجمع البيان"
      await tester.tap(find.text('مجمع البيان'));
      await tester.pumpAndSettle();

      // Title should reflect Majma' al-Bayan
      expect(find.text('مجمع البيان في تفسير القرآن'), findsWidgets);
    });

    testWidgets('Next Ayah button transitions to Ayah 2 seamlessly', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Initially on Ayah 1
      expect(find.text('سورة الفاتحة — آية 1'), findsOneWidget);

      // Tap Next Ayah
      await tester.tap(find.text('الآية التالية'));
      await tester.pumpAndSettle();

      // Now on Ayah 2
      expect(find.text('سورة الفاتحة — آية 2'), findsOneWidget);
      expect(find.text(testAyah2.textUthmani), findsOneWidget);
    });
  });
}
