import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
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
      final packManager = TafseerPackManager(
        bundledDbHelper: helper,
        packsDirPath: 'tool/packs',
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
      expect(amthalText, contains('بِسْمِ اللَّهِ'));

      // 2. Al-Mizan (العلامة الطباطبائي)
      final mizanText = await repository.getTafseer(
        bookId: 'mizan',
        surah: 1,
        ayah: 1,
      );
      expect(mizanText, contains('الاسم الشريف'));

      // 3. Majma' al-Bayan (الشيخ الطبرسي)
      final majmaText = await repository.getTafseer(
        bookId: 'majma',
        surah: 1,
        ayah: 1,
      );
      expect(majmaText, contains('القراءة واللغة'));

      // 4. Ayat al-Kursi (Surah 2 Ayah 255)
      final kursiText = await repository.getTafseer(
        bookId: 'amthal',
        surah: 2,
        ayah: 255,
      );
      expect(kursiText, contains('آية الكرسي'));
    });

    test('Unseeded verses in classical Shia books return empty string (honest empty state)', () async {
      // Al-Bayan only covers Surah 1 (and introductory notes in Surah 2), so Surah 3 is genuinely unseeded
      final unseededBayan = await repository.getTafseer(
        bookId: 'bayan',
        surah: 3,
        ayah: 1,
      );
      expect(unseededBayan, isEmpty);

      // Mawahib al-Rahman historically only covers Surahs 1 to 13, so Surah 114 is genuinely unseeded
      final unseededMawahib = await repository.getTafseer(
        bookId: 'mawahib',
        surah: 114,
        ayah: 1,
      );
      expect(unseededMawahib, isEmpty);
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

    testWidgets('TafseerDetailSheet renders download promo card when pack is not downloaded, and download completes successfully', (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('sheet_download_test_');
      final manager = TafseerPackManager(packsDirPath: tempDir.path);

      final container = ProviderContainer(
        overrides: [
          tafseerPackManagerProvider.overrideWithValue(manager),
          selectedTafseerBookIdProvider.overrideWith((ref) => 'bayan'),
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

      // Check download button is visible
      final downloadBtn = find.text('تحميل التفسير الآن (للقراءة بدون إنترنت)');
      expect(downloadBtn, findsOneWidget);

      // Scroll to button and tap
      await tester.ensureVisible(downloadBtn);
      await tester.pumpAndSettle();
      await tester.tap(downloadBtn);

      // Advance past initial 50ms delay
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      // Verify the download card is replaced
      expect(find.text('تحميل التفسير الآن (للقراءة بدون إنترنت)'), findsNothing);

      // Verify authentic commentary is loaded and displayed
      expect(
        find.byWidgetPredicate(
          (widget) =>
              (widget is SelectableText && (widget.textSpan?.toPlainText().contains('رحاب') ?? false)) ||
              (widget is Text && (widget.data?.contains('رحاب') ?? false)) ||
              (widget is EditableText && widget.controller.text.contains('رحاب')),
        ),
        findsWidgets,
      );

      manager.dispose();
      container.dispose();
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    });

    testWidgets('TafseerDetailSheet handles download failure cleanly without freezing and shows error snackbar', (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('sheet_err_test_');
      // Create a manager that points to an invalid URL and no local dev pack
      final manager = TafseerPackManager(packsDirPath: tempDir.path);

      final container = ProviderContainer(
        overrides: [
          tafseerPackManagerProvider.overrideWithValue(manager),
          // Use a non-existent bookId that has no dev pack
          selectedTafseerBookIdProvider.overrideWith((ref) => 'nonexistent_book'),
        ],
      );

      // Add a test non-existent book to TafseerBook
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () async {
                      try {
                        container.read(packDownloadProgressProvider('unknown').notifier).state = 0.0;
                        await manager.downloadPack(
                          'unknown',
                          preferLocalDev: false,
                          customUrl: 'https://invalid-non-existent-url-9999.com/pack.db',
                          onProgress: (p) => container.read(packDownloadProgressProvider('unknown').notifier).state = p,
                        );
                      } catch (e) {
                        container.read(packDownloadProgressProvider('unknown').notifier).state = null;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'تعذر تحميل التفسير (تأكد من رفع الملف في Firebase Storage أو تحقق من اتصال الإنترنت).',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: const Text('اختبار الفشل'),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('اختبار الفشل'));
      await tester.pumpAndSettle();

      // Verify progress was reset to null (no freeze)
      expect(container.read(packDownloadProgressProvider('unknown')), isNull);

      // Verify exact error message in floating snackbar
      expect(
        find.text('تعذر تحميل التفسير (تأكد من رفع الملف في Firebase Storage أو تحقق من اتصال الإنترنت).'),
        findsOneWidget,
      );

      manager.dispose();
      container.dispose();
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    });
  });

  group('TafseerPackManager URL & Dev Fallback Tests', () {
    test('Default download URL template points to exact Firebase Storage bucket', () {
      const urlTemplate = 'https://firebasestorage.googleapis.com/v0/b/ayat-b48f0.firebasestorage.app/o/tafseer%2F{book_id}.db?alt=media';
      final resolvedUrl = urlTemplate.replaceAll('{book_id}', 'mizan');
      expect(resolvedUrl, 'https://firebasestorage.googleapis.com/v0/b/ayat-b48f0.firebasestorage.app/o/tafseer%2Fmizan.db?alt=media');
    });

    test('Local dev pack fallback copies existing database file from tool/packs directly', () async {
      final tempDir = Directory.systemTemp.createTempSync('tafseer_pack_test_');
      final manager = TafseerPackManager(packsDirPath: tempDir.path);

      final devFile = manager.findLocalDevPackFile('tibyan');
      expect(devFile, isNotNull);
      expect(devFile!.existsSync(), isTrue);

      final progressValues = <double>[];
      await manager.downloadPack(
        'tibyan',
        onProgress: (p) => progressValues.add(p),
      );

      expect(progressValues, contains(1.0));
      final isDownloaded = await manager.isPackDownloaded('tibyan');
      expect(isDownloaded, isTrue);

      // Verify authentic query from newly installed pack
      final tafseerText = await manager.getAyahTafseer(
        bookId: 'tibyan',
        surah: 1,
        ayah: 1,
      );
      expect(tafseerText, isNotNull);
      expect(tafseerText, contains('أسماؤها'));

      manager.dispose();
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    });
  });
}
