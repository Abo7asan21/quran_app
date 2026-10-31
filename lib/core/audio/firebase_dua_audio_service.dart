import 'package:firebase_storage/firebase_storage.dart';
import '../../features/duas/domain/entities/dua_model.dart';

class DuaReciterItem {
  final String id;
  final String name;
  final String audioUrl;
  final String? assetPath;

  const DuaReciterItem({
    required this.id,
    required this.name,
    required this.audioUrl,
    this.assetPath,
  });

  DuaReciter toDuaReciter() => DuaReciter(
        id: id,
        name: name,
        audioUrl: audioUrl,
        assetPath: assetPath,
        isAvailable: true,
      );
}

class FirebaseDuaAudioService {
  final FirebaseStorage _storage;

  FirebaseDuaAudioService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  // Mapping dictionary for common reciter filenames to Arabic names (backward compatibility)
  static const Map<String, String> reciterNames = {
    'shahrudi': 'الشيخ مرتضى الشاهرودي',
    'shahroudi': 'الشيخ مرتضى الشاهرودي',
    'halwachi': 'أباذر الحلواجي',
    'halawaji': 'أباذر الحلواجي',
    'karbalai': 'باسم الكربلائي',
    'karbalaei': 'باسم الكربلائي',
    'maytham': 'الشيخ ميثم التمار',
    'tammar': 'الشيخ ميثم التمار',
    'alhammadi': 'علي حمادي',
    'hammadi': 'علي حمادي',
    'almuatamad': 'حسين المعتمد',
  };

