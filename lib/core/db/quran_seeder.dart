import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'app_database.dart';

class QuranSeeder {
  static const int totalAyahCount = 6236;

  /// Ensures both Surahs metadata and all 6,236 Ayahs are fully seeded into content.db
  static Future<void> ensureSeeded(AppDatabase db) async {
    await seedSurahsIfNeeded(db);
    await seedAyahsIfNeeded(db);
  }

  /// Seeds the 114 Surahs metadata if empty
  static Future<void> seedSurahsIfNeeded(AppDatabase db) async {
    try {
      final surahCount = await db.select(db.surahs).get().then((l) => l.length);
      if (surahCount < 114) {
        final jsonString = await rootBundle.loadString('assets/data/surahs.json');
        final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

        final companions = jsonList.map((item) {
          final map = item as Map<String, dynamic>;
          return SurahsCompanion.insert(
            number: map['number'] as int,
            nameArabic: map['nameArabic'] as String,
            nameEnglish: map['nameEnglish'] as String,
            nameTranslation: map['nameTranslation'] as String,
            revelationType: map['revelationType'] as String,
            ayahCount: map['ayahCount'] as int,
            pageNumber: map['pageNumber'] as int,
          );
        }).toList();

        await db.batch((batch) {
          batch.insertAll(db.surahs, companions, mode: InsertMode.insertOrReplace);
        });
      }
    } catch (e, st) {
      debugPrint('Error seeding Surahs metadata: $e\n$st');
    }
  }

  /// Seeds all 6,236 canonical Tanzil Uthmani verses into Drift SQLite table
  static Future<void> seedAyahsIfNeeded(AppDatabase db) async {
    try {
      final currentCount = await db.select(db.ayahs).get().then((l) => l.length);

      if (currentCount != totalAyahCount) {
        debugPrint('Seeding full Quran dataset ($totalAyahCount verses)...');
        
        // Clear incomplete or stale data
        await db.delete(db.ayahs).go();

        final jsonString = await rootBundle.loadString('assets/data/quran_text.json');
        final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;

        final companions = jsonList.map((item) {
          final map = item as Map<String, dynamic>;
          return AyahsCompanion.insert(
            surahNumber: map['surahNumber'] as int,
            ayahNumber: map['ayahNumber'] as int,
            textUthmani: map['textUthmani'] as String,
            textSimple: map['textSimple'] as String,
            textEnglish: Value(map['textEnglish'] as String?),
            pageNumber: map['pageNumber'] as int,
            juzNumber: map['juzNumber'] as int,
            hizbNumber: Value(map['hizbNumber'] as int? ?? 1),
            rubNumber: Value(map['rubNumber'] as int? ?? 1),
            sajdah: Value(map['sajdah'] as bool? ?? false),
          );
        }).toList();

        // Fast single transaction batch insertion
        await db.batch((batch) {
          batch.insertAll(db.ayahs, companions, mode: InsertMode.insertOrReplace);
        });

        final verifyCount = await getAyahCount(db);
        debugPrint('Quran seeding complete. Total ayahs verified: $verifyCount');
      }
    } catch (e, st) {
      debugPrint('Error seeding Quran Ayahs: $e\n$st');
    }
  }

  /// Diagnostic verification check: SELECT count(*) FROM ayahs;
  static Future<int> getAyahCount(AppDatabase db) async {
    try {
      final result = await db.select(db.ayahs).get();
      return result.length;
    } catch (_) {
      return 0;
    }
  }
}
