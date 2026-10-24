class Reciter {
  final String id;
  final String nameArabic;
  final String nameEnglish;
  final String baseUrl;
  final String fullSurahBaseUrl;

  const Reciter({
    required this.id,
    required this.nameArabic,
    required this.nameEnglish,
    required this.baseUrl,
    required this.fullSurahBaseUrl,
  });

  static const List<Reciter> defaultReciters = [
    Reciter(
      id: 'alafasy',
      nameArabic: 'مشاري راشد العفاسي',
      nameEnglish: 'Mishary Rashid Alafasy',
      baseUrl: 'https://everyayah.com/data/Alafasy_128kbps/',
      fullSurahBaseUrl: 'https://server8.mp3quran.net/afs/',
    ),
    Reciter(
      id: 'husary',
      nameArabic: 'محمود خليل الحصري',
      nameEnglish: 'Mahmoud Khalil Al-Husary',
      baseUrl: 'https://everyayah.com/data/Husary_128kbps/',
      fullSurahBaseUrl: 'https://server13.mp3quran.net/husr/',
    ),
    Reciter(
      id: 'minshawy',
      nameArabic: 'محمد صديق المنشاوي',
      nameEnglish: 'Muhammad Siddiq Al-Minshawi',
      baseUrl: 'https://everyayah.com/data/Minshawy_Murattal_128kbps/',
      fullSurahBaseUrl: 'https://server10.mp3quran.net/minsh/',
    ),
    Reciter(
      id: 'abdulbasit',
      nameArabic: 'عبد الباسط عبد الصمد',
      nameEnglish: 'Abdul Basit (Murattal)',
      baseUrl: 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps/',
      fullSurahBaseUrl: 'https://server7.mp3quran.net/basit/',
    ),
  ];
}
