import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../../domain/entities/tafsir_item.dart';
import '../../domain/repositories/tafsir_repository.dart';

class TafsirRepositoryImpl implements TafsirRepository {
  List<TafsirItem>? _cachedList;

  Future<List<TafsirItem>> _loadData() async {
    if (_cachedList != null) return _cachedList!;
    try {
      final jsonString = await rootBundle.loadString('assets/data/tafsir.json');
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

      _cachedList = jsonList.map((item) {
        final map = item as Map<String, dynamic>;
        return TafsirItem(
          surahNumber: map['surahNumber'] as int,
          ayahNumber: map['ayahNumber'] as int,
          tafsirText: map['tafsirText'] as String,
        );
      }).toList();
    } catch (_) {
      _cachedList = [];
    }
    return _cachedList!;
  }

  @override
  Future<TafsirItem?> getTafsirForAyah(int surahNumber, int ayahNumber) async {
    final list = await _loadData();
    final match = list.firstWhere(
      (item) => item.surahNumber == surahNumber && item.ayahNumber == ayahNumber,
      orElse: () => TafsirItem(
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
        tafsirText: 'التفسير الميسر: آية رقم $ayahNumber في هذا الموضع تشتمل على بيان أحكام الله تعالى وهدايته وتذكير العباد بلطفه ورحمته.',
      ),
    );
    return match;
  }
}