  /// Exact Firebase Storage folder mappings matching uploaded folder names:
  static const Map<String, List<String>> exactFolderMappings = {
    // دعاء العهد
    'ahd': ['Duas/ahd', 'Duas/دعاء العهد'],
    'دعاء العهد': ['Duas/ahd', 'Duas/دعاء العهد'],

    // دعاء الفرج
    'alfaraj': ['Duas/alfaraj', 'Duas/دعاء الفرج'],
    'faraj': ['Duas/alfaraj', 'Duas/دعاء الفرج'],
    'دعاء الفرج': ['Duas/alfaraj', 'Duas/دعاء الفرج'],

    // دعاء كميل
    'kumayl': ['Duas/kumayl', 'Duas/دعاء كميل'],
    'دعاء كميل': ['Duas/kumayl', 'Duas/دعاء كميل'],

    // دعاء الندبة
    'nudbah': ['Duas/nudbah', 'Duas/دعاء الندبة'],
    'nudba': ['Duas/nudbah', 'Duas/دعاء الندبة'],
    'دعاء الندبة': ['Duas/nudbah', 'Duas/دعاء الندبة'],

    // دعاء الصباح
    'sabah': ['Duas/sabah', 'Duas/دعاء الصباح'],
    'دعاء الصباح': ['Duas/sabah', 'Duas/دعاء الصباح'],

    // دعاء التوسل
    'tawassul': ['Duas/tawassul', 'Duas/دعاء التوسل'],
    'دعاء التوسل': ['Duas/tawassul', 'Duas/دعاء التوسل'],

    // دعاء أبي حمزة الثمالي
    'abu_hamza': ['Duas/دعاء أبي حمزة الثمالي', 'Duas/دعاء ابي حمزة الثمالي'],
    'دعاء أبي حمزة الثمالي': ['Duas/دعاء أبي حمزة الثمالي', 'Duas/دعاء ابي حمزة الثمالي'],
    'دعاء ابي حمزة الثمالي': ['Duas/دعاء أبي حمزة الثمالي', 'Duas/دعاء ابي حمزة الثمالي'],

    // دعاء أهل الثغور
    'thughoor': ['Duas/دعاء أهل الثغور', 'Duas/دعاء اهل الثغور'],
    'دعاء أهل الثغور': ['Duas/دعاء أهل الثغور', 'Duas/دعاء اهل الثغور'],
    'دعاء اهل الثغور': ['Duas/دعاء أهل الثغور', 'Duas/دعاء اهل الثغور'],

    // دعاء الافتتاح
    'iftitah': ['Duas/دعاء الافتتاح'],
    'دعاء الافتتاح': ['Duas/دعاء الافتتاح'],

    // دعاء البهاء
    'bahaa': ['Duas/دعاء البهاء'],
    'دعاء البهاء': ['Duas/دعاء البهاء'],

    // دعاء التوبة
    'tawbah': ['Duas/دعاء التوبة'],
    'دعاء التوبة': ['Duas/دعاء التوبة'],

    // دعاء الجوشن الصغير
    'jawshan_saghir': ['Duas/دعاء الجوشن الصغير'],
    'دعاء الجوشن الصغير': ['Duas/دعاء الجوشن الصغير'],

    // دعاء الجوشن الكبير
    'jawshan_kabir': ['Duas/دعاء الجوشن الكبير'],
    'دعاء الجوشن الكبير': ['Duas/دعاء الجوشن الكبير'],

    // دعاء السمات
    'simat': ['Duas/دعاء السمات'],
    'دعاء السمات': ['Duas/دعاء السمات'],

    // دعاء العديلة
    'adeela': ['Duas/دعاء العديلة'],
    'دعاء العديلة': ['Duas/دعاء العديلة'],

    // دعاء العشرات
    'asharat': ['Duas/دعاء العشرات'],
    'دعاء العشرات': ['Duas/دعاء العشرات'],

    // دعاء العلوي
    'alawi': ['Duas/دعاء العلوي'],
    'دعاء العلوي': ['Duas/دعاء العلوي'],

    // دعاء المجير
    'mujeer': ['Duas/دعاء المجير'],
    'دعاء المجير': ['Duas/دعاء المجير'],

    // دعاء المشلول
    'mashlool': ['Duas/دعاء المشلول'],
    'دعاء المشلول': ['Duas/دعاء المشلول'],

    // دعاء علقمة
    'alqama': ['Duas/دعاء علقمة'],
    'دعاء علقمة': ['Duas/دعاء علقمة'],

    // دعاء مكارم الأخلاق
    'makarem': ['Duas/دعاء مكارم الأخلاق', 'Duas/دعاء مكارم الاخلاق'],
    'دعاء مكارم الأخلاق': ['Duas/دعاء مكارم الأخلاق', 'Duas/دعاء مكارم الاخلاق'],
    'دعاء مكارم الاخلاق': ['Duas/دعاء مكارم الأخلاق', 'Duas/دعاء مكارم الاخلاق'],

    // زيارة عاشوراء
    'ashura': ['Zyarat/ashura', 'Zyarat/زيارة عاشوراء', 'Duas/زيارة عاشوراء'],
    'زيارة عاشوراء': ['Zyarat/ashura', 'Zyarat/زيارة عاشوراء', 'Duas/زيارة عاشوراء'],

    // الزيارة الجامعة الكبيرة
    'jamiah_kabirah': ['Zyarat/الزيارة الجامعة الكبيرة', 'Zyarat/jamiah_kabirah', 'Duas/الزيارة الجامعة الكبيرة'],
    'الزيارة الجامعة الكبيرة': ['Zyarat/الزيارة الجامعة الكبيرة', 'Zyarat/jamiah_kabirah', 'Duas/الزيارة الجامعة الكبيرة'],

    // زيارة آل ياسين
    'alyasin': ['Zyarat/زيارة آل ياسين', 'Zyarat/alyasin', 'Duas/زيارة آل ياسين'],
    'زيارة آل ياسين': ['Zyarat/زيارة آل ياسين', 'Zyarat/alyasin', 'Duas/زيارة آل ياسين'],

    // زيارة الناحية المقدسة
    'nahiyah': ['Zyarat/زيارة الناحية المقدسة', 'Zyarat/nahiyah', 'Duas/زيارة الناحية المقدسة'],
    'زيارة الناحية المقدسة': ['Zyarat/زيارة الناحية المقدسة', 'Zyarat/nahiyah', 'Duas/زيارة الناحية المقدسة'],

    // زيارة وارث
    'warith': ['Zyarat/warith', 'Zyarat/زيارة وارث', 'Duas/زيارة وارث'],
    'زيارة وارث': ['Zyarat/warith', 'Zyarat/زيارة وارث', 'Duas/زيارة وارث'],

    // حديث الكساء
    'kisa': ['Duas/kisa', 'Duas/حديث الكساء'],
    'حديث الكساء': ['Duas/kisa', 'Duas/حديث الكساء'],
  };

