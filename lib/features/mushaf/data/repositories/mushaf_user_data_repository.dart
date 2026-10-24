import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/ayah_note_model.dart';
import '../../domain/models/mushaf_reading_mode.dart';
import '../../domain/models/mushaf_reading_settings.dart';

class AudioPreset {
  final String name;
  final String reciterId;
  final int ayahRepeatCount;
  final int rangeRepeatCount;
  final double speed;
  final int pauseSeconds;

  const AudioPreset({
    required this.name,
    required this.reciterId,
    required this.ayahRepeatCount,
    required this.rangeRepeatCount,
    required this.speed,
    required this.pauseSeconds,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'reciterId': reciterId,
        'ayahRepeatCount': ayahRepeatCount,
        'rangeRepeatCount': rangeRepeatCount,
        'speed': speed,
        'pauseSeconds': pauseSeconds,
      };

  factory AudioPreset.fromJson(Map<String, dynamic> json) => AudioPreset(
        name: json['name'] as String,
        reciterId: json['reciterId'] as String,
        ayahRepeatCount: json['ayahRepeatCount'] as int? ?? 1,
        rangeRepeatCount: json['rangeRepeatCount'] as int? ?? 1,
        speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
        pauseSeconds: json['pauseSeconds'] as int? ?? 0,
      );
}

class MushafUserDataRepository {
  static const _kSettingsKey = 'mushaf_reading_settings_v2';
  static const _kNotesKey = 'mushaf_user_notes_v2';
  static const _kFavoritesKey = 'mushaf_favorite_surahs_v2';
  static const _kPresetsKey = 'mushaf_audio_presets_v2';

  // --- Reading Settings & Stopped Here ---
  Future<MushafReadingSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kSettingsKey);
    if (jsonStr == null) return const MushafReadingSettings();

    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      final modeIndex = map['readingMode'] as int? ?? 0;
      return MushafReadingSettings(
        readingMode: MushafReadingMode.values[modeIndex.clamp(0, MushafReadingMode.values.length - 1)],
        isContinuousText: map['isContinuousText'] as bool? ?? true,
        fontSize: (map['fontSize'] as num?)?.toDouble() ?? 28.0,
        showTranslation: map['showTranslation'] as bool? ?? false,
        isTwoPageDisplay: map['isTwoPageDisplay'] as bool? ?? false,
        keepScreenAwake: map['keepScreenAwake'] as bool? ?? true,
        isFocusMode: map['isFocusMode'] as bool? ?? false,
        lastReadPage: map['lastReadPage'] as int? ?? 1,
        lastReadSurah: map['lastReadSurah'] as int? ?? 1,
        lastReadAyah: map['lastReadAyah'] as int? ?? 1,
        stoppedHereSurah: map['stoppedHereSurah'] as int?,
        stoppedHereAyah: map['stoppedHereAyah'] as int?,
        stoppedHerePage: map['stoppedHerePage'] as int?,
      );
    } catch (_) {
      return const MushafReadingSettings();
    }
  }

  Future<bool> saveSettings(MushafReadingSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = {
        'readingMode': settings.readingMode.index,
        'isContinuousText': settings.isContinuousText,
        'fontSize': settings.fontSize,
        'showTranslation': settings.showTranslation,
        'isTwoPageDisplay': settings.isTwoPageDisplay,
        'keepScreenAwake': settings.keepScreenAwake,
        'isFocusMode': settings.isFocusMode,
        'lastReadPage': settings.lastReadPage,
        'lastReadSurah': settings.lastReadSurah,
        'lastReadAyah': settings.lastReadAyah,
        'stoppedHereSurah': settings.stoppedHereSurah,
        'stoppedHereAyah': settings.stoppedHereAyah,
        'stoppedHerePage': settings.stoppedHerePage,
      };
      return await prefs.setString(_kSettingsKey, jsonEncode(map));
    } catch (_) {
      return false;
    }
  }

  // --- Ayah Notes ---
  Future<List<AyahNoteModel>> loadAllNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kNotesKey);
    if (jsonStr == null) return [];

    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list.map((e) => AyahNoteModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<AyahNoteModel?> getNoteForAyah(int surahNumber, int ayahNumber) async {
    final notes = await loadAllNotes();
    try {
      return notes.firstWhere((n) => n.surahNumber == surahNumber && n.ayahNumber == ayahNumber);
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveNote({
    required int surahNumber,
    required int ayahNumber,
    required String text,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notes = await loadAllNotes();
      final index = notes.indexWhere((n) => n.surahNumber == surahNumber && n.ayahNumber == ayahNumber);

      final now = DateTime.now();
      if (index >= 0) {
        notes[index] = notes[index].copyWith(noteText: text, updatedAt: now);
      } else {
        notes.add(AyahNoteModel(
          id: '${surahNumber}_${ayahNumber}_${now.millisecondsSinceEpoch}',
          surahNumber: surahNumber,
          ayahNumber: ayahNumber,
          noteText: text,
          createdAt: now,
          updatedAt: now,
        ));
      }

      final encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
      return await prefs.setString(_kNotesKey, encoded);
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteNote(int surahNumber, int ayahNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notes = await loadAllNotes();
      notes.removeWhere((n) => n.surahNumber == surahNumber && n.ayahNumber == ayahNumber);
      final encoded = jsonEncode(notes.map((n) => n.toJson()).toList());
      return await prefs.setString(_kNotesKey, encoded);
    } catch (_) {
      return false;
    }
  }

  // --- Surah Favorites ---
  Future<Set<int>> loadFavoriteSurahs() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kFavoritesKey);
    if (list == null) return {};
    return list.map((s) => int.tryParse(s)).whereType<int>().toSet();
  }

  Future<bool> toggleFavoriteSurah(int surahNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final set = await loadFavoriteSurahs();
      if (set.contains(surahNumber)) {
        set.remove(surahNumber);
      } else {
        set.add(surahNumber);
      }
      return await prefs.setStringList(_kFavoritesKey, set.map((i) => i.toString()).toList());
    } catch (_) {
      return false;
    }
  }

  // --- Audio Presets ---
  Future<List<AudioPreset>> loadPresets() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kPresetsKey);
    if (jsonStr == null) return [];
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list.map((e) => AudioPreset.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> savePreset(AudioPreset preset) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = await loadPresets();
      final index = list.indexWhere((p) => p.name == preset.name);
      if (index >= 0) {
        list[index] = preset;
      } else {
        list.add(preset);
      }
      return await prefs.setString(_kPresetsKey, jsonEncode(list.map((p) => p.toJson()).toList()));
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePreset(String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = await loadPresets();
      list.removeWhere((p) => p.name == name);
      return await prefs.setString(_kPresetsKey, jsonEncode(list.map((p) => p.toJson()).toList()));
    } catch (_) {
      return false;
    }
  }
}
