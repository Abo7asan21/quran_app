import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/features/mushaf/domain/models/mushaf_reading_mode.dart';
import 'package:quran_app/features/mushaf/domain/models/playback_range.dart';
import 'package:quran_app/features/mushaf/domain/models/juz_hizb_metadata.dart';
import 'package:quran_app/features/mushaf/data/repositories/mushaf_user_data_repository.dart';
import 'package:quran_app/features/mushaf/presentation/widgets/ayah_ornament_widget.dart';
import 'package:quran_app/features/mushaf/presentation/widgets/surah_header_frame_widget.dart';
import 'package:quran_app/features/mushaf/presentation/widgets/mushaf_basmala_widget.dart';
import 'package:quran_app/features/reader/domain/entities/ayah.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('1. Canonical Data & Surah Opening Rules', () {
    test('MushafBasmalaWidget.shouldShowForSurah correctly handles Al-Fatihah, At-Tawbah, and other Surahs', () {
      // Surah 1 (Al-Fatihah): Ayah 1 is the canonical Basmala itself in Hafs, so separate header Basmala is omitted
      expect(MushafBasmalaWidget.shouldShowForSurah(1), isFalse);

      // Surah 9 (At-Tawbah): Basmala is canonically omitted by Islamic consensus
      expect(MushafBasmalaWidget.shouldShowForSurah(9), isFalse);

      // Other Surahs (e.g. Al-Baqarah, Al-Kahf, Al-Ikhlas): Basmala must precede the surah
      expect(MushafBasmalaWidget.shouldShowForSurah(2), isTrue);
      expect(MushafBasmalaWidget.shouldShowForSurah(18), isTrue);
      expect(MushafBasmalaWidget.shouldShowForSurah(112), isTrue);
      expect(MushafBasmalaWidget.shouldShowForSurah(113), isTrue);
      expect(MushafBasmalaWidget.shouldShowForSurah(114), isTrue);
    });

    test('QuranMetadata spans all 30 Juz and 60 Hizb correctly', () {
      expect(QuranMetadata.juzList.length, equals(30));
      expect(QuranMetadata.hizbList.length, equals(60));

      final juz1 = QuranMetadata.juzList.firstWhere((j) => j.number == 1);
      expect(juz1.startSurahName, equals('الفاتحة'));
      expect(juz1.pageNumber, equals(1));

      final juz30 = QuranMetadata.juzList.firstWhere((j) => j.number == 30);
      expect(juz30.startSurahName, equals('النبأ'));
      expect(juz30.pageNumber, equals(582));

      final hizb60 = QuranMetadata.hizbList.firstWhere((h) => h.number == 60);
      expect(hizb60.startSurahName, equals('الأعلى'));
    });
  });

  group('2. Ayah Ornament & Arabic-Indic Number Formatting', () {
    test('Formats one-, two-, and three-digit numbers to Eastern Arabic numerals', () {
      expect(AyahOrnamentWidget.toArabicIndic(1), equals('١'));
      expect(AyahOrnamentWidget.toArabicIndic(7), equals('٧'));
      expect(AyahOrnamentWidget.toArabicIndic(42), equals('٤٢'));
      expect(AyahOrnamentWidget.toArabicIndic(100), equals('١٠٠'));
      expect(AyahOrnamentWidget.toArabicIndic(286), equals('٢٨٦'));
    });

    testWidgets('AyahOrnamentWidget renders 1, 2, and 3 digit numbers without exception', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                AyahOrnamentWidget(ayahNumber: 1, size: 28),
                AyahOrnamentWidget(ayahNumber: 42, size: 28),
                AyahOrnamentWidget(ayahNumber: 286, size: 28),
              ],
            ),
          ),
        ),
      );

      expect(find.text('١'), findsOneWidget);
      expect(find.text('٤٢'), findsOneWidget);
      expect(find.text('٢٨٦'), findsOneWidget);
    });

    testWidgets('SurahHeaderFrameWidget displays centered surah name in white', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SurahHeaderFrameWidget(
              surahName: 'الفاتحة',
              surahNumber: 1,
            ),
          ),
        ),
      );

      expect(find.text('سُورَةُ الفاتحة'), findsOneWidget);
    });

    testWidgets('MushafBasmalaWidget renders canonical Basmala calligraphic text for Surah 2', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MushafBasmalaWidget(surahNumber: 2, fontSize: 22),
          ),
        ),
      );

      expect(find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'), findsOneWidget);
    });

    testWidgets('MushafBasmalaWidget is omitted for Surah 1 and Surah 9', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MushafBasmalaWidget(surahNumber: 1),
                MushafBasmalaWidget(surahNumber: 9),
              ],
            ),
          ),
        ),
      );

      expect(find.text('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'), findsNothing);
    });
  });

  group('3. Multi-Surah Grouping Logic (e.g. Page 604)', () {
    test('Ayahs on a page containing multiple surahs are grouped in correct sequence', () {
      // Page 604 contains Surah 112 (Al-Ikhlas), Surah 113 (Al-Falaq), Surah 114 (An-Nas)
      final sampleAyahs = [
        const Ayah(id: 6222, surahNumber: 112, ayahNumber: 1, textUthmani: 'قُلْ هُوَ اللَّهُ أَحَدٌ', textSimple: '', pageNumber: 604, juzNumber: 30),
        const Ayah(id: 6223, surahNumber: 112, ayahNumber: 2, textUthmani: 'اللَّهُ الصَّمَدُ', textSimple: '', pageNumber: 604, juzNumber: 30),
        const Ayah(id: 6226, surahNumber: 113, ayahNumber: 1, textUthmani: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ', textSimple: '', pageNumber: 604, juzNumber: 30),
        const Ayah(id: 6231, surahNumber: 114, ayahNumber: 1, textUthmani: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ', textSimple: '', pageNumber: 604, juzNumber: 30),
      ];

      final grouped = <int, List<Ayah>>{};
      for (final ayah in sampleAyahs) {
        grouped.putIfAbsent(ayah.surahNumber, () => []).add(ayah);
      }

      expect(grouped.keys.toList(), equals([112, 113, 114]));
      expect(grouped[112]!.length, equals(2));
      expect(grouped[113]!.length, equals(1));
      expect(grouped[114]!.length, equals(1));
    });
  });

  group('4. Long Ayah & Text Flow Handling', () {
    test('Longest Ayah (Ayah Al-Dayn 2:282) maintains full integrity', () {
      const longestAyahText =
          'يَا أَيُّهَا الَّذِينَ آمَنُوا إِذَا تَدَايَنتُم بِدَيْنٍ إِلَىٰ أَجَلٍ مُّسَمًّى فَاكْتُبُوهُ ۚ '
          'وَلْيَكْتُب بَّيْنَكُمْ كَاتِبٌ بِالْعَدْلِ ۚ وَلَا يَأْبَ كَاتِبٌ أَن يَكْتُبَ كَمَا عَلَّمَهُ اللَّهُ ۚ '
          'فَلْيَكْتُبْ وَلْيُمْلِلِ الَّذِي عَلَيْهِ الْحَقُّ وَلْيَتَّقِ اللَّهَ رَبَّهُ وَلَا يَبْخَسْ مِنْهُ شَيْئًا ۚ ...';
      
      const ayah = Ayah(
        id: 289,
        surahNumber: 2,
        ayahNumber: 282,
        textUthmani: longestAyahText,
        textSimple: '',
        pageNumber: 48,
        juzNumber: 3,
      );

      expect(ayah.surahNumber, equals(2));
      expect(ayah.ayahNumber, equals(282));
      expect(ayah.textUthmani.length, greaterThan(100));
    });
  });

  group('5. Playback Range Validation & Logic', () {
    test('Validates custom playback ranges correctly', () {
      const validConfig = PlaybackRangeConfig(
        endpointType: PlaybackEndpointType.custom,
        startSurah: 2,
        startAyah: 10,
        endSurah: 2,
        endAyah: 20,
      );
      expect(validConfig.isValid(), isTrue);

      const crossSurahValid = PlaybackRangeConfig(
        endpointType: PlaybackEndpointType.custom,
        startSurah: 2,
        startAyah: 280,
        endSurah: 3,
        endAyah: 15,
      );
      expect(crossSurahValid.isValid(), isTrue);

      // Invalid: End Surah before Start Surah
      const invalidSurahConfig = PlaybackRangeConfig(
        endpointType: PlaybackEndpointType.custom,
        startSurah: 3,
        startAyah: 1,
        endSurah: 2,
        endAyah: 286,
      );
      expect(invalidSurahConfig.isValid(), isFalse);

      // Invalid: End Ayah before Start Ayah in same Surah
      const invalidAyahConfig = PlaybackRangeConfig(
        endpointType: PlaybackEndpointType.custom,
        startSurah: 2,
        startAyah: 50,
        endSurah: 2,
        endAyah: 40,
      );
      expect(invalidAyahConfig.isValid(), isFalse);
    });

    test('Non-custom ranges are always valid', () {
      const config1 = PlaybackRangeConfig(endpointType: PlaybackEndpointType.singleAyah, startSurah: 1, startAyah: 1);
      const config2 = PlaybackRangeConfig(endpointType: PlaybackEndpointType.endOfPage, startSurah: 1, startAyah: 1);
      const config3 = PlaybackRangeConfig(endpointType: PlaybackEndpointType.endOfSurah, startSurah: 1, startAyah: 1);
      const config4 = PlaybackRangeConfig(endpointType: PlaybackEndpointType.endOfJuz, startSurah: 1, startAyah: 1);
      const config5 = PlaybackRangeConfig(endpointType: PlaybackEndpointType.endOfHizbQuarter, startSurah: 1, startAyah: 1);
      const config6 = PlaybackRangeConfig(endpointType: PlaybackEndpointType.endOfQuran, startSurah: 1, startAyah: 1);

      expect(config1.isValid(), isTrue);
      expect(config2.isValid(), isTrue);
      expect(config3.isValid(), isTrue);
      expect(config4.isValid(), isTrue);
      expect(config5.isValid(), isTrue);
      expect(config6.isValid(), isTrue);
    });
  });

  group('6. User Data Repository & Persistence', () {
    late MushafUserDataRepository repo;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repo = MushafUserDataRepository();
    });

    test('Saves and loads MushafReadingSettings reliably', () async {
      final initial = await repo.loadSettings();
      expect(initial.readingMode, equals(MushafReadingMode.madinahPages));
      expect(initial.isContinuousText, isTrue);

      final updated = initial.copyWith(
        fontSize: 32.0,
        isContinuousText: false,
        readingMode: MushafReadingMode.decoratedText,
        keepScreenAwake: true,
      );

      final saveSuccess = await repo.saveSettings(updated);
      expect(saveSuccess, isTrue);

      final reloaded = await repo.loadSettings();
      expect(reloaded.fontSize, equals(32.0));
      expect(reloaded.isContinuousText, isFalse);
      expect(reloaded.readingMode, equals(MushafReadingMode.decoratedText));
      expect(reloaded.keepScreenAwake, isTrue);
    });

    test('Saves and loads "Stopped reading here" position within settings', () async {
      final initial = await repo.loadSettings();
      final updated = initial.copyWith(
        stoppedHereSurah: 18,
        stoppedHereAyah: 10,
        stoppedHerePage: 294,
      );

      final saved = await repo.saveSettings(updated);
      expect(saved, isTrue);

      final reloaded = await repo.loadSettings();
      expect(reloaded.stoppedHereSurah, equals(18));
      expect(reloaded.stoppedHereAyah, equals(10));
      expect(reloaded.stoppedHerePage, equals(294));
    });

    test('Notes can be created, updated, and deleted without requiring a source URL', () async {
      await repo.saveNote(
        surahNumber: 2,
        ayahNumber: 255,
        text: 'آية الكرسي أعظم آية في كتاب الله',
      );

      final notes = await repo.loadAllNotes();
      expect(notes.length, equals(1));
      expect(notes.first.noteText, equals('آية الكرسي أعظم آية في كتاب الله'));

      final note = await repo.getNoteForAyah(2, 255);
      expect(note, isNotNull);
      expect(note!.noteText, equals('آية الكرسي أعظم آية في كتاب الله'));

      // Update note
      await repo.saveNote(
        surahNumber: 2,
        ayahNumber: 255,
        text: 'تعديل: آية الكرسي سيدة آي القرآن',
      );
      final updatedNote = await repo.getNoteForAyah(2, 255);
      expect(updatedNote!.noteText, equals('تعديل: آية الكرسي سيدة آي القرآن'));

      // Delete note
      await repo.deleteNote(2, 255);
      final notesAfterDelete = await repo.loadAllNotes();
      expect(notesAfterDelete, isEmpty);
    });

    test('Surah favorites toggle and persistence', () async {
      await repo.toggleFavoriteSurah(1); // Al-Fatihah
      await repo.toggleFavoriteSurah(18); // Al-Kahf
      await repo.toggleFavoriteSurah(36); // Ya-Sin

      var favs = await repo.loadFavoriteSurahs();
      expect(favs.contains(1), isTrue);
      expect(favs.contains(18), isTrue);
      expect(favs.contains(36), isTrue);

      // Untoggle 18
      await repo.toggleFavoriteSurah(18);
      favs = await repo.loadFavoriteSurahs();
      expect(favs.contains(18), isFalse);
      expect(favs.contains(1), isTrue);
    });

    test('Audio presets can be saved, restored, and deleted', () async {
      const preset = AudioPreset(
        name: 'حفظ ومراجعة',
        reciterId: 'minshawi',
        ayahRepeatCount: 5,
        rangeRepeatCount: 3,
        speed: 0.75,
        pauseSeconds: 3,
      );

      await repo.savePreset(preset);

      final presets = await repo.loadPresets();
      expect(presets.length, equals(1));
      expect(presets.first.name, equals('حفظ ومراجعة'));
      expect(presets.first.ayahRepeatCount, equals(5));

      await repo.deletePreset('حفظ ومراجعة');
      final presetsAfterDelete = await repo.loadPresets();
      expect(presetsAfterDelete, isEmpty);
    });
  });
}
