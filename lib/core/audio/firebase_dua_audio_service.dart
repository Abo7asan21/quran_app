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
    'maytham': 'ميثم التمار',
    'tammar': 'ميثم التمار',
    'alhammadi': 'علي الحمادي',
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

  /// Smart Reciter Name Parser:
  /// Analyzes the filename and extracts clean Arabic names.
  static String parseReciterNameFromFilename(String filename) {
    // 1. Strip file extension
    String clean = filename.trim();
    if (clean.toLowerCase().endsWith('.mp3') ||
        clean.toLowerCase().endsWith('.m4a') ||
        clean.toLowerCase().endsWith('.wav')) {
      clean = clean.substring(0, clean.lastIndexOf('.')).trim();
    }

    // 2. If filename contains separator like ' - ', '–', '—', or '-'
    // Example: "دعاء العهد - الحاج حسين غريب"
    if (clean.contains(' - ') || clean.contains(' – ') || clean.contains(' — ') || clean.contains('-')) {
      final parts = clean.split(RegExp(r'\s*[-–—]\s*'));
      if (parts.length >= 2) {
        final part0 = parts[0].trim();
        final part1 = parts[1].trim();

        final part0IsDua = part0.contains('دعاء') ||
            part0.contains('زيارة') ||
            part0.contains('Dua') ||
            part0.contains('Ziyarat') ||
            part0.contains('حديث');
        final part1IsDua = part1.contains('دعاء') ||
            part1.contains('زيارة') ||
            part1.contains('Dua') ||
            part1.contains('Ziyarat') ||
            part1.contains('حديث');

        if (part0IsDua && !part1IsDua) {
          clean = part1;
        } else if (part1IsDua && !part0IsDua) {
          clean = part0;
        } else if (parts.length > 1) {
          clean = parts.last.trim();
        }
      }
    }

    // 3. Smart check for known reciter names
    final lower = clean.toLowerCase();

    if (lower.contains('حلواجي') || lower.contains('halwachi') || lower.contains('halawaji')) {
      return clean.contains('الحاج') ? 'الحاج أباذر الحلواجي' : 'أباذر الحلواجي';
    }
    if (lower.contains('كربلائي') || lower.contains('karbalai') || lower.contains('karbalaei')) {
      return clean.contains('الحاج') ? 'الحاج باسم الكربلائي' : 'باسم الكربلائي';
    }
    if (lower.contains('تمار') || lower.contains('tammar') || lower.contains('maytham')) {
      return clean.contains('الحاج') ? 'الحاج ميثم التمار' : 'ميثم التمار';
    }
    if (lower.contains('شاهرودي') || lower.contains('shahroudi') || lower.contains('shahrudi')) {
      return 'الشيخ مرتضى الشاهرودي';
    }
    if (lower.contains('هاشمي') || lower.contains('hashimi')) {
      return 'السيد محمد الهاشمي';
    }
    if (lower.contains('حمادي') || lower.contains('hammadi') || lower.contains('alhammadi')) {
      return 'علي الحمادي';
    }
    if (lower.contains('سماواتي') || lower.contains('samawati')) {
      return 'مهدي سماواتي';
    }
    if (lower.contains('غريب') || lower.contains('gharib')) {
      return clean.contains('الحاج') ? 'الحاج حسين غريب' : 'حسين غريب';
    }
    if (lower.contains('فاني') || lower.contains('fani')) {
      return 'علي فاني';
    }
    if (lower.contains('شبر') || lower.contains('shobbar') || lower.contains('shubbar')) {
      return 'الشيخ شبر معله';
    }
    if (lower.contains('بديري') || lower.contains('قحطان') || lower.contains('budeiri') || lower.contains('budairi')) {
      return 'قحطان البديري';
    }
    if (lower.contains('دشتي') || lower.contains('dashti')) {
      return 'حسين دشتي';
    }
    if (lower.contains('معتمد') || lower.contains('muatamad') || lower.contains('motamad')) {
      return 'حسين المعتمد';
    }
    if (lower.contains('صدقي') || lower.contains('sedghi')) {
      return 'مهدي صدقي';
    }
    if (lower.contains('حيدري') || lower.contains('haidari')) {
      return 'حيدر المولى';
    }
    if (lower.contains('وليد') || lower.contains('walid')) {
      return 'وليد المزيدي';
    }
    if (lower.contains('حجيرات') || lower.contains('hojayrat') || lower.contains('hujairat')) {
      return 'أحمد الحجيرات';
    }
    if (lower.contains('نعمان') || lower.contains('noman')) {
      return 'ميرزا محمد النعمان';
    }
    if (lower.contains('أكرف') || lower.contains('akraf')) {
      return 'الشيخ حسين الأكرف';
    }
    if (lower.contains('كناني') || lower.contains('kinani') || lower.contains('kanani')) {
      return 'عمار الكناني';
    }
    if (lower.contains('قشعمي') || lower.contains('qashami')) {
      return 'الشيخ جعفر القشعمي';
    }

    // 4. Strip leftover prefixes like 'دعاء...', 'زيارة...', 'Dua_...', etc.
    clean = clean.replaceAll(RegExp(r'^(دعاء|دعاء_|دعاء\s+|زيارة|زيارة_|Duaa?_?|Dua_?|Ziyarat_?|Zyarat_?)', caseSensitive: false), '');
    clean = clean.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    return clean.isNotEmpty ? clean : filename;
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
              final displayName = parseReciterNameFromFilename(item.name);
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
