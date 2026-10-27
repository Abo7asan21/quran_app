import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

class TafseerDatabaseHelper {
  static final TafseerDatabaseHelper _instance = TafseerDatabaseHelper._internal();
  factory TafseerDatabaseHelper({Database? db}) {
    if (db != null) {
      return TafseerDatabaseHelper._withDb(db);
    }
    return _instance;
  }
  TafseerDatabaseHelper._internal();
  TafseerDatabaseHelper._withDb(Database db) : _db = db;

  Database? _db;
  bool _isInitializing = false;

  /// Ensures tafseer.db is extracted to documents directory and opened
  Future<Database> get database async {
    if (_db != null) return _db!;
    while (_isInitializing) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (_db != null) return _db!;
    }
    _isInitializing = true;
    try {
      _db = await _initDatabase();
      return _db!;
    } finally {
      _isInitializing = false;
    }
  }

  Future<Database> _initDatabase() async {
    final Directory docDir = await getApplicationDocumentsDirectory();
    final String dbPath = p.join(docDir.path, 'tafseer.db');
    final File dbFile = File(dbPath);

    // If database does not exist in documents directory or size changed, copy from bundled assets
    try {
      ByteData byteData;
      try {
        byteData = await rootBundle.load('assets/database/muyassar.db');
      } catch (_) {
        byteData = await rootBundle.load('assets/database/tafseer.db');
      }
      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      if (!dbFile.existsSync() || dbFile.lengthSync() != bytes.length) {
        await dbFile.writeAsBytes(bytes, flush: true);
        debugPrint('[TafseerDatabaseHelper] Successfully synced bundled database from assets (${bytes.length} bytes)');
      }
    } catch (e) {
      debugPrint('[TafseerDatabaseHelper] Warning: Could not copy from assets: $e');
    }

    final db = sqlite3.open(dbPath);

    // Ensure schema and index exist
    db.execute('''
      CREATE TABLE IF NOT EXISTS tafseer_content (
          book_id TEXT NOT NULL,
          surah INTEGER NOT NULL,
          ayah INTEGER NOT NULL,
          text TEXT NOT NULL,
          PRIMARY KEY (book_id, surah, ayah)
      );
    ''');
    db.execute('''
      CREATE INDEX IF NOT EXISTS idx_tafseer_lookup ON tafseer_content (book_id, surah, ayah);
    ''');

    try {
      db.execute('PRAGMA synchronous = NORMAL;');
    } catch (_) {}

    return db;
  }

  /// Queries the local tafseer database
  Future<String?> queryTafseer({
    required String bookId,
    required int surah,
    required int ayah,
  }) async {
    try {
      final db = await database;
      try {
        final resultSet = db.select(
          'SELECT text FROM tafseer_content WHERE book_id = ? AND surah = ? AND ayah = ? LIMIT 1;',
          [bookId, surah, ayah],
        );

        if (resultSet.isNotEmpty) {
          final text = resultSet.first['text'] as String?;
          if (text != null && text.trim().isNotEmpty) {
            return text.trim();
          }
        }
      } catch (_) {}

      // Fallback for standard pack table `tafseer`
      final packSet = db.select(
        'SELECT text FROM tafseer WHERE surah = ? AND ayah = ? LIMIT 1;',
        [surah, ayah],
      );
      if (packSet.isNotEmpty) {
        final text = packSet.first['text'] as String?;
        if (text != null && text.trim().isNotEmpty) {
          return text.trim();
        }
      }
    } catch (e) {
      debugPrint('[TafseerDatabaseHelper] Query error: $e');
    }
    return null;
  }

  void close() {
    _db?.dispose();
    _db = null;
  }
}