  /// Normalizes any input itemKey / duaId into a canonical identifier
  static String normalizeItemKey(String itemKey) {
    String k = itemKey.trim().toLowerCase();
    if (k.contains('/')) {
      k = k.split('/').last.trim();
    }
    if (k.startsWith('دعاء ')) k = k.substring(5).trim();
    if (k.startsWith('دعاء_')) k = k.substring(5).trim();
    if (k.startsWith('زيارة ')) k = k.substring(6).trim();
    if (k.startsWith('زيارة_')) k = k.substring(6).trim();
    if (k.startsWith('dua_')) k = k.substring(4).trim();
    if (k.startsWith('ziyarat_')) k = k.substring(8).trim();

    switch (k) {
      case 'ahd':
      case 'العهد':
        return 'ahd';
      case 'alfaraj':
      case 'faraj':
      case 'الفرج':
        return 'alfaraj';
      case 'kumayl':
      case 'كميل':
        return 'kumayl';
      case 'nudbah':
      case 'nudba':
      case 'الندبة':
        return 'nudbah';
      case 'sabah':
      case 'الصباح':
        return 'sabah';
      case 'tawassul':
      case 'التوسل':
        return 'tawassul';
      case 'abihamza':
      case 'abu_hamza':
      case 'abuhamza':
      case 'أبي حمزة الثمالي':
      case 'ابي حمزة الثمالي':
      case 'أبي حمزة':
      case 'ابي حمزة':
        return 'abihamza';
      case 'thughoor':
      case 'thughur':
      case 'أهل الثغور':
      case 'اهل الثغور':
        return 'thughoor';
      case 'iftitah':
      case 'الافتتاح':
        return 'iftitah';
      case 'baha':
      case 'bahaa':
      case 'البهاء':
        return 'baha';
      case 'tawbah':
      case 'التوبة':
        return 'tawbah';
      case 'jawshan_saghir':
      case 'الجوشن الصغير':
        return 'jawshan_saghir';
      case 'jawshan_kabir':
      case 'الجوشن الكبير':
        return 'jawshan_kabir';
      case 'simat':
      case 'السمات':
        return 'simat';
      case 'adeelah':
      case 'adeela':
      case 'العديلة':
        return 'adeelah';
      case 'asharat':
      case 'العشرات':
        return 'asharat';
      case 'alawi':
      case 'العلوي':
        return 'alawi';
      case 'mujeer':
      case 'المجير':
        return 'mujeer';
      case 'mashlool':
      case 'المشلول':
        return 'mashlool';
      case 'alqamah':
      case 'alqama':
      case 'علقمة':
        return 'alqamah';
      case 'makarim':
      case 'makarem':
      case 'مكارم الأخلاق':
      case 'مكارم الاخلاق':
        return 'makarim';
      case 'ashura':
      case 'عاشوراء':
        return 'ashura';
      case 'warith':
      case 'وارث':
        return 'warith';
      case 'jamiah_kabirah':
      case 'jamiah':
      case 'الجامعة الكبيرة':
      case 'الزيارة الجامعة الكبيرة':
        return 'jamiah_kabirah';
      case 'alyasin':
      case 'yasin':
      case 'al_yasin':
      case 'آل ياسين':
      case 'ال ياسين':
        return 'alyasin';
      case 'nahiyah':
      case 'nahia':
      case 'الناحية المقدسة':
      case 'الناحية':
        return 'nahiyah';
      default:
        return k;
    }
  }

