import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../data/repositories/mushaf_user_data_repository.dart';
import '../../domain/models/ayah_note_model.dart';
import '../../domain/models/mushaf_reading_mode.dart';
import '../../domain/models/mushaf_reading_settings.dart';
import '../../domain/models/playback_range.dart';

final mushafUserDataRepositoryProvider = Provider<MushafUserDataRepository>((ref) {
  return MushafUserDataRepository();
});

/// Mushaf Reading Settings Notifier
class MushafSettingsNotifier extends StateNotifier<MushafReadingSettings> {
  final MushafUserDataRepository _repo;

  MushafSettingsNotifier(this._repo) : super(const MushafReadingSettings()) {
    _load();
  }

  Future<void> _load() async {
    final loaded = await _repo.loadSettings();
    state = loaded;
  }

  Future<void> setReadingMode(MushafReadingMode mode) async {
    state = state.copyWith(readingMode: mode);
    await _repo.saveSettings(state);
  }

  Future<void> toggleContinuousText() async {
    state = state.copyWith(isContinuousText: !state.isContinuousText);
    await _repo.saveSettings(state);
  }

  Future<void> setFontSize(double size) async {
    state = state.copyWith(fontSize: size.clamp(20.0, 52.0));
    await _repo.saveSettings(state);
  }

  Future<void> toggleTranslation() async {
    state = state.copyWith(showTranslation: !state.showTranslation);
    await _repo.saveSettings(state);
  }

  Future<void> toggleTwoPageDisplay() async {
    state = state.copyWith(isTwoPageDisplay: !state.isTwoPageDisplay);
    await _repo.saveSettings(state);
  }

  Future<void> toggleKeepAwake() async {
    state = state.copyWith(keepScreenAwake: !state.keepScreenAwake);
    await _repo.saveSettings(state);
  }

  Future<void> toggleFocusMode() async {
    state = state.copyWith(isFocusMode: !state.isFocusMode);
    await _repo.saveSettings(state);
  }

  Future<void> updateLastRead({required int page, required int surah, required int ayah}) async {
    state = state.copyWith(
      lastReadPage: page.clamp(1, 604),
      lastReadSurah: surah.clamp(1, 114),
      lastReadAyah: ayah,
    );
    await _repo.saveSettings(state);
  }

  Future<bool> setStoppedHere({required int page, required int surah, required int ayah}) async {
    final updated = state.copyWith(
      stoppedHerePage: page,
      stoppedHereSurah: surah,
      stoppedHereAyah: ayah,
      lastReadPage: page,
      lastReadSurah: surah,
      lastReadAyah: ayah,
    );
    final success = await _repo.saveSettings(updated);
    if (success) {
      state = updated;
    }
    return success;
  }
}

final mushafSettingsProvider =
    StateNotifierProvider<MushafSettingsNotifier, MushafReadingSettings>((ref) {
  final repo = ref.watch(mushafUserDataRepositoryProvider);
  return MushafSettingsNotifier(repo);
});

/// Favorite Surahs Notifier
class FavoriteSurahsNotifier extends StateNotifier<Set<int>> {
  final MushafUserDataRepository _repo;

  FavoriteSurahsNotifier(this._repo) : super({}) {
    _load();
  }

  Future<void> _load() async {
    state = await _repo.loadFavoriteSurahs();
  }

  Future<void> toggle(int surahNumber) async {
    final next = Set<int>.from(state);
    if (next.contains(surahNumber)) {
      next.remove(surahNumber);
    } else {
      next.add(surahNumber);
    }
    state = next;
    await _repo.toggleFavoriteSurah(surahNumber);
  }
}

final favoriteSurahsProvider =
    StateNotifierProvider<FavoriteSurahsNotifier, Set<int>>((ref) {
  final repo = ref.watch(mushafUserDataRepositoryProvider);
  return FavoriteSurahsNotifier(repo);
});

/// User Notes Notifier
class UserNotesNotifier extends StateNotifier<List<AyahNoteModel>> {
  final MushafUserDataRepository _repo;

  UserNotesNotifier(this._repo) : super([]) {
    _load();
  }

  Future<void> _load() async {
    state = await _repo.loadAllNotes();
  }

  Future<bool> saveNote({
    required int surahNumber,
    required int ayahNumber,
    required String text,
  }) async {
    final ok = await _repo.saveNote(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      text: text,
    );
    if (ok) {
      await _load();
    }
    return ok;
  }

  Future<bool> deleteNote(int surahNumber, int ayahNumber) async {
    final ok = await _repo.deleteNote(surahNumber, ayahNumber);
    if (ok) {
      await _load();
    }
    return ok;
  }
}

final userNotesProvider =
    StateNotifierProvider<UserNotesNotifier, List<AyahNoteModel>>((ref) {
  final repo = ref.watch(mushafUserDataRepositoryProvider);
  return UserNotesNotifier(repo);
});

/// Current Mushaf Page (1..604)
final mushafCurrentPageProvider = StateProvider<int>((ref) => 1);

/// Selected Ayah for context menu
final selectedAyahProvider = StateProvider<Ayah?>((ref) => null);

/// Temporarily highlighted Ayah (e.g. from search result or deep link)
final highlightedAyahKeyProvider = StateProvider<(int surah, int ayah)?>((ref) => null);

/// Floating player position offset
final floatingPlayerOffsetProvider = StateProvider<Offset>((ref) => const Offset(20, 100));

/// Floating player visibility
final floatingPlayerVisibleProvider = StateProvider<bool>((ref) => false);

/// Playback range configuration
final playbackRangeConfigProvider = StateProvider<PlaybackRangeConfig>((ref) {
  return const PlaybackRangeConfig(startSurah: 1, startAyah: 1);
});

/// Page Ayahs Provider for any page 1..604
final mushafPageAyahsProvider =
    FutureProvider.family<List<Ayah>, int>((ref, pageNumber) async {
  final db = ref.watch(appDatabaseProvider);
  final clampedPage = pageNumber.clamp(1, 604);

  final rows = await (db.select(db.ayahs)
        ..where((t) => t.pageNumber.equals(clampedPage))
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .get();

  return rows
      .map((r) => Ayah(
            id: r.id,
            surahNumber: r.surahNumber,
            ayahNumber: r.ayahNumber,
            textUthmani: r.textUthmani,
            textSimple: r.textSimple,
            textEnglish: r.textEnglish,
            pageNumber: r.pageNumber,
            juzNumber: r.juzNumber,
            hizbNumber: r.hizbNumber,
            rubNumber: r.rubNumber,
            sajdah: r.sajdah,
          ))
      .toList();
});
