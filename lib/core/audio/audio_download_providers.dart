import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_download_service.dart';

final audioDownloadServiceProvider = Provider<AudioDownloadService>((ref) {
  return AudioDownloadService();
});

class DownloadProgressNotifier extends StateNotifier<Map<String, double>> {
  final AudioDownloadService _service;

  DownloadProgressNotifier(this._service) : super({});

  String _key(String reciterId, int surahNumber) => '${reciterId}_$surahNumber';

  double? getProgress(String reciterId, int surahNumber) {
    return state[_key(reciterId, surahNumber)];
  }

  bool isDownloading(String reciterId, int surahNumber) {
    final progress = getProgress(reciterId, surahNumber);
    return progress != null && progress >= 0.0 && progress < 1.0;
  }

  Future<bool> startDownload({
    required String reciterId,
    required int surahNumber,
    required String url,
  }) async {
    final key = _key(reciterId, surahNumber);
    state = {...state, key: 0.0};

    final success = await _service.downloadSurah(
      reciterId: reciterId,
      surahNumber: surahNumber,
      url: url,
      onProgress: (progress) {
        state = {...state, key: progress};
      },
    );

    final newState = Map<String, double>.from(state);
    newState.remove(key);
    state = newState;

    return success;
  }
}

final downloadProgressNotifierProvider =
    StateNotifierProvider<DownloadProgressNotifier, Map<String, double>>((ref) {
  final service = ref.watch(audioDownloadServiceProvider);
  return DownloadProgressNotifier(service);
});

class DownloadedSurahsNotifier extends StateNotifier<Set<String>> {
  final AudioDownloadService _service;

  DownloadedSurahsNotifier(this._service) : super({}) {
    scanDownloadedFiles();
  }

  String _key(String reciterId, int surahNumber) => '${reciterId}_$surahNumber';

  Future<void> scanDownloadedFiles() async {
    final set = <String>{};
    const reciterIds = ['alafasy', 'husary', 'minshawy', 'abdulbasit'];
    for (final rId in reciterIds) {
      for (int i = 1; i <= 114; i++) {
        if (await _service.isSurahDownloaded(rId, i)) {
          set.add(_key(rId, i));
        }
      }
    }
    state = set;
  }

  void markDownloaded(String reciterId, int surahNumber) {
    state = {...state, _key(reciterId, surahNumber)};
  }

  void markDeleted(String reciterId, int surahNumber) {
    final newState = Set<String>.from(state);
    newState.remove(_key(reciterId, surahNumber));
    state = newState;
  }

  void clearAll() {
    state = {};
  }
}

final downloadedSurahsProvider =
    StateNotifierProvider<DownloadedSurahsNotifier, Set<String>>((ref) {
  final service = ref.watch(audioDownloadServiceProvider);
  return DownloadedSurahsNotifier(service);
});

final storageUsageProvider = FutureProvider.autoDispose<double>((ref) async {
  final service = ref.watch(audioDownloadServiceProvider);
  return await service.getTotalStorageUsageMB();
});
