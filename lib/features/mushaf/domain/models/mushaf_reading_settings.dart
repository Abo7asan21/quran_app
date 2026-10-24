import 'mushaf_reading_mode.dart';

class MushafReadingSettings {
  final MushafReadingMode readingMode;
  final bool isContinuousText;
  final double fontSize;
  final bool showTranslation;
  final bool isTwoPageDisplay;
  final bool keepScreenAwake;
  final bool isFocusMode;
  final int lastReadPage;
  final int lastReadSurah;
  final int lastReadAyah;
  final int? stoppedHereSurah;
  final int? stoppedHereAyah;
  final int? stoppedHerePage;

  const MushafReadingSettings({
    this.readingMode = MushafReadingMode.decoratedText,
    this.isContinuousText = true,
    this.fontSize = 28.0,
    this.showTranslation = false,
    this.isTwoPageDisplay = false,
    this.keepScreenAwake = true,
    this.isFocusMode = false,
    this.lastReadPage = 1,
    this.lastReadSurah = 1,
    this.lastReadAyah = 1,
    this.stoppedHereSurah,
    this.stoppedHereAyah,
    this.stoppedHerePage,
  });

  MushafReadingSettings copyWith({
    MushafReadingMode? readingMode,
    bool? isContinuousText,
    double? fontSize,
    bool? showTranslation,
    bool? isTwoPageDisplay,
    bool? keepScreenAwake,
    bool? isFocusMode,
    int? lastReadPage,
    int? lastReadSurah,
    int? lastReadAyah,
    int? stoppedHereSurah,
    int? stoppedHereAyah,
    int? stoppedHerePage,
  }) {
    return MushafReadingSettings(
      readingMode: readingMode ?? this.readingMode,
      isContinuousText: isContinuousText ?? this.isContinuousText,
      fontSize: fontSize ?? this.fontSize,
      showTranslation: showTranslation ?? this.showTranslation,
      isTwoPageDisplay: isTwoPageDisplay ?? this.isTwoPageDisplay,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      isFocusMode: isFocusMode ?? this.isFocusMode,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      lastReadSurah: lastReadSurah ?? this.lastReadSurah,
      lastReadAyah: lastReadAyah ?? this.lastReadAyah,
      stoppedHereSurah: stoppedHereSurah ?? this.stoppedHereSurah,
      stoppedHereAyah: stoppedHereAyah ?? this.stoppedHereAyah,
      stoppedHerePage: stoppedHerePage ?? this.stoppedHerePage,
    );
  }
}
