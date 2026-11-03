class Ayah {
  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String textUthmani;
  final String textSimple;
  final String? textEnglish;
  final int pageNumber;
  final int juzNumber;
  final int hizbNumber;
  final int rubNumber;
  final bool sajdah;

  const Ayah({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.textUthmani,
    required this.textSimple,
    this.textEnglish,
    required this.pageNumber,
    required this.juzNumber,
    this.hizbNumber = 1,
    this.rubNumber = 1,
    this.sajdah = false,
  });

  /// Formatted Arabic Ayah End Symbol ﴿١﴾
  String get ayahEndSymbol => ' ﴿${_toArabicDigits(ayahNumber)}﴾';

  /// Arabic representation of Ayah Number e.g. "١"
  String get ayahNumberArabic => _toArabicDigits(ayahNumber);

  static String _toArabicDigits(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String numStr = number.toString();
    for (int i = 0; i < english.length; i++) {
      numStr = numStr.replaceAll(english[i], arabic[i]);
    }
    return numStr;
  }
}
