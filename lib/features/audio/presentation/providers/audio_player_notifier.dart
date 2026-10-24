import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/reciter.dart';
import 'audio_state.dart';
import 'unified_audio_notifier.dart';

final audioPlayerProvider =
    StateNotifierProvider<AudioPlayerNotifier, AudioState>((ref) {
  return AudioPlayerNotifier(ref);
});

class AudioPlayerNotifier extends StateNotifier<AudioState> {
  final Ref _ref;
  ProviderSubscription<UnifiedAudioState>? _sub;

  AudioPlayerNotifier(this._ref)
      : super(AudioState(currentReciter: Reciter.defaultReciters.first)) {
    _initSync();
  }

  void _initSync() {
    _sub = _ref.listen<UnifiedAudioState>(
      unifiedAudioPlayerProvider,
      (previous, next) {
        if (next.isQuran) {
          state = state.copyWith(
            currentReciter: next.currentQuranReciter,
            currentSurahNumber: next.currentSurahNumber,
            currentSurahNameArabic: next.currentSurahNameArabic,
            currentAyahNumber: next.currentAyahNumber,
            totalAyahsInSurah: next.totalAyahsInSurah ?? state.totalAyahsInSurah,
            isFullSurahMode: next.isFullSurahMode,
            isPlaying: next.isPlaying,
            isLoading: next.isLoading,
            position: next.position,
            duration: next.duration,
            isDockVisible: next.isDockVisible,
            errorMessage: next.errorMessage,
          );
        } else {
          // If another source (Dua) is playing or audio stopped
          state = state.copyWith(
            isPlaying: false,
            isLoading: false,
            isDockVisible: false,
          );
        }
      },
      fireImmediately: true,
    );
  }

  Future<void> playAyah({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required int totalAyahs,
    Reciter? reciter,
  }) async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).playAyah(
          surahNumber: surahNumber,
          surahName: surahName,
          ayahNumber: ayahNumber,
          totalAyahs: totalAyahs,
          reciter: reciter ?? state.currentReciter,
        );
  }

  Future<void> playFullSurah({
    required int surahNumber,
    required String surahName,
    required int totalAyahs,
    Reciter? reciter,
  }) async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).playFullSurah(
          surahNumber: surahNumber,
          surahName: surahName,
          totalAyahs: totalAyahs,
          reciter: reciter ?? state.currentReciter,
        );
  }

  Future<void> playSurah({
    required int surahNumber,
    required String surahName,
    required int totalAyahs,
    int startAyah = 1,
    Reciter? reciter,
  }) async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).playSurah(
          surahNumber: surahNumber,
          surahName: surahName,
          totalAyahs: totalAyahs,
          startAyah: startAyah,
          reciter: reciter ?? state.currentReciter,
        );
  }

  Future<void> pause() async {
    if (state.isPlaying) {
      await _ref.read(unifiedAudioPlayerProvider.notifier).togglePlayPause();
    }
  }

  Future<void> resume() async {
    if (!state.isPlaying) {
      await _ref.read(unifiedAudioPlayerProvider.notifier).togglePlayPause();
    }
  }

  Future<void> seek(Duration position) async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).seek(position);
  }

  Future<void> togglePlayPause() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).togglePlayPause();
  }

  Future<void> skipNext() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).skipNext();
  }

  Future<void> skipPrevious() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).skipPrevious();
  }

  void changeReciter(Reciter newReciter) {
    _ref.read(unifiedAudioPlayerProvider.notifier).setQuranReciter(newReciter);
    state = state.copyWith(currentReciter: newReciter);
    if (state.hasActiveAudio) {
      if (state.isFullSurahMode) {
        playFullSurah(
          surahNumber: state.currentSurahNumber!,
          surahName: state.currentSurahNameArabic ?? '',
          totalAyahs: state.totalAyahsInSurah,
          reciter: newReciter,
        );
      } else if (state.currentAyahNumber != null) {
        playAyah(
          surahNumber: state.currentSurahNumber!,
          surahName: state.currentSurahNameArabic ?? '',
          ayahNumber: state.currentAyahNumber!,
          totalAyahs: state.totalAyahsInSurah,
          reciter: newReciter,
        );
      }
    }
  }

  Future<void> stopAndDismiss() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).stopAndDismiss();
    state = AudioState(
      currentReciter: state.currentReciter,
      isDockVisible: false,
    );
  }

  @override
  void dispose() {
    _sub?.close();
    super.dispose();
  }
}
