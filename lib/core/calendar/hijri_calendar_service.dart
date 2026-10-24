import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents a Hijri Date according to Taqweem Al-Hadee (تقويم الهادي)
class HijriDate {
  final int year;
  final int month;
  final int day;
  final String monthName;
  final String dayName;

  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
    required this.monthName,
    required this.dayName,
  });

  String formatFull() => '$dayName، $day $monthName $year هـ';
  String formatShort() => '$day $monthName $year هـ';
  String formatMedium() => '$day $monthName';

  @override
  String toString() => formatFull();
}

/// Represents an authentic Islamic Occasion for Ahl al-Bayt (ع)
class IslamicOccasion {
  final int month;
  final int day;
  final String title;
  final String description;
  final bool isCelebration; // true = Joy/Mawlid/Eid, false = Grief/Shahadah

  const IslamicOccasion({
    required this.month,
    required this.day,
    required this.title,
    required this.description,
    this.isCelebration = true,
  });
}

/// Service managing Taqweem Al-Hadee calculations and Ahl al-Bayt occasions
class HijriCalendarService {
  static const String _offsetPrefsKey = 'taqweem_alhadee_day_offset';

  static const List<String> hijriMonthNames = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'شهر رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const Map<int, String> arabicWeekdayNames = {
    DateTime.saturday: 'السبت',
    DateTime.sunday: 'الأحد',
    DateTime.monday: 'الإثنين',
    DateTime.tuesday: 'الثلاثاء',
    DateTime.wednesday: 'الأربعاء',
    DateTime.thursday: 'الخميس',
    DateTime.friday: 'الجمعة',
  };

  /// Authentic Ahl al-Bayt (ع) Occasions matching Taqweem Al-Hadee
  static const List<IslamicOccasion> occasions = [
    // --- محرم الحرام ---
    IslamicOccasion(month: 1, day: 1, title: 'رأس السنة الهجرية', description: 'بداية العام الهجري الجديد 1448 هـ', isCelebration: true),
    IslamicOccasion(month: 1, day: 2, title: 'ورود الإمام الحسين (ع) كربلاء', description: 'نزول سيد الشهداء وأصحابه أرض كربلاء سنة 61 هـ', isCelebration: false),
    IslamicOccasion(month: 1, day: 7, title: 'حصار الماء عن معسكر الحسين (ع)', description: 'منع الماء عن خيام الإمام الحسين وعياله وأطفاله', isCelebration: false),
    IslamicOccasion(month: 1, day: 9, title: 'يوم تاسوعاء', description: 'حصار مخيم الإمام الحسين (ع) وإحكام الطوق على أهل البيت', isCelebration: false),
    IslamicOccasion(month: 1, day: 10, title: 'يوم عاشوراء', description: 'استشهاد الإمام الحسين (ع) وأهل بيته وأصحابه الأبرار بكربلاء', isCelebration: false),
    IslamicOccasion(month: 1, day: 12, title: 'دفن أجساد شهداء الطف', description: 'دفن الإمام الحسين والشهداء بإشراف الإمام زين العابدين (ع)', isCelebration: false),
    IslamicOccasion(month: 1, day: 25, title: 'شهادة الإمام علي بن الحسين السجاد (ع)', description: 'استشهاد الإمام زين العابدين (ع) مسموماً سنة 95 هـ', isCelebration: false),

    // --- صفر الخير ---
    IslamicOccasion(month: 2, day: 1, title: 'ورود سبايا كربلاء إلى الشام', description: 'دخول موكب السبايا ورؤوس الشهداء إلى دمشق الشام', isCelebration: false),
    IslamicOccasion(month: 2, day: 7, title: 'شهادة الإمام الحسن المجتبى (ع)', description: 'استشهاد كريم أهل البيت الإمام الحسن السبط (ع) (رواية)', isCelebration: false),
    IslamicOccasion(month: 2, day: 7, title: 'ميلاد الإمام موسى الكاظم (ع)', description: 'ولادة الإمام السابع باب الحوائج (ع) في الأبواء', isCelebration: true),
    IslamicOccasion(month: 2, day: 17, title: 'شهادة الإمام الرضا (ع)', description: 'استشهاد الإمام علي بن موسى الرضا (ع) في طوس (رواية)', isCelebration: false),
    IslamicOccasion(month: 2, day: 20, title: 'أربعينية الإمام الحسين (ع)', description: 'زيارة الأربعين المباركة ورجوع السبايا إلى كربلاء', isCelebration: false),
    IslamicOccasion(month: 2, day: 28, title: 'وفاة النبي الأكرم محمد (ص)', description: 'رحيل خاتم الأنبياء والمرسلين نبي الرحمة محمد (ص)', isCelebration: false),
    IslamicOccasion(month: 2, day: 30, title: 'شهادة الإمام علي بن موسى الرضا (ع)', description: 'استشهاد الإمام الرضا (ع) مسموماً بغدر المأمون العباسي سنة 203 هـ', isCelebration: false),

    // --- ربيع الأول ---
    IslamicOccasion(month: 3, day: 1, title: 'ليلة المبيت والهجرة النبوية', description: 'فداء أمير المؤمنين علي (ع) للنبي في فراشه وخروج النبي إلى الغار', isCelebration: true),
    IslamicOccasion(month: 3, day: 8, title: 'شهادة الإمام الحسن العسكري (ع)', description: 'استشهاد الإمام الحادي عشر مسموماً في سامراء سنة 260 هـ', isCelebration: false),
    IslamicOccasion(month: 3, day: 9, title: 'تتويج الإمام المهدي (عج)', description: 'بدء إمامة بقية الله الأعظم الحجة بن الحسن المهدي (عج)', isCelebration: true),
    IslamicOccasion(month: 3, day: 17, title: 'ميلاد الرسول الأعظم (ص) والإمام الصادق (ع)', description: 'ولادة نبي الرحمة محمد (ص) وحفيده الإمام جعفر الصادق (ع)', isCelebration: true),

    // --- ربيع الآخر ---
    IslamicOccasion(month: 4, day: 8, title: 'ميلاد الإمام الحسن العسكري (ع)', description: 'ولادة الإمام الحادي عشر والد القائم المؤمل في المدينة المنورة', isCelebration: true),
    IslamicOccasion(month: 4, day: 10, title: 'وفاة السيدة فاطمة المعصومة (ع)', description: 'رحيل كريمة أهل البيت أخت الإمام الرضا (ع) بمدينة قم', isCelebration: false),

    // --- جمادى الأولى ---
    IslamicOccasion(month: 5, day: 5, title: 'ميلاد السيدة زينب الكبرى (ع)', description: 'ولادة بطلة كربلاء وعقيلة بني هاشم (ع)', isCelebration: true),
    IslamicOccasion(month: 5, day: 13, title: 'شهادة السيدة فاطمة الزهراء (ع)', description: 'الفاطمية الأولى: شهادة سيدة نساء العالمين (رواية 75 يوماً)', isCelebration: false),

    // --- جمادى الآخرة ---
    IslamicOccasion(month: 6, day: 3, title: 'شهادة الصديقة فاطمة الزهراء (ع)', description: 'الفاطمية الثانية: شهادة بضعة الرسول (ع) المظلومة (رواية 95 يوماً)', isCelebration: false),
    IslamicOccasion(month: 6, day: 20, title: 'ميلاد سيدة نساء العالمين الزهراء (ع)', description: 'ولادة أم الأئمة الأطهار الكوثر فاطمة الزهراء (ع)', isCelebration: true),

    // --- رجب الأصب ---
    IslamicOccasion(month: 7, day: 1, title: 'ميلاد الإمام محمد الباقر (ع)', description: 'ولادة باقر علم الأولين والآخرين (ع) سنة 57 هـ', isCelebration: true),
    IslamicOccasion(month: 7, day: 2, title: 'ميلاد الإمام علي الهادي (ع)', description: 'ولادة الإمام العاشر النقي الهادي (ع) في صريا', isCelebration: true),
    IslamicOccasion(month: 7, day: 3, title: 'شهادة الإمام علي الهادي (ع)', description: 'استشهاد الإمام الهادي (ع) مسموماً في سامراء سنة 254 هـ', isCelebration: false),
    IslamicOccasion(month: 7, day: 10, title: 'ميلاد الإمام محمد الجواد (ع)', description: 'ولادة الإمام التاسع باب المراد محمد بن علي الجواد (ع)', isCelebration: true),
    IslamicOccasion(month: 7, day: 13, title: 'ميلاد أمير المؤمنين علي بن أبي طالب (ع)', description: 'ولادة أسد الله الغالب في جوف الكعبة المشرفة سنة 30 قبل الهجرة', isCelebration: true),
    IslamicOccasion(month: 7, day: 15, title: 'وفاة السيدة زينب الحوراء (ع)', description: 'رحيل عقيلة الهاشميين وشريكة الحسين في نهضته', isCelebration: false),
    IslamicOccasion(month: 7, day: 25, title: 'شهادة الإمام موسى الكاظم (ع)', description: 'استشهاد الإمام الكاظم (ع) في سجن هارون العباسي ببغداد', isCelebration: false),
    IslamicOccasion(month: 7, day: 27, title: 'المبعث النبوي الشريف', description: 'نزول جبرائيل بالوحي على النبي محمد (ص) في غار حراء (عيد المبعث)', isCelebration: true),

    // --- شعبان المعظم ---
    IslamicOccasion(month: 8, day: 3, title: 'ميلاد الإمام الحسين (ع)', description: 'ولادة سيد الشهداء وريحانة الرسول في المدينة المنورة سنة 4 هـ', isCelebration: true),
    IslamicOccasion(month: 8, day: 4, title: 'ميلاد أبي الفضل العباس (ع)', description: 'ولادة قمر بني هاشم وساقي عطاشى كربلاء سنة 26 هـ', isCelebration: true),
    IslamicOccasion(month: 8, day: 5, title: 'ميلاد الإمام علي زين العابدين (ع)', description: 'ولادة الإمام الرابع السجاد فخر الساجدين (ع) سنة 38 هـ', isCelebration: true),
    IslamicOccasion(month: 8, day: 11, title: 'ميلاد علي الأكبر (ع)', description: 'ولادة شبيه المصطفى خَلقاً وخُلقاً ومنطقاً علي الأكبر بن الحسين', isCelebration: true),
    IslamicOccasion(month: 8, day: 15, title: 'ميلاد الإمام المهدي المنتظر (عج)', description: 'ولادة أمل المستضعفين وخاتم الأوصياء الحجة بن الحسن في سامراء سنة 255 هـ', isCelebration: true),

    // --- شهر رمضان المبارك ---
    IslamicOccasion(month: 9, day: 1, title: 'أول شهر رمضان المبارك', description: 'حلول شهر الله الأعظم شهر الصيام والرحمة والمغفرة', isCelebration: true),
    IslamicOccasion(month: 9, day: 10, title: 'وفاة السيدة خديجة الكبرى (ع)', description: 'رحيل أم المؤمنين وناصرة رسول الله (ص) في عام الحزن', isCelebration: false),
    IslamicOccasion(month: 9, day: 15, title: 'ميلاد الإمام الحسن المجتبى (ع)', description: 'ولادة السبط الأكبر ورائد الصلح والسلام سنة 3 هـ', isCelebration: true),
    IslamicOccasion(month: 9, day: 19, title: 'جرح أمير المؤمنين (ع) / ليلة القدر', description: 'ضربة ابن ملجم المرادي لعلي بن أبي طالب (ع) في محراب الكوفة وليلة القدر الأولى', isCelebration: false),
    IslamicOccasion(month: 9, day: 21, title: 'شهادة أمير المؤمنين علي (ع)', description: 'فوز علي بالشهادة في بيت الله ومحراب صلاته سنة 40 هـ', isCelebration: false),
    IslamicOccasion(month: 9, day: 23, title: 'ليلة القدر الكبرى المباركة', description: 'ليلة الجهني المعظمة ليلة نزول القرآن الكريم وتقدير الآجال والأرزاق', isCelebration: true),

    // --- شوال المكرم ---
    IslamicOccasion(month: 10, day: 1, title: 'عيد الفطر المبارك', description: 'يوم الجائزة وإتمام شهر الصيام والعبادة', isCelebration: true),
    IslamicOccasion(month: 10, day: 8, title: 'يوم البقيع العالمي', description: 'ذكرى فاجعة هدم قبور أئمة البقيع الأطهار (ع) سنة 1344 هـ', isCelebration: false),
    IslamicOccasion(month: 10, day: 25, title: 'شهادة الإمام جعفر الصادق (ع)', description: 'استشهاد رئيس المذهب الجعفري الإمام الصادق (ع) مسموماً سنة 148 هـ', isCelebration: false),

    // --- ذو القعدة الحرام ---
    IslamicOccasion(month: 11, day: 1, title: 'ميلاد السيدة فاطمة المعصومة (ع)', description: 'ولادة كريمة آل محمد في المدينة المنورة سنة 173 هـ', isCelebration: true),
    IslamicOccasion(month: 11, day: 11, title: 'ميلاد الإمام الرضا (ع)', description: 'ولادة شمس الشموس وأنيس النفوس علي بن موسى الرضا (ع) سنة 148 هـ', isCelebration: true),
    IslamicOccasion(month: 11, day: 25, title: 'يوم دحو الأرض', description: 'انبساط الأرض من تحت الكعبة المشرفة واستحباب صيامه وعبادته', isCelebration: true),
    IslamicOccasion(month: 11, day: 29, title: 'شهادة الإمام محمد الجواد (ع)', description: 'استشهاد الإمام الجواد (ع) في بغداد مسموماً بغدر المعتصم سنة 220 هـ', isCelebration: false),

    // --- ذو الحجة الحرام ---
    IslamicOccasion(month: 12, day: 1, title: 'زواج النورين (علي والزهراء ع)', description: 'اقتران أمير المؤمنين علي بالصديقة الطاهرة فاطمة الزهراء (ع)', isCelebration: true),
    IslamicOccasion(month: 12, day: 7, title: 'شهادة الإمام محمد الباقر (ع)', description: 'استشهاد الإمام الباقر (ع) مسموماً بالمدينة سنة 114 هـ', isCelebration: false),
    IslamicOccasion(month: 12, day: 8, title: 'يوم التروية / خروج الحسين لكربلاء', description: 'خروج الإمام الحسين (ع) من مكة المكرمة متوجهاً إلى العراق سنة 60 هـ', isCelebration: false),
    IslamicOccasion(month: 12, day: 9, title: 'يوم عرفة / شهادة مسلم بن عقيل (ع)', description: 'وقفة الحجيج بعرفات واستشهاد سفير الحسين مسلم بن عقيل في الكوفة', isCelebration: false),
    IslamicOccasion(month: 12, day: 10, title: 'عيد الأضحى المبارك', description: 'يوم النحر وذروة مناسك الحج الإبراهيمي الأعظم', isCelebration: true),
    IslamicOccasion(month: 12, day: 15, title: 'ميلاد الإمام علي الهادي (ع)', description: 'ولادة الإمام العاشر النقي التقي (ع) (رواية مشهورة)', isCelebration: true),
    IslamicOccasion(month: 12, day: 18, title: 'عيد الغدير الأغر (عيد الله الأكبر)', description: 'إعلان ولاية وخلافة أمير المؤمنين علي بن أبي طالب (ع) في غدير خم سنة 10 هـ', isCelebration: true),
    IslamicOccasion(month: 12, day: 24, title: 'يوم المباهلة والتصدق بالخاتم', description: 'مباهلة النبي لنصارى نجران بنَفْسِه وأهله ونزول آية التصدق بالخاتم', isCelebration: true),
    IslamicOccasion(month: 12, day: 25, title: 'نزول سورة الإنسان (هل أتى)', description: 'نزول سورة الدهر تكريماً لإطعام أهل البيت المسكين واليتيم والأسير', isCelebration: true),
  ];

  static final Map<int, DateTime> _yearEpochs = {
    1445: DateTime(2023, 7, 19),
    1446: DateTime(2024, 7, 7),
    1447: DateTime(2025, 6, 26),
    1448: DateTime(2026, 6, 16),
    1449: DateTime(2027, 6, 6),
    1450: DateTime(2028, 5, 25),
  };

  static final Map<int, List<int>> _yearMonthLengths = {
    1445: [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29],
    1446: [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 30],
    1447: [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29],
    1448: [30, 29, 30, 30, 29, 30, 29, 30, 29, 30, 29, 30],
    1449: [29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30],
    1450: [30, 29, 30, 29, 30, 29, 30, 30, 29, 30, 29, 29],
  };

  /// Converts a Gregorian DateTime to a Taqweem Al-Hadee Hijri Date with [offsetDays]
  static HijriDate convert(DateTime gregorianDate, {int offsetDays = 0}) {
    final pureDate = DateTime(gregorianDate.year, gregorianDate.month, gregorianDate.day);
    final adjustedDate = pureDate.add(Duration(days: offsetDays));

    // 1. Check calibrated Taqweem Al-Hadee table
    for (final year in _yearEpochs.keys) {
      final start = _yearEpochs[year]!;
      final nextYear = year + 1;
      final nextStart = _yearEpochs[nextYear] ?? start.add(const Duration(days: 355));

      if (!adjustedDate.isBefore(start) && adjustedDate.isBefore(nextStart)) {
        int daysDiff = adjustedDate.difference(start).inDays;
        final lengths = _yearMonthLengths[year] ?? List.filled(12, 30);

        for (int m = 1; m <= 12; m++) {
          final mLen = lengths[m - 1];
          if (daysDiff < mLen) {
            final day = daysDiff + 1;
            final monthName = hijriMonthNames[m - 1];
            final dayName = arabicWeekdayNames[adjustedDate.weekday] ?? 'اليوم';
            return HijriDate(
              year: year,
              month: m,
              day: day,
              monthName: monthName,
              dayName: dayName,
            );
          }
          daysDiff -= mLen;
        }
      }
    }

    // 2. Fallback to astronomical calculation for dates outside calibrated table
    final year = adjustedDate.year;
    final month = adjustedDate.month;
    final day = adjustedDate.day;

    final int a = ((14 - month) / 12).floor();
    final int y = year + 4800 - a;
    final int m = month + 12 * a - 3;
    final int jdn = day +
        ((153 * m + 2) / 5).floor() +
        365 * y +
        (y / 4).floor() -
        (y / 100).floor() +
        (y / 400).floor() -
        32045;

    final int l = jdn - 1948440 + 10632;
    final int n = ((l - 1) / 10631).floor();
    final int l1 = l - 10631 * n + 354;
    final int j = (((10985 - l1) / 5316).floor()) * (((50 * l1) / 17719).floor()) +
        ((l1 / 5670).floor()) * (((43 * l1) / 15238).floor());
    final int l2 = l1 -
        (((30 - j) / 15).floor()) * (((17719 * j) / 50).floor()) -
        ((j / 16).floor()) * (((15238 * j) / 43).floor()) +
        29;
    final int hMonth = ((24 * l2) / 709).floor();
    final int hDay = l2 - ((709 * hMonth) / 24).floor();
    final int hYear = 30 * n + j - 30;

    final safeMonth = hMonth.clamp(1, 12);
    final monthName = hijriMonthNames[safeMonth - 1];
    final dayName = arabicWeekdayNames[adjustedDate.weekday] ?? 'اليوم';

    return HijriDate(
      year: hYear,
      month: safeMonth,
      day: hDay.clamp(1, 30),
      monthName: monthName,
      dayName: dayName,
    );
  }

  /// Converts a Taqweem Al-Hadee Hijri Date to Gregorian DateTime
  static DateTime hijriToGregorian({
    required int year,
    required int month,
    required int day,
    int offsetDays = 0,
  }) {
    // 1. Table lookup for calibrated years
    if (_yearEpochs.containsKey(year)) {
      final start = _yearEpochs[year]!;
      final lengths = _yearMonthLengths[year] ?? List.filled(12, 30);
      int days = 0;
      for (int m = 1; m < month; m++) {
        days += lengths[m - 1];
      }
      days += (day - 1);
      final rawDate = start.add(Duration(days: days));
      return rawDate.subtract(Duration(days: offsetDays));
    }

    // 2. Astronomical formula fallback
    final int jdn = ((11 * year + 3) / 30).floor() +
        354 * year +
        30 * month -
        ((month - 1) / 2).floor() +
        day +
        1948440 -
        385 -
        offsetDays;

    int l = jdn + 68569;
    final int n = ((4 * l) / 146097).floor();
    l = l - ((146097 * n + 3) / 4).floor();
    final int i = ((4000 * (l + 1)) / 1461001).floor();
    l = l - ((1461 * i) / 4).floor() + 31;
    final int j = ((80 * l) / 2447).floor();
    final int gDay = l - ((2447 * j) / 80).floor();
    l = (j / 11).floor();
    final int gMonth = j + 2 - 12 * l;
    final int gYear = 100 * (n - 49) + i + l;

    return DateTime(gYear, gMonth, gDay);
  }

  /// Returns the number of days in a given Hijri month (29 or 30 days)
  static int getDaysInMonth(int year, int month, {int offsetDays = 0}) {
    if (_yearMonthLengths.containsKey(year)) {
      return _yearMonthLengths[year]![month - 1];
    }
    final gregDay30 = hijriToGregorian(year: year, month: month, day: 30, offsetDays: offsetDays);
    final check = convert(gregDay30, offsetDays: offsetDays);
    if (check.month == month && check.day == 30) {
      return 30;
    }
    return 29;
  }

  /// Finds today's Ahl al-Bayt occasion if one exists
  static IslamicOccasion? getTodayOccasion(HijriDate hijriDate) {
    for (final occ in occasions) {
      if (occ.month == hijriDate.month && occ.day == hijriDate.day) {
        return occ;
      }
    }
    return null;
  }

  /// Returns occasion for a specific month and day
  static IslamicOccasion? getOccasion(int month, int day) {
    for (final occ in occasions) {
      if (occ.month == month && occ.day == day) {
        return occ;
      }
    }
    return null;
  }

  /// Returns all occasions for a given Hijri month
  static List<IslamicOccasion> getOccasionsForMonth(int month) {
    return occasions.where((occ) => occ.month == month).toList();
  }

  /// Loads manual offset from SharedPreferences
  static Future<int> getSavedOffset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_offsetPrefsKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Saves manual offset to SharedPreferences
  static Future<void> saveOffset(int offset) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_offsetPrefsKey, offset);
    } catch (e) {
      debugPrint('Error saving calendar offset: $e');
    }
  }
}

/// State notifier for Taqweem Al-Hadee offset (±2 days)
class HijriOffsetNotifier extends StateNotifier<int> {
  HijriOffsetNotifier() : super(0) {
    _load();
  }

  Future<void> _load() async {
    state = await HijriCalendarService.getSavedOffset();
  }

  Future<void> setOffset(int offset) async {
    state = offset;
    await HijriCalendarService.saveOffset(offset);
  }
}

final hijriOffsetProvider =
    StateNotifierProvider<HijriOffsetNotifier, int>((ref) {
  return HijriOffsetNotifier();
});

/// Current Hijri Date provider matching today's date & user offset
final todayHijriDateProvider = Provider<HijriDate>((ref) {
  final offset = ref.watch(hijriOffsetProvider);
  return HijriCalendarService.convert(DateTime.now(), offsetDays: offset);
});

/// Current Islamic Occasion provider for today
final todayOccasionProvider = Provider<IslamicOccasion?>((ref) {
  final hijriDate = ref.watch(todayHijriDateProvider);
  return HijriCalendarService.getTodayOccasion(hijriDate);
});
