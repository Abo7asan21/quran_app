class TafsirItem {
  final int surahNumber;
  final int ayahNumber;
  final String tafsirText;
  final String tafsirBookName;
  final String bookId;
  final String author;

  const TafsirItem({
    required this.surahNumber,
    required this.ayahNumber,
    required this.tafsirText,
    this.tafsirBookName = 'الأمثل في تفسير كتاب الله',
    this.bookId = 'amthal',
    this.author = 'الشيخ ناصر مكارم الشيرازي',
  });
}
