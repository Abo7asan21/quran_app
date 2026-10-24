class Reel {
  final String id;
  final String title;
  final String reciterName;
  final String youtubeVideoId;
  final int surahNumber;
  final String surahNameArabic;
  final int startAyah;
  final int endAyah;
  final bool isLiked;

  const Reel({
    required this.id,
    required this.title,
    required this.reciterName,
    required this.youtubeVideoId,
    required this.surahNumber,
    required this.surahNameArabic,
    required this.startAyah,
    required this.endAyah,
    this.isLiked = false,
  });

  Reel copyWith({
    String? id,
    String? title,
    String? reciterName,
    String? youtubeVideoId,
    int? surahNumber,
    String? surahNameArabic,
    int? startAyah,
    int? endAyah,
    bool? isLiked,
  }) {
    return Reel(
      id: id ?? this.id,
      title: title ?? this.title,
      reciterName: reciterName ?? this.reciterName,
      youtubeVideoId: youtubeVideoId ?? this.youtubeVideoId,
      surahNumber: surahNumber ?? this.surahNumber,
      surahNameArabic: surahNameArabic ?? this.surahNameArabic,
      startAyah: startAyah ?? this.startAyah,
      endAyah: endAyah ?? this.endAyah,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  /// 6 Curated High Quality Quran Recitation YouTube Short/Video Seeds
  static const List<Reel> sampleReels = [
    Reel(
      id: 'reel_1',
      title: 'كهيعص • تلاوة خاشعة تصحبك إلى عالم آخر',
      reciterName: 'الشيخ محمد صديق المنشاوي',
      youtubeVideoId: 'g4mHPeM5FcY',
      surahNumber: 19,
      surahNameArabic: 'مريم',
      startAyah: 1,
      endAyah: 15,
    ),
    Reel(
      id: 'reel_2',
      title: 'فبأي آلاء ربكما تكذبان • تلاوة خاشعة آثرة',
      reciterName: 'الشيخ عبد الباسط عبد الصمد',
      youtubeVideoId: '9l1YQWJ32oM',
      surahNumber: 55,
      surahNameArabic: 'الرحمن',
      startAyah: 1,
      endAyah: 16,
    ),
    Reel(
      id: 'reel_3',
      title: 'تبارك الذي بيده الملك وهو على كل شيء قدير',
      reciterName: 'الشيخ مشاري بن راشد العفاسي',
      youtubeVideoId: 'fA5mH1lZ8_0',
      surahNumber: 67,
      surahNameArabic: 'الملك',
      startAyah: 1,
      endAyah: 12,
    ),
    Reel(
      id: 'reel_4',
      title: 'لو أنزلنا هذا القرآن على جبل لفرأيته خاشعاً',
      reciterName: 'الشيخ محمود خليل الحصري',
      youtubeVideoId: 'h8qU0A66K-w',
      surahNumber: 59,
      surahNameArabic: 'الحشر',
      startAyah: 21,
      endAyah: 24,
    ),
    Reel(
      id: 'reel_5',
      title: 'والفجر وليال عشر • تلاوة باكية تصعد للقلب',
      reciterName: 'الشيخ ياسر الدوسري',
      youtubeVideoId: 'v8D9Yw2K9Gk',
      surahNumber: 89,
      surahNameArabic: 'الفجر',
      startAyah: 1,
      endAyah: 14,
    ),
    Reel(
      id: 'reel_6',
      title: 'يس والقرآن الحكيم • إنك لمن المرسلين',
      reciterName: 'الشيخ ماهر المعيقلي',
      youtubeVideoId: 'W8f2HlV0n6w',
      surahNumber: 36,
      surahNameArabic: 'يس',
      startAyah: 1,
      endAyah: 12,
    ),
  ];
}
