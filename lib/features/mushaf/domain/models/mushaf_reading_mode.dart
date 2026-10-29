enum MushafReadingMode {
  /// Original Madinah Mushaf page images with zoom, pan, and interactive ayah selection
  madinahPages,

  /// Real, interactive Quran text organized by Mushaf page boundaries (pages 1-604)
  decoratedText,

  /// Full-surah vertically scrollable reading area
  fullSurah,
}

extension MushafReadingModeX on MushafReadingMode {
  String get titleArabic {
    switch (this) {
      case MushafReadingMode.decoratedText:
        return 'المصحف النصي التفاعلي';
      case MushafReadingMode.madinahPages:
        return 'صفحات مصحف المدينة المنورة';
      case MushafReadingMode.fullSurah:
        return 'عرض السورة كاملة';
    }
  }

  String get shortTitle {
    switch (this) {
      case MushafReadingMode.decoratedText:
        return 'نص تفاعلي';
      case MushafReadingMode.madinahPages:
        return 'صفحات المصحف';
      case MushafReadingMode.fullSurah:
        return 'سورة كاملة';
    }
  }
}
