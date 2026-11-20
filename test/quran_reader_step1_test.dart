import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/design_system/app_typography.dart';
import 'package:quran_app/core/design_system/typography.dart';
import 'package:quran_app/core/utils/quran_text_cleaner.dart';
import 'package:quran_app/features/reader/domain/entities/ayah.dart';
import 'package:quran_app/features/reader/domain/entities/reader_view_mode.dart';

void main() {
  group('Quran Reader Step 1 - Typography and Text Sanitization', () {
    test('QuranTextCleaner formats Basmalah correctly', () {
      // Surah 1 Ayah 1 retains Basmalah as Ayah 1
      const fatihah1 = '\ufeffبِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      final cleanFatihah = QuranTextCleaner.formatVerseText(
        surahNumber: 1,
        ayahNumber: 1,
        text: fatihah1,
      );
      expect(cleanFatihah, equals('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'));

      // Surah 2 Ayah 1 strips prepended Basmalah
      const baqarah1 = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ الم';
      final cleanBaqarah = QuranTextCleaner.formatVerseText(
        surahNumber: 2,
        ayahNumber: 1,
        text: baqarah1,
      );
      expect(cleanBaqarah, equals('الم'));

      // Surah 73 (Al-Muzzammil) Ayah 1 strips prepended Basmalah
      const muzzammil1 =
          'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ يَٰٓأَيُّهَا ٱلْمُزَّمِّلُ';
      final cleanMuzzammil = QuranTextCleaner.formatVerseText(
        surahNumber: 73,
        ayahNumber: 1,
        text: muzzammil1,
      );
      expect(cleanMuzzammil, equals('يَٰٓأَيُّهَا ٱلْمُزَّمِّلُ'));

      // Later verses are unchanged
      const baqarah2 = 'ذَٰلِكَ ٱلْكِتَٰبُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ';
      final cleanBaqarah2 = QuranTextCleaner.formatVerseText(
        surahNumber: 2,
        ayahNumber: 2,
        text: baqarah2,
      );
      expect(cleanBaqarah2, equals(baqarah2));
    });

    test('Ayah entity provides Arabic digits and ornamental end symbol', () {
      const ayah = Ayah(
        id: 73001,
        surahNumber: 73,
        ayahNumber: 1,
        textUthmani: 'يَٰٓأَيُّهَا ٱلْمُزَّمِّلُ',
        textSimple: 'يا أيها المزمل',
        pageNumber: 574,
        juzNumber: 29,
      );

      expect(ayah.ayahNumberArabic, equals('١'));
      expect(ayah.ayahEndSymbol, equals(' ﴿١﴾'));

      const ayah286 = Ayah(
        id: 2286,
        surahNumber: 2,
        ayahNumber: 286,
        textUthmani: 'لَا يُكَلِّفُ ٱللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
        textSimple: 'لا يكلف الله نفسا إلا وسعها',
        pageNumber: 49,
        juzNumber: 3,
      );
      expect(ayah286.ayahNumberArabic, equals('٢٨٦'));
      expect(ayah286.ayahEndSymbol, equals(' ﴿٢٨٦﴾'));
    });

    test('Typography styles define proper height and Uthmanic font family', () {
      final style = AppTypography.quranVerseStyle(fontSize: 28.0, color: Colors.black);
      expect(style.fontFamily, equals('UthmanicHafs'));
      expect(style.height, equals(2.15));
      expect(style.letterSpacing, equals(0.2));
      expect(style.fontSize, equals(28.0));

      final designSystemStyle = QuranTypography.quranVerseStyle(fontSize: 30.0, color: Colors.amber);
      expect(designSystemStyle.fontFamily, equals('UthmanicHafs'));
      expect(designSystemStyle.height, equals(2.15));
      expect(designSystemStyle.letterSpacing, equals(0.2));
      expect(designSystemStyle.fontSize, equals(30.0));
    });

    test('ReaderViewMode has strictly two official modes: cards and mushaf', () {
      expect(ReaderViewMode.values.length, equals(2));
      expect(ReaderViewMode.cards.titleArabic, equals('وضع البطاقات'));
      expect(ReaderViewMode.mushaf.titleArabic, equals('وضع المصحف'));
      expect(ReaderViewMode.cards.isCards, isTrue);
      expect(ReaderViewMode.mushaf.isMushaf, isTrue);
    });
  });
}
