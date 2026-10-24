import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/audio/audio_download_providers.dart';
import '../../domain/entities/reciter.dart';
import '../providers/audio_player_notifier.dart';

class SurahDownloadButton extends ConsumerWidget {
  final int surahNumber;
  final String surahName;
  final Reciter? reciter;

  const SurahDownloadButton({
    super.key,
    required this.surahNumber,
    required this.surahName,
    this.reciter,
  });

  void _confirmDelete(BuildContext context, WidgetRef ref, Reciter reciter) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف التلاوة المحفوظة'),
        content: Text('هل تريد حذف الملف الصوتي لسورة $surahName من جهازك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final service = ref.read(audioDownloadServiceProvider);
              await service.deleteSurahAudio(reciter.id, surahNumber);
              ref.read(downloadedSurahsProvider.notifier).markDeleted(reciter.id, surahNumber);
              ref.invalidate(storageUsageProvider);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم حذف التلاوة الصوتية لسورة $surahName'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final activeReciter = reciter ?? ref.watch(audioPlayerProvider).currentReciter;
    final downloadedSet = ref.watch(downloadedSurahsProvider);
    final key = '${activeReciter.id}_$surahNumber';
    final isDownloaded = downloadedSet.contains(key);

    final progressMap = ref.watch(downloadProgressNotifierProvider);
    final progress = progressMap[key];
    final isDownloading = progress != null && progress >= 0.0 && progress < 1.0;

    if (isDownloading) {
      return SizedBox(
        width: 38,
        height: 38,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: progress > 0 ? progress : null,
              strokeWidth: 3,
              color: theme.goldAccent,
              backgroundColor: theme.borderColor,
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: theme.goldAccent,
              ),
            ),
          ],
        ),
      );
    }

    if (isDownloaded) {
      return IconButton(
        icon: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 26),
        tooltip: 'تلاوة مُحمَّلة (انقر للحذف)',
        onPressed: () => _confirmDelete(context, ref, activeReciter),
      );
    }

    return IconButton(
      icon: Icon(Icons.download_for_offline_rounded, color: theme.goldAccent, size: 26),
      tooltip: 'تحميل التلاوة للاستماع بدون إنترنت',
      onPressed: () async {
        final s = surahNumber.toString().padLeft(3, '0');
        final downloadUrl = '${activeReciter.fullSurahBaseUrl}$s.mp3';

        final success = await ref
            .read(downloadProgressNotifierProvider.notifier)
            .startDownload(
              reciterId: activeReciter.id,
              surahNumber: surahNumber,
              url: downloadUrl,
            );

        if (success) {
          ref.read(downloadedSurahsProvider.notifier).markDownloaded(activeReciter.id, surahNumber);
        }
        ref.invalidate(storageUsageProvider);

        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم اكتمال تحميل تلاوة سورة $surahName بنجاح 🎉'),
                duration: const Duration(seconds: 2),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تعذر تحميل التلاوة. يرجى التحقق من الاتصال بالإنترنت'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      },
    );
  }
}
