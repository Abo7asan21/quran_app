import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../domain/models/tafseer_book.dart';
import 'datasources/tafseer_database_helper.dart';

/// Service responsible for managing 100% offline bundled Tafseer databases.
/// All 7 core Tafseer databases ship inside `assets/database/{book_id}.db`
/// and are extracted on first access to `getApplicationDocumentsDirectory()/packs/{book_id}.db`.
class TafseerPackManager {
  static final TafseerPackManager _instance = TafseerPackManager._internal();
  factory TafseerPackManager({TafseerDatabaseHelper? bundledDbHelper, String? packsDirPath}) {
    if (bundledDbHelper != null) {
      _instance._bundledDbHelper = bundledDbHelper;
    }
    if (packsDirPath != null) {
      _instance._packsDirPath = packsDirPath;
    }
    return _instance;
  }

  TafseerPackManager._internal();

  TafseerDatabaseHelper _bundledDbHelper = TafseerDatabaseHelper();
  final Map<String, Database> _openedPacks = {};
  final Map<String, Future<File?>> _pendingExtracts = {};
  String? _packsDirPath;

  static const Set<String> bundledBookIds = {
    'amthal',
    'mizan',
    'majma',
    'ahl_albayt',
    'noor',
    'amthal_mukhtasar',
    'muyassar',
  };

  static String _normalizeBookId(String bookId) {
    return bookId == 'burhan' ? 'ahl_albayt' : bookId;
  }

  /// Sets or overrides the packs directory path (e.g. for testing)
  void setPacksDirPath(String? path) {
    _packsDirPath = path;
  }

  /// Resolves the absolute directory path where extracted databases are stored
  Future<String> getPacksDirPath() async {
    if (_packsDirPath != null) return _packsDirPath!;
    final Directory docDir = await getApplicationDocumentsDirectory();
    final String path = p.join(docDir.path, 'packs');
    final dir = Directory(path);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    _packsDirPath = path;
    return path;
  }

  /// Returns the local file path string for a given book's database
  Future<String> getPackFilePath(String bookId) async {
    final normalized = _normalizeBookId(bookId);
    final dir = await getPacksDirPath();
    return p.join(dir, '$normalized.db');
  }

  /// Returns the local file handle for a given book's database
  Future<File> getPackFile(String bookId) async {
    final savePath = await getPackFilePath(bookId);
    return File(savePath);
  }

  /// All core scholarly works are pre-installed and available offline
  bool isPackDownloadedSync(String bookId) {
    final normalized = _normalizeBookId(bookId);
    if (bundledBookIds.contains(normalized)) return true;
    if (_packsDirPath == null) return false;
    final file = File(p.join(_packsDirPath!, '$normalized.db'));
    return file.existsSync() && file.lengthSync() > 1024;
  }

  /// All core scholarly works are pre-installed and available offline
  Future<bool> isPackDownloaded(String bookId) async {
    final normalized = _normalizeBookId(bookId);
    if (bundledBookIds.contains(normalized)) return true;
    final file = await getPackFile(normalized);
    return file.existsSync() && file.lengthSync() > 1024;
  }

  /// Returns the file size in megabytes of a bundled pack
  Future<double?> getDownloadedPackSizeMb(String bookId) async {
    final normalized = _normalizeBookId(bookId);
    if (normalized == 'muyassar') return 5.8;
    final file = await getPackFile(normalized);
    if (file.existsSync()) {
      return file.lengthSync() / (1024 * 1024);
    }
    return TafseerBook.getById(normalized).approxSizeMb;
  }

  /// Calculates total megabytes of all bundled tafseer databases
  Future<double> getTotalDownloadedMb() async {
    return TafseerBook.allBooks.fold<double>(
      0.0,
      (sum, book) => sum + book.approxSizeMb,
    );
  }

  /// Ensures a bundled asset database `assets/database/{bookId}.db` is extracted
  /// to local storage so `sqlite3.open` can read it directly.
  Future<File?> ensureBundledPack(String bookId) async {
    final normalized = _normalizeBookId(bookId);
    if (normalized == 'muyassar') return null;

    if (_pendingExtracts.containsKey(normalized)) {
      return _pendingExtracts[normalized];
    }

    final future = _extractBundledAsset(normalized);
    _pendingExtracts[normalized] = future;
    try {
      return await future;
    } finally {
      _pendingExtracts.remove(normalized);
    }
  }

  Future<File?> _extractBundledAsset(String normalized) async {
    // In Flutter test environment, read directly from assets/database/ to avoid
    // copying ~100MB of SQLite files on every test run.
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      final devFile = _findLocalAssetFile(normalized);
      if (devFile != null && devFile.existsSync()) {
        return devFile;
      }
    }

