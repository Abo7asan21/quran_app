class QuranTextCleaner {
  /// Formats Uthmani verse text by stripping prepended Basmalah from Ayah 1
  /// for all Surahs except Surah 1 (Al-Fatihah).
  static String formatVerseText({
    required int surahNumber,
    required int ayahNumber,
    required String text,
  }) {
    if (surahNumber != 1 && ayahNumber == 1) {
      return text
          .replaceFirst(RegExp(r'^بِسْمِ\s+[^\s]+\s+[^\s]+\s+[^\s]+\s*'), '')
          .replaceFirst(RegExp(r'^بِسمِ\s+[^\s]+\s+[^\s]+\s+[^\s]+\s*'), '')
          .trim();
    }
    return text;
  }
}
