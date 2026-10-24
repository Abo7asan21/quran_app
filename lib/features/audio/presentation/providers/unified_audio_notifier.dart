import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/audio/audio_download_service.dart';
import '../../../duas/domain/entities/dua_model.dart';
import '../../domain/entities/reciter.dart';

enum UnifiedAudioSourceType {
  quranAyah,
  quranSurah,
  dua,
}

class UnifiedAudioState {
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final bool isDockVisible;
  final String? errorMessage;

  final UnifiedAudioSourceType? sourceType;
  final String title;
  final String reciterName;
  final String? targetRoute;

  // Quran metadata
  final Reciter currentQuranReciter;
  final int? currentSurahNumber;
  final String? currentSurahNameArabic;
  final int? currentAyahNumber;
  final int? totalAyahsInSurah;
  final bool isFullSurahMode;

  // Dua metadata
  final String? duaId;
  final String? duaTitle;
  final DuaReciter? currentDuaReciter;

  const UnifiedAudioState({
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isDockVisible = false,
    this.errorMessage,
    this.sourceType,
    this.title = '',
    this.reciterName = '',
    this.targetRoute,
    required this.currentQuranReciter,
    this.currentSurahNumber,
    this.currentSurahNameArabic,
    this.currentAyahNumber,
    this.totalAyahsInSurah,
    this.isFullSurahMode = false,
    this.duaId,
    this.duaTitle,
    this.currentDuaReciter,
  });

  bool get hasActiveAudio => isDockVisible && (title.isNotEmpty || isPlaying);
  bool get isQuran =>
      sourceType == UnifiedAudioSourceType.quranAyah ||
      sourceType == UnifiedAudioSourceType.quranSurah;
  bool get isDua => sourceType == UnifiedAudioSourceType.dua;

  UnifiedAudioState copyWith({
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    bool? isDockVisible,
    String? errorMessage,
    UnifiedAudioSourceType? sourceType,
    String? title,
    String? reciterName,
    String? targetRoute,
    Reciter? currentQuranReciter,
    int? currentSurahNumber,
    String? currentSurahNameArabic,
    int? currentAyahNumber,
    int? totalAyahsInSurah,
    bool? isFullSurahMode,
    String? duaId,
    String? duaTitle,
    DuaReciter? currentDuaReciter,
  }) {
    return UnifiedAudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isDockVisible: isDockVisible ?? this.isDockVisible,
      errorMessage: errorMessage,
      sourceType: sourceType ?? this.sourceType,
      title: title ?? this.title,
      reciterName: reciterName ?? this.reciterName,
      targetRoute: targetRoute ?? this.targetRoute,
      currentQuranReciter: currentQuranReciter ?? this.currentQuranReciter,
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      currentSurahNameArabic:
          currentSurahNameArabic ?? this.currentSurahNameArabic,
      currentAyahNumber: currentAyahNumber ?? this.currentAyahNumber,
      totalAyahsInSurah: totalAyahsInSurah ?? this.totalAyahsInSurah,
      isFullSurahMode: isFullSurahMode ?? this.isFullSurahMode,
      duaId: duaId ?? this.duaId,
      duaTitle: duaTitle ?? this.duaTitle,
      currentDuaReciter: currentDuaReciter ?? this.currentDuaReciter,
    );
  }
}

final unifiedAudioPlayerProvider =
    StateNotifierProvider<UnifiedAudioNotifier, UnifiedAudioState>((ref) {
  return UnifiedAudioNotifier();
});

class UnifiedAudioNotifier extends StateNotifier<UnifiedAudioState> {
  static final AudioPlayer _sharedPlayer = AudioPlayer();
  final AudioDownloadService _downloadService = AudioDownloadService();

  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _durationSubscription;

  UnifiedAudioNotifier()
      : super(UnifiedAudioState(
          currentQuranReciter: Reciter.defaultReciters.first,
        )) {
    _initStreams();
  }

