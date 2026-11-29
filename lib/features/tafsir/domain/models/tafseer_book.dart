class TafseerBook {
  final String id;
  final String title;
  final String shortTitle;
  final String author;
  final String description;
  final double approxSizeMb;
  final bool isBundled;

  const TafseerBook({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.author,
    required this.description,
    this.approxSizeMb = 1.0,
    this.isBundled = true,
  });

  /// The 7 pre-installed 100% offline authentic Tafseer works bundled in assets/database/
  static const List<TafseerBook> allBooks = [
    TafseerBook(
      id: 'amthal',
      title: 'الأمثل في تفسير كتاب الله',
      shortTitle: 'الأمثل',
      author: 'الشيخ ناصر مكارم الشيرازي',
      description: 'تفسير بياني وتربوي واجتماعي معاصر بلغة رصينة وشاملة',
      approxSizeMb: 22.8,
      isBundled: true,
    ),
    TafseerBook(
      id: 'mizan',
      title: 'الميزان في تفسير القرآن',
      shortTitle: 'الميزان',
      author: 'العلامة السيد محمد حسين الطباطبائي',
      description: 'المنهج الفكري القرآني الخالد وتفسير القرآن بالقرآن',
      approxSizeMb: 22.6,
      isBundled: true,
    ),
    TafseerBook(
      id: 'majma',
      title: 'مجمع البيان في تفسير القرآن',
      shortTitle: 'مجمع البيان',
      author: 'الشيخ أمين الإسلام الطبرسي',
      description: 'جامع القراءات واللغة والإعراب والبلاغة وأسباب النزول',
      approxSizeMb: 13.9,
      isBundled: true,
    ),
    TafseerBook(
      id: 'ahl_albayt',
      title: 'تفسير أهل البيت (روايات)',
      shortTitle: 'أهل البيت',
      author: 'موسوعة الروايات التفسيرية المأثورة',
      description: 'التفسير الأثري الروائي الحافل بأحاديث وروايات أهل البيت (ع)',
      approxSizeMb: 21.2,
      isBundled: true,
    ),
    TafseerBook(
      id: 'noor',
      title: 'تفسير النور',
      shortTitle: 'النور',
      author: 'الشيخ محسن قراءتي',
      description: 'تفسير تربوي معاصر يركز على الدلالات العملية والإشارات القرآنية',
      approxSizeMb: 13.4,
      isBundled: true,
    ),
    TafseerBook(
      id: 'amthal_mukhtasar',
      title: 'الأمثل (مختصر)',
      shortTitle: 'الأمثل مختصر',
      author: 'الشيخ ناصر مكارم الشيرازي',
      description: 'خلاصة مركزة وميسرة لأبرز معاني وتوجيهات التفسير الأمثل',
      approxSizeMb: 8.5,
      isBundled: true,
    ),
    TafseerBook(
      id: 'muyassar',
      title: 'التفسير الميسر',
      shortTitle: 'الميسر',
      author: 'نخبة من العلماء',
      description: 'تفسير مختصر وسهل العبارة يوضح المعاني بأسلوب يسير',
      approxSizeMb: 5.8,
      isBundled: true,
    ),
  ];

  static TafseerBook getById(String id) {
    final normalized = id == 'burhan' ? 'ahl_albayt' : id;
    return allBooks.firstWhere(
      (b) => b.id == normalized,
      orElse: () => allBooks.first,
    );
  }
}
