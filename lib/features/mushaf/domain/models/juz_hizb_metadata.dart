class JuzInfo {
  final int number;
  final String titleArabic;
  final int startSurahNumber;
  final String startSurahName;
  final int startAyah;
  final int pageNumber;

  const JuzInfo({
    required this.number,
    required this.titleArabic,
    required this.startSurahNumber,
    required this.startSurahName,
    required this.startAyah,
    required this.pageNumber,
  });
}

class HizbInfo {
  final int number;
  final String titleArabic;
  final int startSurahNumber;
  final String startSurahName;
  final int startAyah;
  final int pageNumber;
  final int juzNumber;

  const HizbInfo({
    required this.number,
    required this.titleArabic,
    required this.startSurahNumber,
    required this.startSurahName,
    required this.startAyah,
    required this.pageNumber,
    required this.juzNumber,
  });
}

abstract final class QuranMetadata {
  static const List<JuzInfo> juzList = [
    JuzInfo(number: 1, titleArabic: 'الجزء الأول', startSurahNumber: 1, startSurahName: 'الفاتحة', startAyah: 1, pageNumber: 1),
    JuzInfo(number: 2, titleArabic: 'الجزء الثاني', startSurahNumber: 2, startSurahName: 'البقرة', startAyah: 142, pageNumber: 22),
    JuzInfo(number: 3, titleArabic: 'الجزء الثالث', startSurahNumber: 2, startSurahName: 'البقرة', startAyah: 253, pageNumber: 42),
    JuzInfo(number: 4, titleArabic: 'الجزء الرابع', startSurahNumber: 3, startSurahName: 'آل عمران', startAyah: 93, pageNumber: 62),
    JuzInfo(number: 5, titleArabic: 'الجزء الخامس', startSurahNumber: 4, startSurahName: 'النساء', startAyah: 24, pageNumber: 82),
    JuzInfo(number: 6, titleArabic: 'الجزء السادس', startSurahNumber: 4, startSurahName: 'النساء', startAyah: 148, pageNumber: 102),
    JuzInfo(number: 7, titleArabic: 'الجزء السابع', startSurahNumber: 5, startSurahName: 'المائدة', startAyah: 82, pageNumber: 121),
    JuzInfo(number: 8, titleArabic: 'الجزء الثامن', startSurahNumber: 6, startSurahName: 'الأنعام', startAyah: 111, pageNumber: 142),
    JuzInfo(number: 9, titleArabic: 'الجزء التاسع', startSurahNumber: 7, startSurahName: 'الأعراف', startAyah: 88, pageNumber: 162),
    JuzInfo(number: 10, titleArabic: 'الجزء العاشر', startSurahNumber: 8, startSurahName: 'الأنفال', startAyah: 41, pageNumber: 182),
    JuzInfo(number: 11, titleArabic: 'الجزء الحادي عشر', startSurahNumber: 9, startSurahName: 'التوبة', startAyah: 93, pageNumber: 201),
    JuzInfo(number: 12, titleArabic: 'الجزء الثاني عشر', startSurahNumber: 11, startSurahName: 'هود', startAyah: 6, pageNumber: 222),
    JuzInfo(number: 13, titleArabic: 'الجزء الثالث عشر', startSurahNumber: 12, startSurahName: 'يوسف', startAyah: 53, pageNumber: 242),
    JuzInfo(number: 14, titleArabic: 'الجزء الرابع عشر', startSurahNumber: 15, startSurahName: 'الحجر', startAyah: 1, pageNumber: 262),
    JuzInfo(number: 15, titleArabic: 'الجزء الخامس عشر', startSurahNumber: 17, startSurahName: 'الإسراء', startAyah: 1, pageNumber: 282),
    JuzInfo(number: 16, titleArabic: 'الجزء السادس عشر', startSurahNumber: 18, startSurahName: 'الكهف', startAyah: 75, pageNumber: 302),
    JuzInfo(number: 17, titleArabic: 'الجزء السابع عشر', startSurahNumber: 21, startSurahName: 'الأنبياء', startAyah: 1, pageNumber: 322),
    JuzInfo(number: 18, titleArabic: 'الجزء الثامن عشر', startSurahNumber: 23, startSurahName: 'المؤمنون', startAyah: 1, pageNumber: 342),
    JuzInfo(number: 19, titleArabic: 'الجزء التاسع عشر', startSurahNumber: 25, startSurahName: 'الفرقان', startAyah: 21, pageNumber: 362),
    JuzInfo(number: 20, titleArabic: 'الجزء العشرون', startSurahNumber: 27, startSurahName: 'النمل', startAyah: 56, pageNumber: 382),
    JuzInfo(number: 21, titleArabic: 'الجزء الحادي والعشرون', startSurahNumber: 29, startSurahName: 'العنكبوت', startAyah: 46, pageNumber: 402),
    JuzInfo(number: 22, titleArabic: 'الجزء الثاني والعشرون', startSurahNumber: 33, startSurahName: 'الأحزاب', startAyah: 31, pageNumber: 422),
    JuzInfo(number: 23, titleArabic: 'الجزء الثالث والعشرون', startSurahNumber: 36, startSurahName: 'يس', startAyah: 28, pageNumber: 442),
    JuzInfo(number: 24, titleArabic: 'الجزء الرابع والعشرون', startSurahNumber: 39, startSurahName: 'الزمر', startAyah: 32, pageNumber: 462),
    JuzInfo(number: 25, titleArabic: 'الجزء الخامس والعشرون', startSurahNumber: 41, startSurahName: 'فصلت', startAyah: 47, pageNumber: 482),
    JuzInfo(number: 26, titleArabic: 'الجزء السادس والعشرون', startSurahNumber: 46, startSurahName: 'الأحقاف', startAyah: 1, pageNumber: 502),
    JuzInfo(number: 27, titleArabic: 'الجزء السابع والعشرون', startSurahNumber: 51, startSurahName: 'الذاريات', startAyah: 31, pageNumber: 522),
    JuzInfo(number: 28, titleArabic: 'الجزء الثامن والعشرون', startSurahNumber: 58, startSurahName: 'المجادلة', startAyah: 1, pageNumber: 542),
    JuzInfo(number: 29, titleArabic: 'الجزء التاسع والعشرون', startSurahNumber: 67, startSurahName: 'الملك', startAyah: 1, pageNumber: 562),
    JuzInfo(number: 30, titleArabic: 'الجزء الثلاثون', startSurahNumber: 78, startSurahName: 'النبأ', startAyah: 1, pageNumber: 582),
  ];