  static bool _hasMatch(String text, List<String> patterns) {
    for (final p in patterns) {
      if (text.contains(p.toLowerCase())) return true;
    }
    return false;
  }

  static bool _isNoiseDuaTitle(String text) {
    final lower = text.toLowerCase();
    return lower.contains('دعاء') ||
        lower.contains('زيارة') ||
        lower.contains('dua') ||
        lower.contains('ziyarat') ||
        lower.contains('zyarat') ||
        lower.contains('حديث');
  }

  static String _sanitizeFallback(String filename) {
    String clean = filename.trim();
    clean = clean.replaceAll(RegExp(r'\.(mp3|m4a|wav|ogg|flac|aac)$', caseSensitive: false), '').trim();

    if (clean.contains(' - ') || clean.contains(' – ') || clean.contains(' — ') || clean.contains('-')) {
      final parts = clean.split(RegExp(r'\s*[-–—]\s*'));
      if (parts.length >= 2) {
        final part0 = parts[0].trim();
        final part1 = parts[1].trim();

        final p0Noise = _isNoiseDuaTitle(part0);
        final p1Noise = _isNoiseDuaTitle(part1);

        if (p0Noise && !p1Noise) {
          clean = part1;
        } else if (p1Noise && !p0Noise) {
          clean = part0;
        } else {
          clean = parts.last.trim();
        }
      }
    }

    clean = clean.replaceAll(
      RegExp(r'^(دعاء|دعاء\s+|دعاء_|زيارة|زيارة\s+|زيارة_|تسجيل|تسجيل\s+|تسجيل_|Duaa?_?|Dua_?|Ziyarat_?|Zyarat_?)', caseSensitive: false),
      '',
    );
    clean = clean.replaceAll(
      RegExp(r'^(السمات|العديلة|عاشوراء|كميل|العهد|الفرج|الندبة|الصباح|التوسل|الافتتاح|البهاء|التوبة|الجوشن|المجير|المشلول|علقمة|مكارم الأخلاق|وارث|الناحية)\s*[-_]?\s*', caseSensitive: false),
      '',
    );
    clean = clean.replaceAll(RegExp(r'^\d+[\s\.\-_]*'), '');
    clean = clean.replaceAll(RegExp(r'[\s\-_]*\d+$'), '');
    clean = clean.replaceAll(RegExp(r'[_\-]+'), ' ').trim();

    return clean.isNotEmpty ? clean : filename;
  }