    try {
      final targetPath = await getPackFilePath(normalized);
      final targetFile = File(targetPath);

      final byteData = await rootBundle.load('assets/database/$normalized.db');
      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      if (!targetFile.existsSync() || targetFile.lengthSync() != bytes.length) {
        _closePackConnection(normalized);
        final dir = Directory(p.dirname(targetPath));
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }
        await targetFile.writeAsBytes(bytes, flush: true);
        debugPrint(
          '[TafseerPackManager] Extracted bundled asset $normalized.db (${bytes.length} bytes)',
        );
      }
      return targetFile;
    } catch (e) {
      // Fallback for unit tests or dev environments where rootBundle/path_provider isn't populated
      final devFile = _findLocalAssetFile(normalized);
      if (devFile != null && devFile.existsSync()) {
        return devFile;
      }
      debugPrint('[TafseerPackManager] Could not load bundled asset $normalized.db: $e');
      return null;
    }
  }

  File? _findLocalAssetFile(String normalized) {
    final candidatePaths = [
      p.join('assets', 'database', '$normalized.db'),
      p.join(Directory.current.path, 'assets', 'database', '$normalized.db'),
      p.join('tool', 'packs', '$normalized.db'),
    ];
    for (final path in candidatePaths) {
      try {
        final f = File(path);
        if (f.existsSync() && f.lengthSync() > 1024) {
          return f;
        }
      } catch (_) {}
    }
    return null;
  }

  /// Pre-extracts all bundled databases in the background on startup if needed
  Future<void> preloadBundledBooks() async {
    for (final book in TafseerBook.allBooks) {
      if (book.id != 'muyassar') {
        await ensureBundledPack(book.id);
      }
    }
  }

  void _closePackConnection(String bookId) {
    if (_openedPacks.containsKey(bookId)) {
      try {
        _openedPacks[bookId]?.dispose();
      } catch (_) {}
      _openedPacks.remove(bookId);
    }
  }

  /// Queries authentic Ayah commentary 100% offline:
  /// - If `muyassar`: reads from bundled Al-Muyassar database.
  /// - For all other bundled books: ensures asset extraction and queries
  ///   `SELECT text FROM tafseer WHERE surah = ? AND ayah = ? LIMIT 1;`.
  Future<String?> getAyahTafseer({
    required String bookId,
    required int surah,
    required int ayah,
  }) async {
    final normalized = _normalizeBookId(bookId);

    // 1. Bundled baseline: Al-Muyassar
    if (normalized == 'muyassar') {
      return _bundledDbHelper.queryTafseer(
        bookId: 'muyassar',
        surah: surah,
        ayah: ayah,
      );
    }

    // 2. Open bundled book database (extracting from assets on first access)
    try {
      Database packDb;
      if (_openedPacks.containsKey(normalized)) {
        packDb = _openedPacks[normalized]!;
      } else {
        final file = await ensureBundledPack(normalized);
        if (file == null || !file.existsSync()) {
          return null;
        }
        packDb = sqlite3.open(file.path, mode: OpenMode.readOnly);
        _openedPacks[normalized] = packDb;
      }

      // Query standardized `tafseer` table or view: `(surah, ayah, text)`
      try {
        final result = packDb.select(
          'SELECT text FROM tafseer WHERE surah = ? AND ayah = ? LIMIT 1;',
          [surah, ayah],
        );
        if (result.isNotEmpty) {
          final text = result.first['text'] as String?;
          if (text != null && text.trim().isNotEmpty) {
            return text.trim();
          }
        }
      } catch (_) {
        // Fallback for legacy format: `tafseer_content (book_id, surah, ayah, text)`
        final fallback = packDb.select(
          'SELECT text FROM tafseer_content WHERE surah = ? AND ayah = ? LIMIT 1;',
          [surah, ayah],
        );
        if (fallback.isNotEmpty) {
          final text = fallback.first['text'] as String?;
          if (text != null && text.trim().isNotEmpty) {
            return text.trim();
          }
        }
      }
    } catch (e) {
      debugPrint('[TafseerPackManager] Error reading bundled pack $normalized for $surah:$ayah: $e');
    }

    return null;
  }

  /// Closes all database connections and releases resources
  void dispose() {
    for (final db in _openedPacks.values) {
      try {
        db.dispose();
      } catch (_) {}
    }
    _openedPacks.clear();
    _pendingExtracts.clear();
    _packsDirPath = null;
  }
}