  static const List<HizbInfo> hizbList = [
    HizbInfo(number: 1, titleArabic: 'الحزب 1', startSurahNumber: 1, startSurahName: 'الفاتحة', startAyah: 1, pageNumber: 1, juzNumber: 1),
    HizbInfo(number: 2, titleArabic: 'الحزب 2', startSurahNumber: 2, startSurahName: 'البقرة', startAyah: 75, pageNumber: 11, juzNumber: 1),
    HizbInfo(number: 3, titleArabic: 'الحزب 3', startSurahNumber: 2, startSurahName: 'البقرة', startAyah: 142, pageNumber: 22, juzNumber: 2),
    HizbInfo(number: 4, titleArabic: 'الحزب 4', startSurahNumber: 2, startSurahName: 'البقرة', startAyah: 203, pageNumber: 32, juzNumber: 2),
    HizbInfo(number: 5, titleArabic: 'الحزب 5', startSurahNumber: 2, startSurahName: 'البقرة', startAyah: 253, pageNumber: 42, juzNumber: 3),
    HizbInfo(number: 6, titleArabic: 'الحزب 6', startSurahNumber: 3, startSurahName: 'آل عمران', startAyah: 15, pageNumber: 52, juzNumber: 3),
    HizbInfo(number: 7, titleArabic: 'الحزب 7', startSurahNumber: 3, startSurahName: 'آل عمران', startAyah: 93, pageNumber: 62, juzNumber: 4),
    HizbInfo(number: 8, titleArabic: 'الحزب 8', startSurahNumber: 3, startSurahName: 'آل عمران', startAyah: 171, pageNumber: 72, juzNumber: 4),
    HizbInfo(number: 9, titleArabic: 'الحزب 9', startSurahNumber: 4, startSurahName: 'النساء', startAyah: 24, pageNumber: 82, juzNumber: 5),
    HizbInfo(number: 10, titleArabic: 'الحزب 10', startSurahNumber: 4, startSurahName: 'النساء', startAyah: 88, pageNumber: 92, juzNumber: 5),
    HizbInfo(number: 11, titleArabic: 'الحزب 11', startSurahNumber: 4, startSurahName: 'النساء', startAyah: 148, pageNumber: 102, juzNumber: 6),
    HizbInfo(number: 12, titleArabic: 'الحزب 12', startSurahNumber: 5, startSurahName: 'المائدة', startAyah: 27, pageNumber: 112, juzNumber: 6),
    HizbInfo(number: 13, titleArabic: 'الحزب 13', startSurahNumber: 5, startSurahName: 'المائدة', startAyah: 82, pageNumber: 121, juzNumber: 7),
    HizbInfo(number: 14, titleArabic: 'الحزب 14', startSurahNumber: 6, startSurahName: 'الأنعام', startAyah: 36, pageNumber: 132, juzNumber: 7),
    HizbInfo(number: 15, titleArabic: 'الحزب 15', startSurahNumber: 6, startSurahName: 'الأنعام', startAyah: 111, pageNumber: 142, juzNumber: 8),
    HizbInfo(number: 16, titleArabic: 'الحزب 16', startSurahNumber: 7, startSurahName: 'الأعراف', startAyah: 1, pageNumber: 151, juzNumber: 8),
    HizbInfo(number: 17, titleArabic: 'الحزب 17', startSurahNumber: 7, startSurahName: 'الأعراف', startAyah: 88, pageNumber: 162, juzNumber: 9),
    HizbInfo(number: 18, titleArabic: 'الحزب 18', startSurahNumber: 7, startSurahName: 'الأعراف', startAyah: 171, pageNumber: 172, juzNumber: 9),
    HizbInfo(number: 19, titleArabic: 'الحزب 19', startSurahNumber: 8, startSurahName: 'الأنفال', startAyah: 41, pageNumber: 182, juzNumber: 10),
    HizbInfo(number: 20, titleArabic: 'الحزب 20', startSurahNumber: 9, startSurahName: 'التوبة', startAyah: 34, pageNumber: 192, juzNumber: 10),
    HizbInfo(number: 21, titleArabic: 'الحزب 21', startSurahNumber: 9, startSurahName: 'التوبة', startAyah: 93, pageNumber: 201, juzNumber: 11),
    HizbInfo(number: 22, titleArabic: 'الحزب 22', startSurahNumber: 10, startSurahName: 'يونس', startAyah: 26, pageNumber: 211, juzNumber: 11),
    HizbInfo(number: 23, titleArabic: 'الحزب 23', startSurahNumber: 11, startSurahName: 'هود', startAyah: 6, pageNumber: 222, juzNumber: 12),
    HizbInfo(number: 24, titleArabic: 'الحزب 24', startSurahNumber: 11, startSurahName: 'هود', startAyah: 84, pageNumber: 231, juzNumber: 12),
    HizbInfo(number: 25, titleArabic: 'الحزب 25', startSurahNumber: 12, startSurahName: 'يوسف', startAyah: 53, pageNumber: 242, juzNumber: 13),
    HizbInfo(number: 26, titleArabic: 'الحزب 26', startSurahNumber: 13, startSurahName: 'الرعد', startAyah: 19, pageNumber: 251, juzNumber: 13),
    HizbInfo(number: 27, titleArabic: 'الحزب 27', startSurahNumber: 15, startSurahName: 'الحجر', startAyah: 1, pageNumber: 262, juzNumber: 14),
    HizbInfo(number: 28, titleArabic: 'الحزب 28', startSurahNumber: 16, startSurahName: 'النحل', startAyah: 51, pageNumber: 272, juzNumber: 14),
    HizbInfo(number: 29, titleArabic: 'الحزب 29', startSurahNumber: 17, startSurahName: 'الإسراء', startAyah: 1, pageNumber: 282, juzNumber: 15),
    HizbInfo(number: 30, titleArabic: 'الحزب 30', startSurahNumber: 17, startSurahName: 'الإسراء', startAyah: 99, pageNumber: 292, juzNumber: 15),
    HizbInfo(number: 31, titleArabic: 'الحزب 31', startSurahNumber: 18, startSurahName: 'الكهف', startAyah: 75, pageNumber: 302, juzNumber: 16),
    HizbInfo(number: 32, titleArabic: 'الحزب 32', startSurahNumber: 19, startSurahName: 'مريم', startAyah: 59, pageNumber: 311, juzNumber: 16),
    HizbInfo(number: 33, titleArabic: 'الحزب 33', startSurahNumber: 21, startSurahName: 'الأنبياء', startAyah: 1, pageNumber: 322, juzNumber: 17),
    HizbInfo(number: 34, titleArabic: 'الحزب 34', startSurahNumber: 22, startSurahName: 'الحج', startAyah: 19, pageNumber: 334, juzNumber: 17),
    HizbInfo(number: 35, titleArabic: 'الحزب 35', startSurahNumber: 23, startSurahName: 'المؤمنون', startAyah: 1, pageNumber: 342, juzNumber: 18),
    HizbInfo(number: 36, titleArabic: 'الحزب 36', startSurahNumber: 24, startSurahName: 'النور', startAyah: 21, pageNumber: 352, juzNumber: 18),
    HizbInfo(number: 37, titleArabic: 'الحزب 37', startSurahNumber: 25, startSurahName: 'الفرقان', startAyah: 21, pageNumber: 362, juzNumber: 19),
    HizbInfo(number: 38, titleArabic: 'الحزب 38', startSurahNumber: 26, startSurahName: 'الشعراء', startAyah: 111, pageNumber: 372, juzNumber: 19),
    HizbInfo(number: 39, titleArabic: 'الحزب 39', startSurahNumber: 27, startSurahName: 'النمل', startAyah: 56, pageNumber: 382, juzNumber: 20),
    HizbInfo(number: 40, titleArabic: 'الحزب 40', startSurahNumber: 28, startSurahName: 'القصص', startAyah: 51, pageNumber: 392, juzNumber: 20),
    HizbInfo(number: 41, titleArabic: 'الحزب 41', startSurahNumber: 29, startSurahName: 'العنكبوت', startAyah: 46, pageNumber: 402, juzNumber: 21),
    HizbInfo(number: 42, titleArabic: 'الحزب 42', startSurahNumber: 31, startSurahName: 'لقمان', startAyah: 22, pageNumber: 412, juzNumber: 21),
    HizbInfo(number: 43, titleArabic: 'الحزب 43', startSurahNumber: 33, startSurahName: 'الأحزاب', startAyah: 31, pageNumber: 422, juzNumber: 22),
    HizbInfo(number: 44, titleArabic: 'الحزب 44', startSurahNumber: 34, startSurahName: 'سبأ', startAyah: 24, pageNumber: 431, juzNumber: 22),
    HizbInfo(number: 45, titleArabic: 'الحزب 45', startSurahNumber: 36, startSurahName: 'يس', startAyah: 28, pageNumber: 442, juzNumber: 23),
    HizbInfo(number: 46, titleArabic: 'الحزب 46', startSurahNumber: 37, startSurahName: 'الصافات', startAyah: 145, pageNumber: 451, juzNumber: 23),
    HizbInfo(number: 47, titleArabic: 'الحزب 47', startSurahNumber: 39, startSurahName: 'الزمر', startAyah: 32, pageNumber: 462, juzNumber: 24),
    HizbInfo(number: 48, titleArabic: 'الحزب 48', startSurahNumber: 40, startSurahName: 'غافر', startAyah: 41, pageNumber: 472, juzNumber: 24),
    HizbInfo(number: 49, titleArabic: 'الحزب 49', startSurahNumber: 41, startSurahName: 'فصلت', startAyah: 47, pageNumber: 482, juzNumber: 25),
    HizbInfo(number: 50, titleArabic: 'الحزب 50', startSurahNumber: 43, startSurahName: 'الزخرف', startAyah: 24, pageNumber: 491, juzNumber: 25),
    HizbInfo(number: 51, titleArabic: 'الحزب 51', startSurahNumber: 46, startSurahName: 'الأحقاف', startAyah: 1, pageNumber: 502, juzNumber: 26),
    HizbInfo(number: 52, titleArabic: 'الحزب 52', startSurahNumber: 48, startSurahName: 'الفتح', startAyah: 18, pageNumber: 513, juzNumber: 26),
    HizbInfo(number: 53, titleArabic: 'الحزب 53', startSurahNumber: 51, startSurahName: 'الذاريات', startAyah: 31, pageNumber: 522, juzNumber: 27),
    HizbInfo(number: 54, titleArabic: 'الحزب 54', startSurahNumber: 54, startSurahName: 'القمر', startAyah: 9, pageNumber: 531, juzNumber: 27),
    HizbInfo(number: 55, titleArabic: 'الحزب 55', startSurahNumber: 58, startSurahName: 'المجادلة', startAyah: 1, pageNumber: 542, juzNumber: 28),
    HizbInfo(number: 56, titleArabic: 'الحزب 56', startSurahNumber: 62, startSurahName: 'الجمعة', startAyah: 1, pageNumber: 553, juzNumber: 28),
    HizbInfo(number: 57, titleArabic: 'الحزب 57', startSurahNumber: 67, startSurahName: 'الملك', startAyah: 1, pageNumber: 562, juzNumber: 29),
    HizbInfo(number: 58, titleArabic: 'الحزب 58', startSurahNumber: 72, startSurahName: 'الجن', startAyah: 1, pageNumber: 572, juzNumber: 29),
    HizbInfo(number: 59, titleArabic: 'الحزب 59', startSurahNumber: 78, startSurahName: 'النبأ', startAyah: 1, pageNumber: 582, juzNumber: 30),
    HizbInfo(number: 60, titleArabic: 'الحزب 60', startSurahNumber: 87, startSurahName: 'الأعلى', startAyah: 1, pageNumber: 591, juzNumber: 30),
  ];
}