  /// Exact contextual resolver for Duas & Ziyarat official reciter names with full honorifics
  static String resolveOfficialReciterName({
    required String itemKey,
    required String fileName,
  }) {
    final normKey = normalizeItemKey(itemKey);
    final lower = fileName.toLowerCase();

    // 1. Contextual Rules for specific Duas & Ziyarat
    switch (normKey) {
      case 'ahd':
        if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
          return 'الشيخ ميثم التمار';
        }
        if (_hasMatch(lower, const ['هاشمي', 'alhashimi', 'hashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        break;

      case 'alfaraj':
        if (_hasMatch(lower, const ['حلواجي', 'halwachi', 'halawaji'])) {
          return 'أباذر الحلواجي';
        }
        break;

      case 'kumayl':
        if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
          return 'الشيخ ميثم التمار';
        }
        if (_hasMatch(lower, const ['هاشمي', 'hashimi', 'alhashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        if (_hasMatch(lower, const ['شاهرودي', 'shahroudi', 'shahrudi'])) {
          return 'الشيخ مرتضى الشاهرودي';
        }
        if (_hasMatch(lower, const ['كربلائي', 'karbalai', 'karbalaei'])) {
          return 'باسم الكربلائي';
        }
        if (_hasMatch(lower, const ['حلواجي', 'halwachi', 'halawaji'])) {
          return 'أباذر الحلواجي';
        }
        break;

      case 'nudbah':
        if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
          return 'مهدي سماواتي';
        }
        if (_hasMatch(lower, const ['هاشمي', 'hashimi', 'alhashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        if (_hasMatch(lower, const ['شبر', 'shubbar', 'shobbar'])) {
          return 'الشيخ شبر معله';
        }
        break;

      case 'sabah':
        if (_hasMatch(lower, const ['كربلائي', 'karbalai', 'karbalaei'])) {
          return 'باسم الكربلائي';
        }
        if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
          return 'الشيخ ميثم التمار';
        }
        if (_hasMatch(lower, const ['حلواجي', 'halwachi', 'halawaji'])) {
          return 'أباذر الحلواجي';
        }
        break;

      case 'tawassul':
        if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
          return 'مهدي سماواتي';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        break;

      case 'abihamza':
        if (_hasMatch(lower, const ['هاشمي', 'hashimi', 'alhashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
          return 'الشيخ ميثم التمار';
        }
        break;

      case 'thughoor':
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['هاشمي', 'hashimi', 'alhashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        break;

      case 'iftitah':
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh'])) {
          return 'مرتضى قريش';
        }
        break;

      case 'baha':
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        if (_hasMatch(lower, const ['هاشمي', 'hashimi', 'alhashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh', 'murtada', 'مرتضى'])) {
          return 'مرتضى قريش';
        }
        break;

      case 'tawbah':
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        break;

      case 'jawshan_saghir':
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
          return 'الشيخ ميثم التمار';
        }
        if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
          return 'مهدي سماواتي';
        }
        break;

      case 'jawshan_kabir':
        if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
          return 'الشيخ ميثم التمار';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        break;

      case 'simat':
        if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh'])) {
          return 'مرتضى قريش';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        break;

      case 'adeelah':
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'sahar', 'سحر'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['غريب', 'gharib', 'قرمزي', 'qirmazi', 'qirmaz'])) {
          return 'الحاج حسين غريب';
        }
        break;

      case 'asharat':
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        break;

      case 'alawi':
        if (_hasMatch(lower, const ['فرهمند', 'farehmand', 'farahmand'])) {
          return 'محسن فرهمند';
        }
        break;

      case 'mujeer':
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh'])) {
          return 'مرتضى قريش';
        }
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        break;

      case 'mashlool':
        if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
          return 'مهدي سماواتي';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        break;

      case 'alqamah':
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
          return 'مهدي سماواتي';
        }
        break;

      case 'makarim':
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh'])) {
          return 'مرتضى قريش';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        break;

      case 'ashura':
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        break;

      case 'warith':
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        if (_hasMatch(lower, const ['هاشمي', 'hashimi', 'alhashimi'])) {
          return 'السيد محمد الهاشمي';
        }
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
          return 'مهدي سماواتي';
        }
        break;

      case 'jamiah_kabirah':
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        break;

