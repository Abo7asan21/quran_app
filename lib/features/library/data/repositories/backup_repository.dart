import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../presentation/providers/bookmark_providers.dart';
import '../../../memorize/presentation/providers/memorization_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';

class BackupRepository {
  Future<String> exportBackupData(WidgetRef ref) async {
    final bookmarksAsync = ref.read(bookmarksStreamProvider);
    final bookmarks = bookmarksAsync.when(
      data: (list) => list
          .map((b) => {
                'surahNumber': b.surahNumber,
                'ayahNumber': b.ayahNumber,
                'createdAt': b.createdAt.toIso8601String(),
              })
          .toList(),
      loading: () => <Map<String, dynamic>>[],
      error: (_, __) => <Map<String, dynamic>>[],
    );

    final memorizedSet = await ref.read(memorizationRepositoryProvider).getMemorizedSurahs();
    final khatmaGoal = ref.read(khatmaProvider);

    final data = {
      'app': 'Mishkat',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'bookmarks': bookmarks,
      'memorizedSurahs': memorizedSet.toList(),
      'khatma': {
        'completedPages': khatmaGoal.completedPages,
        'targetDays': khatmaGoal.targetDays,
      },
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<bool> importBackupData(WidgetRef ref, String jsonString) async {
    try {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // 1. Restore Bookmarks
      if (decoded.containsKey('bookmarks') && decoded['bookmarks'] is List) {
        final bookmarkRepo = ref.read(bookmarkRepositoryProvider);
        final list = decoded['bookmarks'] as List;
        for (final item in list) {
          if (item is Map && item.containsKey('surahNumber') && item.containsKey('ayahNumber')) {
            final s = item['surahNumber'] as int;
            final a = item['ayahNumber'] as int;
            await bookmarkRepo.toggleBookmark(s, a);
          }
        }
      }

      // 2. Restore Memorized Surahs
      if (decoded.containsKey('memorizedSurahs') && decoded['memorizedSurahs'] is List) {
        final prefs = await SharedPreferences.getInstance();
        final list = (decoded['memorizedSurahs'] as List).map((e) => e.toString()).toList();
        await prefs.setStringList('memorized_surahs_set', list);
        // Refresh provider
        ref.invalidate(memorizedSurahsProvider);
      }

      // 3. Restore Khatma
      if (decoded.containsKey('khatma') && decoded['khatma'] is Map) {
        final k = decoded['khatma'] as Map;
        final targetDays = k['targetDays'] as int? ?? 30;
        ref.read(khatmaProvider.notifier).updateTargetDays(targetDays);
      }

      return true;
    } catch (_) {
      return false;
    }
  }
}

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return BackupRepository();
});
