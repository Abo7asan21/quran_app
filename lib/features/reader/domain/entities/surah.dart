class Surah {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTranslation;
  final String revelationType;
  final int ayahCount;
  final int pageNumber;

  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTranslation,
    required this.revelationType,
    required this.ayahCount,
    required this.pageNumber,
  });

  bool get isMeccan => revelationType.toLowerCase() == 'meccan';

  String get revelationTypeArabic => isMeccan ? 'مكّية' : 'مدنيّة';
}