  static AudioPlayer get sharedPlayer => _sharedPlayer;
  AudioPlayer get player => _sharedPlayer;

  void _initStreams() {
    _playerStateSubscription =
        _sharedPlayer.playerStateStream.listen((playerState) {
      final isPlaying = playerState.playing;
      final processingState = playerState.processingState;

      final isLoading = processingState == ProcessingState.loading ||
          processingState == ProcessingState.buffering;

      state = state.copyWith(
        isPlaying: isPlaying,
        isLoading: isLoading,
      );

      // Auto-advance when Quran ayah completes
      if (processingState == ProcessingState.completed) {
        if (state.sourceType == UnifiedAudioSourceType.quranAyah) {
          _handleAyahCompleted();
        } else {
          state = state.copyWith(
            isPlaying: false,
            position: Duration.zero,
          );
          _sharedPlayer.seek(Duration.zero);
          _sharedPlayer.pause();
        }
      }
    }, onError: (Object e, StackTrace s) {
      debugPrint('Unified Audio Player stream error: $e');
      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        errorMessage: 'تعذر تشغيل الصوت، يرجى التحقق من اتصال الإنترنت',
      );
    });

    _positionSubscription = _sharedPlayer.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _durationSubscription = _sharedPlayer.durationStream.listen((dur) {
      if (dur != null) {
        state = state.copyWith(duration: dur);
      }
    });
  }

  void _handleAyahCompleted() {
    if (state.currentAyahNumber != null &&
        state.totalAyahsInSurah != null &&
        state.currentAyahNumber! < state.totalAyahsInSurah!) {
      skipNext();
    } else {
      state = state.copyWith(isPlaying: false, isDockVisible: false);
    }
  }

  Future<bool> _assetExists(String path) async {
    try {
      await rootBundle.load(path);
      return true;
    } catch (_) {
      return false;
    }
  }

  String _buildQuranAudioUrl(Reciter reciter, int surahNumber, int ayahNumber) {
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return '${reciter.baseUrl}$s$a.mp3';
  }

  /// 1. Play Quran Ayah
  Future<void> playAyah({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int totalAyahs,
    Reciter? reciter,
  }) async {
    try {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {}

    final activeReciter = reciter ?? state.currentQuranReciter;
    final url = _buildQuranAudioUrl(activeReciter, surahNumber, ayahNumber);
    final displayTitle = 'سورة $surahName (آية $ayahNumber)';
    final targetRoute = '/mushaf/surah/$surahNumber?ayah=$ayahNumber';

    state = state.copyWith(
      sourceType: UnifiedAudioSourceType.quranAyah,
      title: displayTitle,
      reciterName: activeReciter.nameArabic,
      targetRoute: targetRoute,
      currentQuranReciter: activeReciter,
      currentSurahNumber: surahNumber,
      currentSurahNameArabic: surahName,
      currentAyahNumber: ayahNumber,
      totalAyahsInSurah: totalAyahs,
      isFullSurahMode: false,
      isLoading: true,
      isDockVisible: true,
      errorMessage: null,
    );

    final mediaItem = MediaItem(
      id: 'ayah_${activeReciter.id}_${surahNumber}_$ayahNumber',
      album: 'آيات',
      title: displayTitle,
      artist: activeReciter.nameArabic,
      artUri: Uri.parse('asset:///assets/icon/app_icon.png'),
      duration: state.duration > Duration.zero ? state.duration : null,
    );

    try {
      final audioSource = AudioSource.uri(
        Uri.parse(url),
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept': '*/*',
        },
        tag: mediaItem,
      );

      await _sharedPlayer.stop();
      await _sharedPlayer.setAudioSource(audioSource);
      await _sharedPlayer.play();
    } catch (e) {
      debugPrint('Play Quran Ayah error: $e');
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        errorMessage: 'تعذر تشغيل تلاوة الآية',
      );
    }
  }

  /// 2. Play Full Quran Surah
  Future<void> playFullSurah({
    required int surahNumber,
    required String surahName,
    int totalAyahs = 0,
    Reciter? reciter,
  }) async {
    try {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {}

    final activeReciter = reciter ?? state.currentQuranReciter;
    final displayTitle = 'سورة $surahName';
    final targetRoute = '/mushaf/surah/$surahNumber';

    state = state.copyWith(
      sourceType: UnifiedAudioSourceType.quranSurah,
      title: displayTitle,
      reciterName: activeReciter.nameArabic,
      targetRoute: targetRoute,
      currentQuranReciter: activeReciter,
      currentSurahNumber: surahNumber,
      currentSurahNameArabic: surahName,
      currentAyahNumber: null,
      totalAyahsInSurah: totalAyahs,
      isFullSurahMode: true,
      isLoading: true,
      isDockVisible: true,
      errorMessage: null,
    );

    final mediaItem = MediaItem(
      id: 'surah_${activeReciter.id}_$surahNumber',
      album: 'آيات',
      title: displayTitle,
      artist: activeReciter.nameArabic,
      artUri: Uri.parse('asset:///assets/icon/app_icon.png'),
      duration: state.duration > Duration.zero ? state.duration : null,
    );

    final s = surahNumber.toString().padLeft(3, '0');
    final url = '${activeReciter.fullSurahBaseUrl}$s.mp3';

    try {
      final isDownloaded =
          await _downloadService.isSurahDownloaded(activeReciter.id, surahNumber);
      final AudioSource audioSource;
      if (isDownloaded) {
        final localFile = await _downloadService.getLocalSurahFile(
            activeReciter.id, surahNumber);
        audioSource = AudioSource.file(
          localFile.path,
          tag: mediaItem,
        );
      } else {
        audioSource = AudioSource.uri(
          Uri.parse(url),
          headers: const {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': '*/*',
          },
          tag: mediaItem,
        );
      }

      await _sharedPlayer.stop();
      await _sharedPlayer.setAudioSource(audioSource);
      await _sharedPlayer.play();
    } catch (e) {
      debugPrint('Play Full Surah error: $e');
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        errorMessage: 'تعذر تشغيل السورة كاملة',
      );
    }
  }

  /// Play Surah starting at an ayah
  Future<void> playSurah({
    required int surahNumber,
    required String surahName,
    required int totalAyahs,
    int startAyah = 1,
    Reciter? reciter,
  }) async {
    await playAyah(
      surahNumber: surahNumber,
      surahName: surahName,
      ayahNumber: startAyah,
      totalAyahs: totalAyahs,
      reciter: reciter,
    );
  }

  /// 3. Play Sacred Dua or Ziyarat
  Future<void> playDua({
    required String duaId,
    required String duaTitle,
    required DuaReciter reciter,
  }) async {
    try {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }
    } catch (_) {}

    final targetRoute = '/duas/$duaId';

    state = state.copyWith(
      sourceType: UnifiedAudioSourceType.dua,
      title: duaTitle,
      reciterName: reciter.name,
      targetRoute: targetRoute,
      duaId: duaId,
      duaTitle: duaTitle,
      currentDuaReciter: reciter,
      isLoading: true,
      isDockVisible: true,
      errorMessage: null,
    );

    final mediaItem = MediaItem(
      id: 'dua_${duaId}_${reciter.id}',
      album: 'آيات',
      title: duaTitle,
      artist: reciter.name,
      artUri: Uri.parse('asset:///assets/icon/app_icon.png'),
      duration: state.duration > Duration.zero ? state.duration : null,
    );

    // 1. Dynamic check for local asset first
    String? localAssetToPlay;
    if (reciter.assetPath != null &&
        reciter.assetPath!.isNotEmpty &&
        await _assetExists(reciter.assetPath!)) {
      localAssetToPlay = reciter.assetPath;
    } else {
      final dynamicAsset1 = 'assets/audio/duas/${duaId}_${reciter.id}.mp3';
      final dynamicAsset2 = 'assets/audio/duas/dua_${duaId}_${reciter.id}.mp3';
      if (await _assetExists(dynamicAsset1)) {
        localAssetToPlay = dynamicAsset1;
      } else if (await _assetExists(dynamicAsset2)) {
        localAssetToPlay = dynamicAsset2;
      }
    }

    try {
      final AudioSource audioSource;
      if (localAssetToPlay != null) {
        audioSource = AudioSource.asset(
          localAssetToPlay,
          tag: mediaItem,
        );
      } else if (reciter.audioUrl.isNotEmpty) {
        audioSource = AudioSource.uri(
          Uri.parse(reciter.audioUrl),
          headers: const {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': '*/*',
          },
          tag: mediaItem,
        );
      } else {
        throw Exception('لا يتوفر مسار صوتي صالح لهذا القارئ');
      }

      await _sharedPlayer.stop();
      await _sharedPlayer.setAudioSource(audioSource);
      await _sharedPlayer.play();
    } catch (e) {
      debugPrint('Play Dua error: $e');
      state = state.copyWith(
        isLoading: false,
        isPlaying: false,
        errorMessage:
            'تعذر تشغيل الصوت، يرجى التأكد من اتصال الإنترنت أو تجربة قارئ آخر',
      );
    }
  }

  /// Common Controls
  Future<void> togglePlayPause() async {
    if (_sharedPlayer.playing) {
      await _sharedPlayer.pause();
    } else {
      await _sharedPlayer.play();
    }
  }

  Future<void> seek(Duration position) async {
    await _sharedPlayer.seek(position);
  }

  Future<void> seekForward10Seconds() async {
    final newPos = _sharedPlayer.position + const Duration(seconds: 10);
    final maxPos = state.duration;
    final target =
        (maxPos > Duration.zero && newPos > maxPos) ? maxPos : newPos;
    await _sharedPlayer.seek(target);
  }

  Future<void> seekBackward10Seconds() async {
    final newPos = _sharedPlayer.position - const Duration(seconds: 10);
    final target = newPos < Duration.zero ? Duration.zero : newPos;
    await _sharedPlayer.seek(target);
  }

  Future<void> skipNext() async {
    if (state.sourceType == UnifiedAudioSourceType.quranAyah &&
        state.currentSurahNumber != null &&
        state.currentAyahNumber != null &&
        state.totalAyahsInSurah != null &&
        state.currentAyahNumber! < state.totalAyahsInSurah!) {
      await playAyah(
        surahNumber: state.currentSurahNumber!,
        surahName: state.currentSurahNameArabic ?? '',
        ayahNumber: state.currentAyahNumber! + 1,
        totalAyahs: state.totalAyahsInSurah!,
        reciter: state.currentQuranReciter,
      );
    } else {
      await seekForward10Seconds();
    }
  }

  Future<void> skipPrevious() async {
    if (state.sourceType == UnifiedAudioSourceType.quranAyah &&
        state.currentSurahNumber != null &&
        state.currentAyahNumber != null &&
        state.totalAyahsInSurah != null &&
        state.currentAyahNumber! > 1) {
      await playAyah(
        surahNumber: state.currentSurahNumber!,
        surahName: state.currentSurahNameArabic ?? '',
        ayahNumber: state.currentAyahNumber! - 1,
        totalAyahs: state.totalAyahsInSurah!,
        reciter: state.currentQuranReciter,
      );
    } else {
      await seekBackward10Seconds();
    }
  }

  Future<void> stopAndDismiss() async {
    await _sharedPlayer.stop();
    state = state.copyWith(
      isPlaying: false,
      isDockVisible: false,
      position: Duration.zero,
    );
  }

  Future<void> stopAndClose() async {
    await stopAndDismiss();
  }

  void hideDock() {
    state = state.copyWith(isDockVisible: false);
  }

  void setQuranReciter(Reciter reciter) {
    state = state.copyWith(currentQuranReciter: reciter);
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _sharedPlayer.dispose();
    super.dispose();
  }
}
