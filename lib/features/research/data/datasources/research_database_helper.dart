import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

class ResearchDatabaseHelper {
  static final ResearchDatabaseHelper _instance = ResearchDatabaseHelper._internal();
  factory ResearchDatabaseHelper({Database? db}) {
    if (db != null) {
      return ResearchDatabaseHelper._withDb(db);
    }
    return _instance;
  }
  ResearchDatabaseHelper._internal();
  ResearchDatabaseHelper._withDb(Database db) : _db = db;

  Database? _db;
  bool _isInitializing = false;

  /// Ensures research.db is extracted to documents directory and opened
  Future<Database> get database async {
    if (_db != null) return _db!;
    while (_isInitializing) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (_db != null) return _db!;
    }
    _isInitializing = true;
    try {
      _db = await _initDatabase();
      _ensureSeeded(_db!);
      return _db!;
    } finally {
      _isInitializing = false;
    }
  }

  Future<Database> _initDatabase() async {
    String dbPath = '';
    try {
      final Directory docDir = await getApplicationDocumentsDirectory();
      dbPath = p.join(docDir.path, 'research.db');
      final File dbFile = File(dbPath);

      // Copy from bundled assets
      try {
        final byteData = await rootBundle.load('assets/database/research.db');
        final bytes = byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        );
        if (!dbFile.existsSync() || dbFile.lengthSync() != bytes.length) {
          await dbFile.writeAsBytes(bytes, flush: true);
          debugPrint('[ResearchDatabaseHelper] Synced research.db from assets (${bytes.length} bytes)');
        }
      } catch (e) {
        debugPrint('[ResearchDatabaseHelper] Notice: Asset copy skipped or failed: $e');
      }

      if (dbFile.existsSync()) {
        final db = sqlite3.open(dbPath);
        _createTables(db);
        return db;
      }
    } catch (_) {
      // In test/headless mode
    }

    // Fallback: check local relative path for tests/CLI
    final fallbackPaths = [
      p.join('assets', 'database', 'research.db'),
      p.join(Directory.current.path, 'assets', 'database', 'research.db'),
      p.join(Directory.current.path, '..', 'assets', 'database', 'research.db'),
    ];

    for (final path in fallbackPaths) {
      if (File(path).existsSync()) {
        final db = sqlite3.open(path);
        _createTables(db);
        return db;
      }
    }

    // In-memory fallback if file not found
    final memoryDb = sqlite3.openInMemory();
    _createTables(memoryDb);
    return memoryDb;
  }

  void _createTables(Database db) {
    db.execute('''
      CREATE TABLE IF NOT EXISTS articles (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          category TEXT NOT NULL,
          author TEXT NOT NULL,
          date TEXT,
          source TEXT,
          content TEXT NOT NULL,
          image_url TEXT,
          linked_verses TEXT
      );
    ''');
    db.execute('''
      CREATE VIRTUAL TABLE IF NOT EXISTS articles_fts USING fts5(
          title,
          content,
          author,
          content='articles',
          content_rowid='rowid'
      );
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS articles_ai AFTER INSERT ON articles BEGIN
        INSERT INTO articles_fts(rowid, title, content, author) 
        VALUES (new.rowid, new.title, new.content, new.author);
      END;
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS articles_ad AFTER DELETE ON articles BEGIN
        INSERT INTO articles_fts(articles_fts, rowid, title, content, author) 
        VALUES('delete', old.rowid, old.title, old.content, old.author);
      END;
    ''');
    db.execute('''
      CREATE TRIGGER IF NOT EXISTS articles_au AFTER UPDATE ON articles BEGIN
        INSERT INTO articles_fts(articles_fts, rowid, title, content, author) 
        VALUES('delete', old.rowid, old.title, old.content, old.author);
        INSERT INTO articles_fts(rowid, title, content, author) 
        VALUES (new.rowid, new.title, new.content, new.author);
      END;
    ''');
  }

  void _ensureSeeded(Database db) {
    try {
      final res = db.select('SELECT count(*) as count FROM articles;');
      final count = res.isNotEmpty ? (res.first['count'] as int? ?? 0) : 0;
      if (count == 0) {
        _seedDefaultArticles(db);
      }
    } catch (_) {
      _createTables(db);
      _seedDefaultArticles(db);
    }
  }

  void _seedDefaultArticles(Database db) {
    db.execute('''
      INSERT OR REPLACE INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
      VALUES (
        'earth_seven',
        'الأرضون سبعٌ كما هي السماوات',
        'علوم القرآن',
        'سماحة الشيخ محمد صنقور',
        'نوفمبر 2009',
        'حوزة الهدى للدراسات الإسلامية - كتاب: شؤون قرآنية',
        'المسألة:\nتتكلم آيات القرآن عن خلق سبع سماوات، ولا نجد آية عبرت عن سبع أرضين، ولكننا نقرأ في الدعاء سبحان الله رب السماوات السبع ورب الأرضين السبع، فهل هناك أرضون سبع، والقرآن لم يُصرح بذلك؟ أم أنه تعبير مجازي؟\n\nالجواب:\nالدليل على أنَّ الأرضين سبع:\nإنَّ مما لا ريب فيه أنَّ الأرضين سبع كما هي السماوات، فقد نصّت على ذلك الروايات الواردة عن الرسول (ص) وأهل بيته (ع)، نعم لم يرد في القرآن الكريم نص على أن الأرضين سبع إلا في آية واحدة وهي قوله تعالى: (اللَّهُ الَّذِي خَلَقَ سَبْعَ سَمَاوَاتٍ وَمِنَ الْأَرْضِ مِثْلَهُنَّ يَتَنَزَّلُ الْأَمْرُ بَيْنَهُنَّ)(1).\n\nالمراد من المِثلية في الآية:\nفالمراد من المثلية ظاهراً هو المثلية في العدد إذ أن الأرض ليست مثل السماوات في سائر الجهات كالسعة والإحاطة والأحوال، فالمتعين إرادة المثلية في العدد، وتأنيث الضمير (مثلهن) يشعر بأن المراد هو التشبيه بالسبع لا بالسماء وإلا لقال (مثلهن) أو لقال (مثلها) باعتبار السماء جنساً، فظاهر الآية أن الأرضين سبع.\n\nوهل الأرضون السبع طباقاً متطابقة كالسماوات أم هي أقاليم سبعة في كرة أرضية واحدة أم هي كرات أرضية متعددة في مجرات وأكوان أخرى؟\nوقد وردت روايات شريفة متعددة تفسر هذا المعنى، ففي بعضها أن لكل أرض سكاناً وخلقاً، وفي بعضها إشارة إلى الطبقات، وفي بعضها إشارة إلى كرات أخرى يتنزل فيها أمر الله تعالى وتكليفه.\n\nفالمقطوع به أن الله جل وعلا خلق سبع أرضين، وأما عدا ذلك من هذه الجهة فهو لا زال في حيّز الاحتمال الذي لو اتفق انكشاف الواقع لكان من المحتمل عدم مطابقته لتمام ما احتمله الإنسان.\nيقول تعالى: (وَيَخْلُقُ مَا لَا تَعْلَمُونَ)(3) ويقول عز وجل: (وَنُنشِئَكُمْ فِي مَا لَا تَعْلَمُونَ)(4).\nوما أوتيتم من العلم إلا قليلاً كما في قوله تعالى: (وَمَا أُوتِيتُم مِّنَ الْعِلْمِ إِلَّا قَلِيلًا)(2).\n\nوالحمد لله رب العالمين\nمن كتاب: شؤون قرآنية\nالشيخ محمد صنقور',
        'assets/images/research/sheikh_sanqoor.jpg',
        '65:12,17:85,16:8,56:61'
      );
    ''');
    db.execute('''
      INSERT OR REPLACE INTO articles (id, title, category, author, date, source, content, image_url, linked_verses)
      VALUES (
        'thaqalayn_hadith',
        'حديث الثقلين: سنده ودلالته على اقتران العترة بالكتاب',
        'القرآن وأهل البيت',
        'سماحة الشيخ محمد صنقور',
        'يناير 2011',
        'حوزة الهدى للدراسات الإسلامية - كتاب: شؤون قرآنية',
        'المسألة:\nما هي أبعاد دلالة حديث الثقلين المتواتر: «إني تارك فيكم الثقلين: كتاب الله وعترتي أهل بيتي»، وهل يدل على العصمة ووجوب التمسك بهما معاً إلى يوم القيامة؟\n\nالجواب:\nإنَّ حديث الثقلين من الأحاديث المتواترة قطعية الصدور، رواه المسلمون بمختلف مذاهبهم وطرقهم، ومفاده الصريح يؤكد حقيقة التلازم الأبدي بين الثقل الأكبر (القرآن الكريم) والثقل الأصغر (العترة الطاهرة).\n\nدلالات الحديث:\nأولاً: العصمة؛ فإن قوله (ص): «لن يفترقا حتى يردا عليَّ الحوض» ينفي وقوع أي خطأ أو انحراف من العترة عن جادة القرآن.\nثانياً: وجوب الاتباع؛ فالتمسك بهما معاً هو العاصم من الضلالة.\nثالثاً: استمرار وجود إمام من أهل البيت في كل عصر.\n\nوالحمد لله رب العالمين',
        'assets/images/research/sheikh_sanqoor.jpg',
        '33:33,42:23,4:59'
      );
    ''');
  }

  void close() {
    _db?.dispose();
    _db = null;
  }
}
