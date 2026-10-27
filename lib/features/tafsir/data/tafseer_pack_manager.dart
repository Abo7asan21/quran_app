import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'datasources/tafseer_database_helper.dart';

/// Service responsible for managing modular, on-demand downloadable Tafseer packs.
/// Downloaded packs are stored under `getApplicationDocumentsDirectory()/packs/{book_id}.db`.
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
  final Dio _dio = Dio();
  final Map<String, Database> _openedPacks = {};
  String? _packsDirPath;

  /// Sets or overrides the packs directory path (e.g. for testing)
  void setPacksDirPath(String? path) {
    _packsDirPath = path;
  }

  /// Default Firebase Storage URL template for downloadable tafseer packs
  static const String _defaultUrlTemplate =
      'https://firebasestorage.googleapis.com/v0/b/ayat-b48f0.firebasestorage.app/o/tafseer%2F{book_id}.db?alt=media';

  /// Resolves the absolute directory path where packs are stored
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

  /// Returns the local file handle for a given book's pack
  Future<File> getPackFile(String bookId) async {
    final dir = await getPacksDirPath();
    return File(p.join(dir, '$bookId.db'));
  }

  /// Synchronously checks if a pack file exists (if packsDirPath is already resolved)
  bool isPackDownloadedSync(String bookId) {
    if (bookId == 'muyassar') return true; // Always bundled
    if (_packsDirPath == null) return false;
    final file = File(p.join(_packsDirPath!, '$bookId.db'));
    return file.existsSync() && file.lengthSync() > 1024;
  }

  /// Asynchronously checks if a pack is downloaded and available locally
  Future<bool> isPackDownloaded(String bookId) async {
    if (bookId == 'muyassar') return true; // Always bundled
    final file = await getPackFile(bookId);
    return file.existsSync() && file.lengthSync() > 1024;
  }

  /// Returns the file size in megabytes of a downloaded pack, or null if not downloaded
  Future<double?> getDownloadedPackSizeMb(String bookId) async {
    if (bookId == 'muyassar') return 5.8;
    final file = await getPackFile(bookId);
    if (file.existsSync()) {
      return file.lengthSync() / (1024 * 1024);
    }
    return null;
  }

  /// Calculates total megabytes consumed by all downloaded tafseer packs
  Future<double> getTotalDownloadedMb() async {
    try {
      final dirPath = await getPacksDirPath();
      final dir = Directory(dirPath);
      if (!dir.existsSync()) return 0.0;

      int totalBytes = 0;
      await for (final file in dir.list(followLinks: false)) {
        if (file is File && file.path.endsWith('.db')) {
          totalBytes += file.lengthSync();
        }
      }
      return totalBytes / (1024 * 1024);
    } catch (e) {
      debugPrint('[TafseerPackManager] Error calculating total storage: $e');
      return 0.0;
    }
  }

  /// Downloads a modular pack via Dio with real-time percentage progress
  Future<void> downloadPack(
    String bookId, {
    required void Function(double progress) onProgress,
    CancelToken? cancelToken,
    String? customUrl,
  }) async {
    if (bookId == 'muyassar') {
      onProgress(1.0);
      return;
    }

    final downloadUrl = customUrl ?? _defaultUrlTemplate.replaceAll('{book_id}', bookId);
    final targetFile = await getPackFile(bookId);
    final tempFile = File('${targetFile.path}.tmp');

    if (tempFile.existsSync()) {
      try {
        tempFile.deleteSync();
      } catch (_) {}
    }

    try {
      debugPrint('[TafseerPackManager] Starting download for $bookId from $downloadUrl');
      await _dio.download(
        downloadUrl,
        tempFile.path,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            final progress = (received / total).clamp(0.0, 1.0);
            onProgress(progress);
          } else if (received > 0) {
            // Indeterminate progress
            onProgress(-1.0);
          }
        },
      );

      // Verify and rename
      if (tempFile.existsSync() && tempFile.lengthSync() > 1024) {
        // Close any existing connection before replacement
        _closePackConnection(bookId);

        if (targetFile.existsSync()) {
          targetFile.deleteSync();
        }
        tempFile.renameSync(targetFile.path);
        onProgress(1.0);
        debugPrint('[TafseerPackManager] Successfully installed pack $bookId (${targetFile.lengthSync()} bytes)');
      } else {
        throw Exception('Downloaded file is empty or corrupted');
      }
    } catch (e) {
      if (tempFile.existsSync()) {
        try {
          tempFile.deleteSync();
        } catch (_) {}
      }
      // Local development fallback: If tool/packs/$bookId.db exists on disk, copy it!
      final localDevFile = File('tool/packs/$bookId.db');
      if (localDevFile.existsSync()) {
        debugPrint('[TafseerPackManager] Local dev fallback: copying from tool/packs/$bookId.db');
        _closePackConnection(bookId);
        if (targetFile.existsSync()) {
          targetFile.deleteSync();
        }
        localDevFile.copySync(targetFile.path);
        onProgress(1.0);
        return;
      }
      debugPrint('[TafseerPackManager] Download failed for $bookId: $e');
      rethrow;
    }
  }

  /// Deletes a local pack file to immediately free up device storage
  Future<void> deletePack(String bookId) async {
    if (bookId == 'muyassar') return; // Cannot delete bundled pack

    _closePackConnection(bookId);

    final file = await getPackFile(bookId);
    if (file.existsSync()) {
      try {
        file.deleteSync();
        debugPrint('[TafseerPackManager] Deleted pack $bookId');
      } catch (e) {
        debugPrint('[TafseerPackManager] Error deleting pack file $bookId: $e');
      }
    }
  }

  /// Deletes all downloaded packs to free device storage
  Future<void> deleteAllPacks() async {
    // Close all open pack connections
    for (final bookId in _openedPacks.keys.toList()) {
      _closePackConnection(bookId);
    }

    final dirPath = await getPacksDirPath();
    final dir = Directory(dirPath);
    if (dir.existsSync()) {
      try {
        await for (final file in dir.list(followLinks: false)) {
          if (file is File) {
            file.deleteSync();
          }
        }
        debugPrint('[TafseerPackManager] All downloaded packs cleared.');
      } catch (e) {
        debugPrint('[TafseerPackManager] Error clearing packs: $e');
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

  /// Queries authentic Ayah commentary:
  /// - If `muyassar`: reads from bundled assets database.
  /// - If downloaded pack: queries local pack database (`SELECT text FROM tafseer WHERE surah = ? AND ayah = ?`).
  /// - If not downloaded: returns null.
  Future<String?> getAyahTafseer({
    required String bookId,
    required int surah,
    required int ayah,
  }) async {
    // 1. Bundled default: Al-Muyassar
    if (bookId == 'muyassar') {
      return _bundledDbHelper.queryTafseer(
        bookId: 'muyassar',
        surah: surah,
        ayah: ayah,
      );
    }

    // 2. Check if local pack file exists
    final isDownloaded = await isPackDownloaded(bookId);
    if (!isDownloaded) {
      return null; // Signals UI to show download card
    }

    // 3. Query local pack SQLite database
    try {
      Database packDb;
      if (_openedPacks.containsKey(bookId)) {
        packDb = _openedPacks[bookId]!;
      } else {
        final file = await getPackFile(bookId);
        packDb = sqlite3.open(file.path);
        try {
          packDb.execute('PRAGMA journal_mode = WAL;');
          packDb.execute('PRAGMA synchronous = NORMAL;');
        } catch (_) {}
        _openedPacks[bookId] = packDb;
      }

      // Try standardized pack table first: `tafseer (surah, ayah, text)`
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
      debugPrint('[TafseerPackManager] Error reading pack $bookId for $surah:$ayah: $e');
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
  }
}
