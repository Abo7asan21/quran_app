import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/memorization_repository.dart';

final memorizationRepositoryProvider = Provider<MemorizationRepository>((ref) {
  return MemorizationRepository();
});

class MemorizedSurahsNotifier extends StateNotifier<AsyncValue<Set<int>>> {
  final MemorizationRepository _repository;

  MemorizedSurahsNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final set = await _repository.getMemorizedSurahs();
      state = AsyncValue.data(set);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleMemorized(int surahNumber) async {
    try {
      final updatedSet = await _repository.toggleMemorized(surahNumber);
      state = AsyncValue.data(updatedSet);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final memorizedSurahsProvider =
    StateNotifierProvider<MemorizedSurahsNotifier, AsyncValue<Set<int>>>((ref) {
  final repo = ref.watch(memorizationRepositoryProvider);
  return MemorizedSurahsNotifier(repo);
});

final memorizedCountProvider = Provider<int>((ref) {
  final asyncVal = ref.watch(memorizedSurahsProvider);
  return asyncVal.when(
    data: (set) => set.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

class MemorizeTestState {
  final int selectedSurahNumber;
  final bool isHideModeEnabled;
  final Set<int> revealedAyahs;
  final int audioLoopCount; // 1, 3, 5, or 999 for loop

  const MemorizeTestState({
    this.selectedSurahNumber = 1,
    this.isHideModeEnabled = false,
    this.revealedAyahs = const {},
    this.audioLoopCount = 1,
  });

  MemorizeTestState copyWith({
    int? selectedSurahNumber,
    bool? isHideModeEnabled,
    Set<int>? revealedAyahs,
    int? audioLoopCount,
  }) {
    return MemorizeTestState(
      selectedSurahNumber: selectedSurahNumber ?? this.selectedSurahNumber,
      isHideModeEnabled: isHideModeEnabled ?? this.isHideModeEnabled,
      revealedAyahs: revealedAyahs ?? this.revealedAyahs,
      audioLoopCount: audioLoopCount ?? this.audioLoopCount,
    );
  }
}

class MemorizeTestNotifier extends StateNotifier<MemorizeTestState> {
  MemorizeTestNotifier() : super(const MemorizeTestState());

  void setSelectedSurah(int surahNumber) {
    state = state.copyWith(
      selectedSurahNumber: surahNumber,
      revealedAyahs: {}, // reset revealed ayahs when changing surah
    );
  }

  void toggleHideMode() {
    state = state.copyWith(
      isHideModeEnabled: !state.isHideModeEnabled,
      revealedAyahs: {}, // reset revealed state on toggle
    );
  }

  void toggleAyahReveal(int ayahNumber) {
    final updated = Set<int>.from(state.revealedAyahs);
    if (updated.contains(ayahNumber)) {
      updated.remove(ayahNumber);
    } else {
      updated.add(ayahNumber);
    }
    state = state.copyWith(revealedAyahs: updated);
  }

  void revealAll(List<int> allAyahNumbers) {
    state = state.copyWith(revealedAyahs: allAyahNumbers.toSet());
  }

  void hideAll() {
    state = state.copyWith(revealedAyahs: {});
  }

  void setAudioLoopCount(int count) {
    state = state.copyWith(audioLoopCount: count);
  }
}

final memorizeTestNotifierProvider =
    StateNotifierProvider<MemorizeTestNotifier, MemorizeTestState>((ref) {
  return MemorizeTestNotifier();
});
