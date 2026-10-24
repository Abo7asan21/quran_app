import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../utils/arabic_search_normalizer.dart';
import 'tables/surahs_table.dart';
import 'tables/ayahs_table.dart';

part 'app_database.g.dart';

class VerseSearchResult {
  final int surahNumber;
  final String surahNameArabic;
  final int ayahNumber;
  final String textUthmani;
  final String textSimple;
  final int pageNumber;
  final int juzNumber;

  const VerseSearchResult({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.ayahNumber,
    required this.textUthmani,
    required this.textSimple,
    required this.pageNumber,
    required this.juzNumber,
  });
}

@DriftDatabase(tables: [Surahs, Ayahs])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => await m.createAll(),
        onUpgrade: (m, from, to) async {
          await m.createAll();
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'content_db');
  }

  /// Searches all 6,236 Quranic verses against normalized input query
  Future<List<VerseSearchResult>> searchVerses(String rawQuery, {int limit = 100}) async {
    final cleanQuery = ArabicSearchNormalizer.normalize(rawQuery);
    if (cleanQuery.length < 2) return [];

    final queryRows = await customSelect(
      '''
      SELECT 
        a.surah_number, 
        s.name_arabic, 
        a.ayah_number, 
        a.text_uthmani, 
        a.text_simple, 
        a.page_number, 
        a.juz_number
      FROM ayahs a
      JOIN surahs s ON a.surah_number = s.number
      WHERE a.text_simple LIKE ? OR a.text_uthmani LIKE ? OR a.text_simple LIKE ?
      LIMIT ?
      ''',
      variables: [
        Variable.withString('%$rawQuery%'),
        Variable.withString('%$rawQuery%'),
        Variable.withString('%$cleanQuery%'),
        Variable.withInt(limit * 3),
      ],
    ).get();

    final List<VerseSearchResult> results = [];
    final Set<String> seenKeys = {};

    for (final row in queryRows) {
      final surahNum = row.read<int>('surah_number');
      final ayahNum = row.read<int>('ayah_number');
      final key = '$surahNum:$ayahNum';
      if (seenKeys.contains(key)) continue;

      final textSimple = row.read<String>('text_simple');
      final normalizedSimple = ArabicSearchNormalizer.normalize(textSimple);

      if (normalizedSimple.contains(cleanQuery) || textSimple.contains(rawQuery)) {
        seenKeys.add(key);
        results.add(VerseSearchResult(
          surahNumber: surahNum,
          surahNameArabic: row.read<String>('name_arabic'),
          ayahNumber: ayahNum,
          textUthmani: row.read<String>('text_uthmani'),
          textSimple: textSimple,
          pageNumber: row.read<int>('page_number'),
          juzNumber: row.read<int>('juz_number'),
        ));
      }

      if (results.length >= limit) break;
    }

    // Fallback: If SQL LIKE missed due to alef/hamza variation, scan ayahs table in memory
    if (results.length < limit && cleanQuery.length >= 2) {
      final allAyahs = await customSelect(
        '''
        SELECT 
          a.surah_number, 
          s.name_arabic, 
          a.ayah_number, 
          a.text_uthmani, 
          a.text_simple, 
          a.page_number, 
          a.juz_number
        FROM ayahs a
        JOIN surahs s ON a.surah_number = s.number
        ''',
      ).get();

      for (final row in allAyahs) {
        final surahNum = row.read<int>('surah_number');
        final ayahNum = row.read<int>('ayah_number');
        final key = '$surahNum:$ayahNum';
        if (seenKeys.contains(key)) continue;

        final textSimple = row.read<String>('text_simple');
        final normalizedSimple = ArabicSearchNormalizer.normalize(textSimple);

        if (normalizedSimple.contains(cleanQuery)) {
          seenKeys.add(key);
          results.add(VerseSearchResult(
            surahNumber: surahNum,
            surahNameArabic: row.read<String>('name_arabic'),
            ayahNumber: ayahNum,
            textUthmani: row.read<String>('text_uthmani'),
            textSimple: textSimple,
            pageNumber: row.read<int>('page_number'),
            juzNumber: row.read<int>('juz_number'),
          ));
        }

        if (results.length >= limit) break;
      }
    }

    return results;
  }
}

