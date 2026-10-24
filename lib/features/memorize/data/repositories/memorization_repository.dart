import 'package:shared_preferences/shared_preferences.dart';

class MemorizationRepository {
  static const String _key = 'memorized_surahs_set';

  Future<Set<int>> getMemorizedSurahs() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    return list.map((e) => int.parse(e)).toSet();
  }

  Future<bool> isMemorized(int surahNumber) async {
    final set = await getMemorizedSurahs();
    return set.contains(surahNumber);
  }

  Future<Set<int>> toggleMemorized(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final set = await getMemorizedSurahs();

    if (set.contains(surahNumber)) {
      set.remove(surahNumber);
    } else {
      set.add(surahNumber);
    }

    await prefs.setStringList(_key, set.map((e) => e.toString()).toList());
    return set;
  }
}
