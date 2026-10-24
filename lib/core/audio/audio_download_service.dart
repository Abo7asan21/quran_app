import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class AudioDownloadService {
  final Dio _dio = Dio();

  /// Returns local File path for given reciter and surah
  Future<File> getLocalSurahFile(String reciterId, int surahNumber) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final surahPad = surahNumber.toString().padLeft(3, '0');
    final filePath = '${docsDir.path}/audio/$reciterId/$surahPad.mp3';
    return File(filePath);
  }

  /// Checks if surah audio file exists on disk
  Future<bool> isSurahDownloaded(String reciterId, int surahNumber) async {
    try {
      final file = await getLocalSurahFile(reciterId, surahNumber);
      return file.existsSync();
    } catch (_) {
      return false;
    }
  }

  /// Downloads full surah audio with progress callback
  Future<bool> downloadSurah({
    required String reciterId,
    required int surahNumber,
    required String url,
    required void Function(double progress) onProgress,
  }) async {
    try {
      final file = await getLocalSurahFile(reciterId, surahNumber);
      await file.parent.create(recursive: true);

      await _dio.download(
        url,
        file.path,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress(received / total);
          }
        },
      );

      return true;
    } catch (e) {
      debugPrint('Error downloading surah audio: $e');
      // Clean up partial download file if failed
      try {
        final file = await getLocalSurahFile(reciterId, surahNumber);
        if (file.existsSync()) {
          await file.delete();
        }
      } catch (_) {}
      return false;
    }
  }

  /// Deletes downloaded audio file for specific surah
  Future<bool> deleteSurahAudio(String reciterId, int surahNumber) async {
    try {
      final file = await getLocalSurahFile(reciterId, surahNumber);
      if (file.existsSync()) {
        await file.delete();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting audio file: $e');
    }
    return false;
  }

  /// Calculates total size of all downloaded audio files in MB
  Future<double> getTotalStorageUsageMB() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${docsDir.path}/audio');

      if (!audioDir.existsSync()) return 0.0;

      int totalBytes = 0;
      await for (final entity in audioDir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          totalBytes += await entity.length();
        }
      }
      return totalBytes / (1024 * 1024);
    } catch (e) {
      debugPrint('Error calculating audio storage size: $e');
      return 0.0;
    }
  }

  /// Clears all downloaded audio recitations from device storage
  Future<void> clearAllDownloads() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${docsDir.path}/audio');

      if (audioDir.existsSync()) {
        await audioDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('Error clearing audio downloads: $e');
    }
  }
}
