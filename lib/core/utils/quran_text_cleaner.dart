class QuranTextCleaner {
  /// Formats Uthmani verse text by stripping prepended Basmalah from Ayah 1
  /// for all Surahs except Surah 1 (Al-Fatihah), and removing BOM markers.
  static String formatVerseText({
    required int surahNumber,
    required int ayahNumber,
    required String text,
  }) {
    String clean = text.replaceAll('\ufeff', '').trim();
    if (surahNumber != 1 && ayahNumber == 1) {
      clean = clean
          .replaceFirst(RegExp(r'^(بِسْمِ|بِسمِ)\s+[^\s]+\s+[^\s]+\s+[^\s]+\s*'), '')
          .trim();
    }
    return clean;
  }
}
