import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../audio/presentation/providers/unified_audio_notifier.dart';
import '../../data/duas_data.dart';
import '../../domain/entities/dua_model.dart';

class DuaAudioState {
  final DuaItem? currentDua;
  final DuaReciter? currentReciter;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final String? errorMessage;
  final bool isDockVisible;
  final String? activeSource;

  const DuaAudioState({
    this.currentDua,
    this.currentReciter,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
    this.isDockVisible = false,
    this.activeSource,
  });

  DuaAudioState copyWith({
    DuaItem? currentDua,
    DuaReciter? currentReciter,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool? isDockVisible,
    String? activeSource,
  }) {
    return DuaAudioState(
      currentDua: currentDua ?? this.currentDua,
      currentReciter: currentReciter ?? this.currentReciter,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: errorMessage,
      isDockVisible: isDockVisible ?? this.isDockVisible,
      activeSource: activeSource ?? this.activeSource,
    );
  }
}

class DuaAudioPlayerNotifier extends StateNotifier<DuaAudioState> {
  final Ref _ref;
  ProviderSubscription<UnifiedAudioState>? _sub;

  DuaAudioPlayerNotifier(this._ref) : super(const DuaAudioState()) {
    _initSync();
  }

  void _initSync() {
    _sub = _ref.listen<UnifiedAudioState>(
      unifiedAudioPlayerProvider,
      (previous, next) {
        if (next.isDua && next.duaId != null) {
          final dua = DuasRepository.getById(next.duaId!);
          state = state.copyWith(
            currentDua: dua ?? state.currentDua,
            currentReciter: next.currentDuaReciter,
            isPlaying: next.isPlaying,
            isLoading: next.isLoading,
            position: next.position,
            duration: next.duration,
            isDockVisible: next.isDockVisible,
            errorMessage: next.errorMessage,
          );
        } else {
          // If another source (Quran) is playing or audio stopped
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

  Future<void> playReciter({
    required DuaItem dua,
    required DuaReciter reciter,
  }) async {
    state = state.copyWith(
      currentDua: dua,
      currentReciter: reciter,
      isLoading: true,
      isDockVisible: true,
    );

    await _ref.read(unifiedAudioPlayerProvider.notifier).playDua(
          duaId: dua.id,
          duaTitle: dua.title,
          reciter: reciter,
        );
  }

  Future<void> togglePlayPause() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).togglePlayPause();
  }

  Future<void> seek(Duration pos) async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).seek(pos);
  }

  Future<void> seekForward10Seconds() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).seekForward10Seconds();
  }

  Future<void> seekBackward10Seconds() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).seekBackward10Seconds();
  }

  Future<void> stopAndClose() async {
    await _ref.read(unifiedAudioPlayerProvider.notifier).stopAndDismiss();
    state = state.copyWith(
      isPlaying: false,
      isLoading: false,
      isDockVisible: false,
      position: Duration.zero,
    );
  }

  void hideDock() {
    state = state.copyWith(isDockVisible: false);
  }

  @override
  void dispose() {
    _sub?.close();
    super.dispose();
  }
}

final duaAudioPlayerProvider =
    StateNotifierProvider<DuaAudioPlayerNotifier, DuaAudioState>((ref) {
  return DuaAudioPlayerNotifier(ref);
});
