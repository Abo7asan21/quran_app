class TafsirItem {
  final int surahNumber;
  final int ayahNumber;
  final String tafsirText;
  final String tafsirBookName;

  const TafsirItem({
    required this.surahNumber,
    required this.ayahNumber,
    required this.tafsirText,
    this.tafsirBookName = 'التفسير الميسر',
  });
}