      case 'alyasin':
        if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
          return 'الملا عبدالحي آل قمبر';
        }
        if (_hasMatch(lower, const ['فرهمند', 'farehmand', 'farahmand'])) {
          return 'محسن فرهمند';
        }
        if (_hasMatch(lower, const ['فاني', 'fani'])) {
          return 'علي فاني';
        }
        break;

      case 'nahiyah':
        if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
          return 'علي حمادي';
        }
        if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh'])) {
          return 'مرتضى قريش';
        }
        if (_hasMatch(lower, const ['غريب', 'gharib'])) {
          return 'الحاج حسين غريب';
        }
        break;
    }

    // 2. Generic Matching against the Official Reciters Catalogue
    if (_hasMatch(lower, const ['تمار', 'ميثم', 'tammar', 'maytham'])) {
      return 'الشيخ ميثم التمار';
    }
    if (_hasMatch(lower, const ['هاشمي', 'alhashimi', 'hashimi'])) {
      return 'السيد محمد الهاشمي';
    }
    if (_hasMatch(lower, const ['غريب', 'gharib', 'قرمزي', 'qirmazi'])) {
      return 'الحاج حسين غريب';
    }
    if (_hasMatch(lower, const ['حلواجي', 'halwachi', 'halawaji'])) {
      return 'أباذر الحلواجي';
    }
    if (_hasMatch(lower, const ['كربلائي', 'karbalai', 'karbalaei'])) {
      return 'باسم الكربلائي';
    }
    if (_hasMatch(lower, const ['شاهرودي', 'shahroudi', 'shahrudi'])) {
      return 'الشيخ مرتضى الشاهرودي';
    }
    if (_hasMatch(lower, const ['سماواتي', 'samawati'])) {
      return 'مهدي سماواتي';
    }
    if (_hasMatch(lower, const ['شبر', 'shubbar', 'shobbar'])) {
      return 'الشيخ شبر معله';
    }
    if (_hasMatch(lower, const ['حمادي', 'hammadi', 'alhammadi'])) {
      return 'علي حمادي';
    }
    if (_hasMatch(lower, const ['فاني', 'fani'])) {
      return 'علي فاني';
    }
    if (_hasMatch(lower, const ['عبدالحي', 'عبد الحي', 'قمبر', 'abdelhai', 'qambar', 'qamber'])) {
      return 'الملا عبدالحي آل قمبر';
    }
    if (_hasMatch(lower, const ['قريش', 'qurish', 'quresh'])) {
      return 'مرتضى قريش';
    }
    if (_hasMatch(lower, const ['فرهمند', 'farehmand', 'farahmand'])) {
      return 'محسن فرهمند';
    }

    // Additional generic reciters
    if (_hasMatch(lower, const ['بديري', 'قحطان', 'budeiri', 'budairi'])) {
      return 'قحطان البديري';
    }
    if (_hasMatch(lower, const ['دشتي', 'dashti'])) {
      return 'حسين دشتي';
    }
    if (_hasMatch(lower, const ['معتمد', 'muatamad', 'motamad'])) {
      return 'حسين المعتمد';
    }
    if (_hasMatch(lower, const ['صدقي', 'sedghi'])) {
      return 'مهدي صدقي';
    }
    if (_hasMatch(lower, const ['حيدري', 'haidari'])) {
      return 'حيدر المولى';
    }
    if (_hasMatch(lower, const ['وليد', 'walid'])) {
      return 'وليد المزيدي';
    }
    if (_hasMatch(lower, const ['حجيرات', 'hojayrat', 'hujairat'])) {
      return 'أحمد الحجيرات';
    }
    if (_hasMatch(lower, const ['نعمان', 'noman'])) {
      return 'ميرزا محمد النعمان';
    }
    if (_hasMatch(lower, const ['أكرف', 'akraf'])) {
      return 'الشيخ حسين الأكرف';
    }
    if (_hasMatch(lower, const ['كناني', 'kinani', 'kanani'])) {
      return 'عمار الكناني';
    }
    if (_hasMatch(lower, const ['قشعمي', 'qashami'])) {
      return 'الشيخ جعفر القشعمي';
    }

    // 3. Automatic Text Sanitization Fallback
    return _sanitizeFallback(fileName);
  }

  /// Backward-compatible helper method that delegates to [resolveOfficialReciterName]
  static String parseReciterNameFromFilename(String filename, {String? itemKey}) {
    return resolveOfficialReciterName(
      itemKey: itemKey ?? '',
      fileName: filename,
    );
  }

  /// Resolve Firebase Storage path category ('Duas' or 'Zyarat') and itemKey
  static (String category, String key) resolveCategoryAndKey(String duaId, {String? category}) {
    final lowerId = duaId.toLowerCase().trim();
    final isZiyarat = (category != null && category.contains('زيار')) ||
        lowerId == 'ashura' ||
        lowerId == 'warith' ||
        lowerId == 'alyasin' ||
        lowerId == 'jamiah_kabirah' ||
        lowerId == 'nahiyah' ||
        lowerId.contains('ziyarat') ||
        lowerId.contains('zyarat');

    final String folderCategory = isZiyarat ? 'Zyarat' : 'Duas';

    // Normalize specific subfolder names:
    String key = lowerId;
    if (key == 'faraj' || key == 'alfaraj') {
      key = 'alfaraj';
    }

    return (folderCategory, key);
  }

  /// Generates all potential candidate paths for an item matching exact Firebase folder names,
  /// Arabic title folders, and English folder conventions.
  static List<String> buildCandidateFolderPaths({
    required String category,
    required String itemKey,
  }) {
    final cleanKey = itemKey.trim();
    final lowerKey = cleanKey.toLowerCase();
    final result = <String>[];

    // 1. Check exact mapping dictionary first (priority)
    if (exactFolderMappings.containsKey(cleanKey)) {
      result.addAll(exactFolderMappings[cleanKey]!);
    } else if (exactFolderMappings.containsKey(lowerKey)) {
      result.addAll(exactFolderMappings[lowerKey]!);
    }

    // 2. Add fallback convention paths
    final fallbackPaths = [
      '$category/$cleanKey',
      '$category/$lowerKey',
      '${category == 'Zyarat' ? 'Duas' : 'Zyarat'}/$cleanKey',
      'Zyarat/$cleanKey',
      'Duas/$cleanKey',
      'Zyarat/$lowerKey',
      'Duas/$lowerKey',
    ];

    for (final p in fallbackPaths) {
      if (!result.contains(p)) {
        result.add(p);
      }
    }

    return result;
  }

  /// Fully dynamic listing from Firebase Storage checking mapped candidate paths sequentially.
  /// As soon as a folder with items is found, extracts all audio files cleanly.
  Future<List<DuaReciterItem>> fetchDynamicReciters({
    required String category, // 'Duas' or 'Zyarat'
    required String itemKey,  // e.g. 'kumayl', 'ahd', 'دعاء العهد'
  }) async {
    final candidatePaths = buildCandidateFolderPaths(
      category: category,
      itemKey: itemKey,
    );

    for (final path in candidatePaths) {
      try {
        final ref = _storage.ref(path);
        final result = await ref.listAll();

        if (result.items.isNotEmpty) {
          final List<DuaReciterItem> reciters = [];
          for (final item in result.items) {
            final nameLower = item.name.toLowerCase();
            // Filter audio files
            if (nameLower.endsWith('.mp3') ||
                nameLower.endsWith('.m4a') ||
                nameLower.endsWith('.wav') ||
                nameLower.endsWith('.ogg') ||
                !nameLower.contains('.')) {
              final url = await item.getDownloadURL();
              final displayName = resolveOfficialReciterName(
                itemKey: itemKey,
                fileName: item.name,
              );
              reciters.add(DuaReciterItem(
                id: item.name,
                name: displayName,
                audioUrl: url,
              ));
            }
          }

          if (reciters.isNotEmpty) {
            return reciters;
          }
        }
      } catch (e) {
        // Try next candidate path smoothly
        continue;
      }
    }

    return [];
  }

  /// Backward-compatible helper method
  Future<List<DuaReciterItem>> getRecitersForDua(String duaKey, {String? category}) {
    final (resolvedCat, resolvedKey) = resolveCategoryAndKey(duaKey, category: category);
    return fetchDynamicReciters(category: resolvedCat, itemKey: resolvedKey);
  }
}
