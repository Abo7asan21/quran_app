import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/library/domain/entities/bookmark.dart';
import 'package:quran_app/features/library/domain/repositories/bookmark_repository.dart';
import 'package:quran_app/features/library/presentation/providers/bookmark_providers.dart';
import 'package:quran_app/features/mushaf/presentation/widgets/ayah_action_popover.dart';
import 'package:quran_app/features/mushaf/presentation/widgets/mushaf_page_frame.dart';
import 'package:quran_app/features/reader/domain/entities/ayah.dart';

class MockBookmarkRepository implements BookmarkRepository {
  final Set<String> _bookmarks = {};

  @override
  Stream<List<Bookmark>> watchAllBookmarks() => const Stream.empty();

  @override
  Future<List<Bookmark>> getAllBookmarks() async => [];

  @override
  Future<bool> isBookmarked(int surahNumber, int ayahNumber) async {
    return _bookmarks.contains('$surahNumber:$ayahNumber');
  }

  @override
  Future<void> toggleBookmark(int surahNumber, int ayahNumber) async {
    final key = '$surahNumber:$ayahNumber';
    if (_bookmarks.contains(key)) {
      _bookmarks.remove(key);
    } else {
      _bookmarks.add(key);
    }
  }

  @override
  Future<void> addBookmark(int surahNumber, int ayahNumber) async {
    _bookmarks.add('$surahNumber:$ayahNumber');
  }

  @override
  Future<void> removeBookmark(int surahNumber, int ayahNumber) async {
    _bookmarks.remove('$surahNumber:$ayahNumber');
  }
}

void main() {
  const testAyah = Ayah(
    id: 1001,
    surahNumber: 1,
    ayahNumber: 1,
    textUthmani: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
    textSimple: 'بسم الله الرحمن الرحيم',
    pageNumber: 1,
    juzNumber: 1,
    hizbNumber: 1,
    rubNumber: 1,
  );

  group('Step 2: Ornate Page Frame & Layout Tests', () {
    testWidgets('MushafPageFrame renders Header, Footer, and Page Badge in Arabic', (tester) async {
      bool homeTapped = false;
      bool bookmarkTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MushafPageFrame(
              pageNumber: 1,
              surahName: 'الفاتحة',
              juzNumber: 1,
              hizbNumber: 1,
              isBookmarked: false,
              onHomeTap: () => homeTapped = true,
              onToggleBookmark: () => bookmarkTapped = true,
              child: const Center(child: Text('Quran Page Content')),
            ),
          ),
        ),
      );

      // Verify Header
      expect(find.text('سُورَةُ الفاتحة'), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);

      // Verify Footer
      expect(find.text('( ١ )'), findsOneWidget);
      expect(find.text('الجزء ١'), findsOneWidget);
      expect(find.text('الحزب ١'), findsOneWidget);

      // Verify callbacks
      await tester.tap(find.byIcon(Icons.home_outlined));
      expect(homeTapped, isTrue);

      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      expect(bookmarkTapped, isTrue);
    });

    test('IslamicBorderPainter toArabicDigits formats numbers accurately', () {
      expect(MushafPageFrame.toArabicDigits(1), equals('١'));
      expect(MushafPageFrame.toArabicDigits(114), equals('١١٤'));
      expect(MushafPageFrame.toArabicDigits(604), equals('٦٠٤'));
    });
  });

  group('Step 2: Floating 3x3 Dark Action Popover Tests', () {
    testWidgets('AyahActionPopover renders exact 3x3 Action Grid and Header', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bookmarkRepositoryProvider.overrideWithValue(MockBookmarkRepository()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: AyahActionPopover(
                ayah: testAyah,
                surahName: 'الفاتحة',
              ),
            ),
          ),
        ),
      );

      // Header verification
      expect(find.text('آية ١'), findsOneWidget);
      expect(find.text('سورة الفاتحة'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      // 3x3 Grid Items verification:
      // Row 1:
      expect(find.text('الاستماع'), findsOneWidget);
      expect(find.text('التفسير الصوتي'), findsOneWidget);
      expect(find.text('التفسير والإعراب'), findsOneWidget);

      // Row 2:
      expect(find.text('حفظ علامة'), findsOneWidget);
      expect(find.text('ملاحظة'), findsOneWidget);
      expect(find.text('نسخ'), findsOneWidget);

      // Row 3:
      expect(find.text('مشاركة'), findsOneWidget);
      expect(find.text('صورة الآية'), findsOneWidget);
      expect(find.text('تفاصيل الآية'), findsOneWidget);
    });

    testWidgets('Tapping [تفاصيل الآية] opens metadata sheet', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bookmarkRepositoryProvider.overrideWithValue(MockBookmarkRepository()),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: AyahActionPopover(
                ayah: testAyah,
                surahName: 'الفاتحة',
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('تفاصيل الآية'));
      await tester.pumpAndSettle();

      expect(find.textContaining('بيانات الآية'), findsOneWidget);
      expect(find.text('مكان النزول:'), findsOneWidget);
      expect(find.text('الصفحة في المصحف:'), findsOneWidget);
    });
  });
}
