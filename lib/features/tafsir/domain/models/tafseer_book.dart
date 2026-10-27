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
    this.isBundled = false,
  });

  /// The 8 classical and contemporary Shia & comprehensive tafseer works
  static const List<TafseerBook> allBooks = [
    TafseerBook(
      id: 'amthal',
      title: 'الأمثل في تفسير كتاب الله',
      shortTitle: 'الأمثل',
      author: 'الشيخ ناصر مكارم الشيرازي',
      description: 'تفسير بياني وتربوي واجتماعي معاصر بلغة رصينة وشاملة',
      approxSizeMb: 85.0,
      isBundled: false,
    ),
    TafseerBook(
      id: 'mizan',
      title: 'الميزان في تفسير القرآن',
      shortTitle: 'الميزان',
      author: 'العلامة السيد محمد حسين الطباطبائي',
      description: 'المنهج الفكري القرآني الخالد وتفسير القرآن بالقرآن',
      approxSizeMb: 271.0,
      isBundled: false,
    ),
    TafseerBook(
      id: 'majma',
      title: 'مجمع البيان في تفسير القرآن',
      shortTitle: 'مجمع البيان',
      author: 'الشيخ أمين الإسلام الطبرسي',
      description: 'جامع القراءات واللغة والإعراب والبلاغة وأسباب النزول',
      approxSizeMb: 70.0,
      isBundled: false,
    ),
    TafseerBook(
      id: 'burhan',
      title: 'البرهان في تفسير القرآن',
      shortTitle: 'البرهان',
      author: 'السيد هاشم البحراني',
      description: 'التفسير الأثري الروائي الحافل بأحاديث وروايات أهل البيت (ع)',
      approxSizeMb: 1.0,
      isBundled: false,
    ),
    TafseerBook(
      id: 'tibyan',
      title: 'التبيان في تفسير القرآن',
      shortTitle: 'التبيان',
      author: 'الشيخ محمد بن الحسن الطوسي',
      description: 'أول تفسير إمامي جامع لمختلف علوم القرآن والأصول واللغة',
      approxSizeMb: 1.0,
      isBundled: false,
    ),
    TafseerBook(
      id: 'mawahib',
      title: 'مواهب الرحمن في تفسير القرآن',
      shortTitle: 'مواهب الرحمن',
      author: 'السيد عبد الأعلى السبزواري',
      description: 'تفسير تحليلي فقهي معرفي يعنى بلطائف المعاني وإشراقات التوحيد',
      approxSizeMb: 1.0,
      isBundled: false,
    ),
    TafseerBook(
      id: 'bayan',
      title: 'البيان في تفسير القرآن',
      shortTitle: 'البيان',
      author: 'زعيم الحوزة العلمية السيد الخوئي',
      description: 'تحقيق أصولي وتفسير استدلالي رائد لعلوم القرآن وسورة الفاتحة',
      approxSizeMb: 1.0,
      isBundled: false,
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
    return allBooks.firstWhere(
      (b) => b.id == id,
      orElse: () => allBooks.first,
    );
  }
}
