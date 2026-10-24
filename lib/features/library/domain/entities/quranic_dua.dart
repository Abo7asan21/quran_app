class QuranicDua {
  final String title;
  final String textArabic;
  final String surahNameArabic;
  final int surahNumber;
  final int ayahNumber;

  const QuranicDua({
    required this.title,
    required this.textArabic,
    required this.surahNameArabic,
    required this.surahNumber,
    required this.ayahNumber,
  });

  static const List<QuranicDua> defaultDuas = [
    QuranicDua(
      title: 'دعاء بالحسنة في الدنيا والآخرة',
      textArabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      surahNameArabic: 'البقرة',
      surahNumber: 2,
      ayahNumber: 201,
    ),
    QuranicDua(
      title: 'دعاء شرح الصدر وتيسير الأمر',
      textArabic: 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً مِّن لِّسَانِي يَفْقَهُوا قَوْلِي',
      surahNameArabic: 'طه',
      surahNumber: 20,
      ayahNumber: 25,
    ),
    QuranicDua(
      title: 'دعاء الثبات وهداية القلب',
      textArabic: 'رَبَّنَا لاَ تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً إِنَّكَ أَنتَ الْوَهَّابُ',
      surahNameArabic: 'آل عمران',
      surahNumber: 3,
      ayahNumber: 8,
    ),
    QuranicDua(
      title: 'دعاء بالرحمة للوالدين',
      textArabic: 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      surahNameArabic: 'الإسراء',
      surahNumber: 17,
      ayahNumber: 24,
    ),
    QuranicDua(
      title: 'دعاء بالذرية الطيبة',
      textArabic: 'رَبِّ هَبْ لِي مِن لَّدُنكَ ذُرِّيَّةً طَيِّبَةً إِنَّكَ سَمِيعُ الدُّعَاءِ',
      surahNameArabic: 'آل عمران',
      surahNumber: 3,
      ayahNumber: 38,
    ),
    QuranicDua(
      title: 'دعاء لصلاح الزوج والذرية',
      textArabic: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
      surahNameArabic: 'الفرقان',
      surahNumber: 25,
      ayahNumber: 74,
    ),
    QuranicDua(
      title: 'دعاء إقامة الصلاة',
      textArabic: 'رَبِّ اجْعَلْنِي مُقِيمَ الصَّلاةِ وَمِن ذُرِّيَّتِي رَبَّنَا وَتَقَبَّلْ دُعَاءِ',
      surahNameArabic: 'إبراهيم',
      surahNumber: 14,
      ayahNumber: 40,
    ),
    QuranicDua(
      title: 'دعاء المغفرة للمؤمنين يوم الحساب',
      textArabic: 'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
      surahNameArabic: 'إبراهيم',
      surahNumber: 14,
      ayahNumber: 41,
    ),
  ];
}
