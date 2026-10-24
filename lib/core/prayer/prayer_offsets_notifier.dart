import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'prayer_time_item.dart';

class PrayerOffsetsNotifier extends StateNotifier<Map<PrayerType, int>> {
  PrayerOffsetsNotifier() : super(_defaultOffsets) {
    _loadOffsets();
  }

  static Map<PrayerType, int> get _defaultOffsets => {
        for (final type in PrayerType.values) type: 0,
      };

  static String _key(PrayerType type) => 'prayer_offset_${type.name}';

  Future<void> _loadOffsets() async {
    final prefs = await SharedPreferences.getInstance();
    final loaded = <PrayerType, int>{};
    for (final type in PrayerType.values) {
      loaded[type] = prefs.getInt(_key(type)) ?? 0;
    }
    state = loaded;
  }

  Future<void> setOffset(PrayerType type, int offsetInMinutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(type), offsetInMinutes);
    state = {
      ...state,
      type: offsetInMinutes,
    };
  }

  Future<void> resetOffsets() async {
    final prefs = await SharedPreferences.getInstance();
    for (final type in PrayerType.values) {
      await prefs.remove(_key(type));
    }
    state = _defaultOffsets;
  }
}

final prayerOffsetsProvider =
    StateNotifierProvider<PrayerOffsetsNotifier, Map<PrayerType, int>>((ref) {
  return PrayerOffsetsNotifier();
});
