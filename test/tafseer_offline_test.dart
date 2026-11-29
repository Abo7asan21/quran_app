import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/reader/domain/entities/ayah.dart';
import 'package:quran_app/features/reader/presentation/providers/surah_providers.dart';
import 'package:quran_app/features/tafsir/data/datasources/tafseer_database_helper.dart';
import 'package:quran_app/features/tafsir/data/tafseer_pack_manager.dart';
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

  group('Tafseer Catalogue (7 Bundled Offline Books)', () {
    test('Contains all 7 pre-installed 100% offline works', () {
      expect(TafseerBook.allBooks.length, 7);
      final bookIds = TafseerBook.allBooks.map((b) => b.id).toList();
      expect(bookIds, [
        'amthal',
        'mizan',
        'majma',
        'ahl_albayt',
        'noor',
        'amthal_mukhtasar',
        'muyassar',
      ]);

      for (final book in TafseerBook.allBooks) {
        expect(book.isBundled, isTrue);
      }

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

      final ahlAlbayt = TafseerBook.getById('ahl_albayt');
      expect(ahlAlbayt.title, contains('أهل البيت'));

      final noor = TafseerBook.getById('noor');
      expect(noor.title, contains('النور'));
      expect(noor.author, contains('قراءتي'));

      final mukhtasar = TafseerBook.getById('amthal_mukhtasar');
      expect(mukhtasar.title, contains('مختصر'));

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

      final bundledFile = File('assets/database/muyassar.db');
      if (bundledFile.existsSync()) {
        final diskDb = sqlite3.open(bundledFile.path, mode: OpenMode.readOnly);
        final rows = diskDb.select('SELECT surah, ayah, text FROM tafseer;');
        final stmt = testDb.prepare('INSERT INTO tafseer_content (book_id, surah, ayah, text) VALUES (?, ?, ?, ?);');
        for (final row in rows) {
          stmt.execute(['muyassar', row['surah'], row['ayah'], row['text']]);
        }
        stmt.dispose();
        diskDb.dispose();
      }

      helper = TafseerDatabaseHelper(db: testDb);
      final packManager = TafseerPackManager(
        bundledDbHelper: helper,
        packsDirPath: 'assets/database',
      );
      repository = TafsirRepositoryImpl(packManager: packManager, dbHelper: helper);
    });

    tearDown(() {
      testDb.dispose();
    });

    test('Loads authentic tafseer for Surah 1 Ayah 1 across Al-Amthal, Al-Mizan, and Majma al-Bayan packs', () async {
      // 1. Al-Amthal (الشيخ ناصر مكارم الشيرازي)
      final amthalText = await repository.getTafseer(
        bookId: 'amthal',
        surah: 1,
        ayah: 1,
      );
      expect(amthalText, contains('بسم الله الرحمن الرحيم'));

      // 2. Al-Mizan (العلامة الطباطبائي)
      final mizanText = await repository.getTafseer(
        bookId: 'mizan',
        surah: 1,
        ayah: 1,
      );
      expect(mizanText, contains('سوره الحمد'));

      // 3. Majma' al-Bayan (الشيخ الطبرسي)
      final majmaText = await repository.getTafseer(
        bookId: 'majma',
        surah: 1,
        ayah: 1,
      );
      expect(majmaText, contains('فاتحه الكتاب'));

      // 4. Ayat al-Kursi (Surah 2 Ayah 255)
      final kursiText = await repository.getTafseer(
        bookId: 'amthal',
        surah: 2,
        ayah: 255,
      );
      expect(kursiText, anyOf(contains('آية الكرسي'), contains('ايه الكرسي'), contains('لا اله الا هو')));
    });

    test('All 7 bundled books are 100% populated for Surah Yasin (36:1)', () async {
      for (final book in TafseerBook.allBooks) {
        final text = await repository.getTafseer(
          bookId: book.id,
          surah: 36,
          ayah: 1,
        );
        expect(text, isNotEmpty, reason: '${book.id} must return authentic commentary for 36:1');
      }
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
          isPackDownloadedProvider.overrideWith((ref, bookId) => Future.value(true)),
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

    testWidgets('Renders TafseerDetailSheet with Header, Ayah card, and 7 bundled book chips', (tester) async {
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
      expect(find.text('أهل البيت'), findsOneWidget);

      // Scroll ListView horizontally to view remaining chips
      await tester.drag(find.byType(ListView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('النور'), findsOneWidget);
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

    testWidgets('TafseerDetailSheet renders offline text directly with zero download prompts', (tester) async {
      final manager = TafseerPackManager();

      final container = ProviderContainer(
        overrides: [
          tafseerPackManagerProvider.overrideWithValue(manager),
          selectedTafseerBookIdProvider.overrideWith((ref) => 'mizan'),
          surahVersesProvider(1).overrideWith((ref) => Future.value([testAyah1])),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: TafseerDetailSheet(
                initialAyah: testAyah1,
                surahName: 'الفاتحة',
                pageAyahs: [testAyah1],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify zero download UI exists
      expect(find.text('تحميل التفسير الآن (للقراءة بدون إنترنت)'), findsNothing);
      expect(find.byIcon(Icons.cloud_download_outlined), findsNothing);
      expect(find.text('متاح بدون إنترنت'), findsOneWidget);

      // Verify authentic Mizan commentary is loaded and displayed directly
      expect(
        find.byWidgetPredicate(
          (widget) =>
              (widget is SelectableText && (widget.textSpan?.toPlainText().contains('سوره الحمد') ?? false)) ||
              (widget is Text && (widget.data?.contains('سوره الحمد') ?? false)) ||
              (widget is EditableText && widget.controller.text.contains('سوره الحمد')),
        ),
        findsWidgets,
      );

      manager.dispose();
      container.dispose();
    });
  });

  group('Bundled Hadi Assets Offline Verification Tests', () {
    test('All 6 bundled Hadi databases return authentic text for Surah 1:1 and 36:1 offline', () async {
      final manager = TafseerPackManager();

      for (final bookId in ['mizan', 'amthal', 'majma', 'ahl_albayt', 'noor', 'amthal_mukhtasar']) {
        final isAvailable = await manager.isPackDownloaded(bookId);
        expect(isAvailable, isTrue, reason: '$bookId must be available offline');

        final fatiha = await manager.getAyahTafseer(bookId: bookId, surah: 1, ayah: 1);
        expect(fatiha, isNotNull, reason: '$bookId 1:1 must not be null');
        expect(fatiha!.length, greaterThan(100), reason: '$bookId 1:1 should have full text');

        final yasin = await manager.getAyahTafseer(bookId: bookId, surah: 36, ayah: 1);
        expect(yasin, isNotNull, reason: '$bookId 36:1 must not be null');
        expect(yasin!.length, greaterThan(100), reason: '$bookId 36:1 should have full text');
      }

      manager.dispose();
    });
  });
}
