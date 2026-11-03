/// The two official Quran reading modes supported by the app
enum ReaderViewMode {
  /// Verse Cards Mode with translations, audio controls, and actions
  cards,

  /// Authentic Madinah Mushaf Page View (604 pages)
  mushaf,
}

extension ReaderViewModeX on ReaderViewMode {
  String get titleArabic {
    switch (this) {
      case ReaderViewMode.cards:
        return 'وضع البطاقات';
      case ReaderViewMode.mushaf:
        return 'وضع المصحف';
    }
  }

  bool get isCards => this == ReaderViewMode.cards;
  bool get isMushaf => this == ReaderViewMode.mushaf;
}

