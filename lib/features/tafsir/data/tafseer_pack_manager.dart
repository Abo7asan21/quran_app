import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_storage/firebase_storage.dart';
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
  late final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 20),
      followRedirects: true,
      maxRedirects: 5,
    ),
  );
  final Map<String, Database> _openedPacks = {};
  String? _packsDirPath;

  /// Sets or overrides the packs directory path (e.g. for testing)
  void setPacksDirPath(String? path) {
    _packsDirPath = path;
  }

  /// Default Firebase Storage URL template for downloadable tafseer packs (capitalized folder)
  static const String _defaultUrlTemplate =
      'https://firebasestorage.googleapis.com/v0/b/ayat-b48f0.firebasestorage.app/o/Tafseer%2F{book_id}.db?alt=media';

  /// Resolves the authentic Firebase Storage download URL for a given pack.
  /// Prioritizes the capitalized folder `Tafseer/{book_id}.db`.
  Future<String> resolveDownloadUrl(String bookId) async {
    // Must match Firebase Storage folder: 'Tafseer/'
    try {
      final ref = FirebaseStorage.instance.ref('Tafseer/$bookId.db');
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('[TafseerPackManager] FirebaseStorage ref Tafseer/$bookId.db failed: $e, checking fallback...');
      try {
        // Fallback check for lowercase if ever needed
        final fallbackRef = FirebaseStorage.instance.ref('tafseer/$bookId.db');
        return await fallbackRef.getDownloadURL();
      } catch (fallbackError) {
        debugPrint('[TafseerPackManager] FirebaseStorage fallback failed: $fallbackError, using direct REST URL template');
        return _defaultUrlTemplate.replaceAll('{book_id}', bookId);
      }
    }
  }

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

  /// Returns the local file path string for a given book's pack
  Future<String> getPackFilePath(String bookId) async {
    final dir = await getPacksDirPath();
    return p.join(dir, '$bookId.db');
  }

  /// Returns the local file handle for a given book's pack
  Future<File> getPackFile(String bookId) async {
    final savePath = await getPackFilePath(bookId);
    return File(savePath);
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

  /// Searches for an existing pack in the local development/tool directory
  File? findLocalDevPackFile(String bookId) {
    final candidatePaths = [
      p.join('tool', 'packs', '$bookId.db'),
      p.join(Directory.current.path, 'tool', 'packs', '$bookId.db'),
      p.join(Directory.current.path, '..', 'tool', 'packs', '$bookId.db'),
      p.normalize(p.join(Directory.current.path, '..', '..', 'tool', 'packs', '$bookId.db')),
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

  /// Copies a local pack from dev directory if present.
  /// Returns true if copied successfully.
  Future<bool> copyLocalDevPack(String bookId, {void Function(double progress)? onProgress}) async {
    final devFile = findLocalDevPackFile(bookId);
    if (devFile == null || !devFile.existsSync()) {
      return false;
    }
    onProgress?.call(0.0);
    final savePath = await getPackFilePath(bookId);
    final dir = Directory(p.dirname(savePath));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final targetFile = File(savePath);
    _closePackConnection(bookId);
    if (targetFile.existsSync()) {
      targetFile.deleteSync();
    }
    devFile.copySync(targetFile.path);
    onProgress?.call(1.0);
    debugPrint('[TafseerPackManager] Copied local dev pack for $bookId (${targetFile.lengthSync()} bytes)');
    return true;
  }

  /// Downloads a modular pack via Dio with real-time percentage progress.
  /// In debug/test mode, if a local pack exists at `tool/packs/{book_id}.db`,
  /// it is copied directly without waiting for network.
  Future<void> downloadPack(
    String bookId, {
    required void Function(double progress) onProgress,
    CancelToken? cancelToken,
    String? customUrl,
    bool preferLocalDev = true,
  }) async {
    if (bookId == 'muyassar') {
      onProgress(1.0);
      return;
    }

    final savePath = await getPackFilePath(bookId);
    final dir = Directory(p.dirname(savePath));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final targetFile = File(savePath);

    // 1. Direct local test fallback (for development / testing):
    // If running in debug/test mode and the file already exists on PC at tool/packs/{book_id}.db,
    // allow copying it directly to app_documents/packs/{book_id}.db to test offline reading UI immediately.
    if (preferLocalDev && (kDebugMode || Platform.environment.containsKey('FLUTTER_TEST'))) {
      final localDevFile = findLocalDevPackFile(bookId);
      if (localDevFile != null && localDevFile.existsSync() && localDevFile.lengthSync() > 1024) {
        debugPrint('[TafseerPackManager] Debug mode: copying local dev pack directly from ${localDevFile.path}');
        onProgress(0.0);
        await Future.delayed(const Duration(milliseconds: 50));
        _closePackConnection(bookId);
        if (targetFile.existsSync()) {
          targetFile.deleteSync();
        }
        localDevFile.copySync(targetFile.path);
        onProgress(1.0);
        debugPrint('[TafseerPackManager] Successfully installed local dev pack $bookId (${targetFile.lengthSync()} bytes)');
        return;
      }
    }

    onProgress(0.0);

    final downloadUrl = customUrl ?? await resolveDownloadUrl(bookId);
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
      // Local development fallback: If network failed (e.g. 404 on Firebase) and local dev pack exists
      final localDevFile = findLocalDevPackFile(bookId);
      if (localDevFile != null && localDevFile.existsSync() && localDevFile.lengthSync() > 1024) {
        debugPrint('[TafseerPackManager] Network failed ($e), falling back to local dev pack at ${localDevFile.path}');
        _closePackConnection(bookId);
        if (targetFile.existsSync()) {
          targetFile.deleteSync();
        }
        await localDevFile.copy(targetFile.path);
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
    _packsDirPath = null;
  }
}
