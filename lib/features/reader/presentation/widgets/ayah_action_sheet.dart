import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../tafsir/presentation/widgets/tafsir_sheet.dart';
import '../../domain/entities/ayah.dart';

class AyahActionSheet extends ConsumerWidget {
  final Ayah ayah;
  final String surahName;

  const AyahActionSheet({
    super.key,
    required this.ayah,
    required this.surahName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final isBookmarked = ref.watch(isBookmarkedProvider((ayah.surahNumber, ayah.ayahNumber)));

    final isTablet = context.isTablet;
    final borderRadius = isTablet
        ? BorderRadius.circular(24.0)
        : const BorderRadius.vertical(top: Radius.circular(24.0));

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: borderRadius,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 40.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: theme.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            ),
            const SizedBox(height: 16.0),

            // Sheet Header
            Center(
              child: Text(
                'سورة $surahName — آية ${ayah.ayahNumber}',
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 16.0),
            const Divider(),

            // 0. Audio Playback Action
            ListTile(
              leading: Icon(Icons.play_circle_fill_rounded, color: theme.goldAccent),
              title: Text(
                'استماع لهذه الآية',
                style: TextStyle(color: theme.textPrimary, fontSize: 15.0),
              ),
              onTap: () {
                Navigator.pop(context);
                ref.read(audioPlayerProvider.notifier).playAyah(
                      surahNumber: ayah.surahNumber,
                      surahName: surahName,
                      ayahNumber: ayah.ayahNumber,
                      totalAyahs: 114,
                    );
              },
            ),

            // 1. Tafsir Action
            ListTile(
              leading: Icon(Icons.menu_book_rounded, color: theme.goldAccent),
              title: Text(
                'تفسير الآية',
                style: TextStyle(color: theme.textPrimary, fontSize: 15.0),
              ),
              onTap: () {
                Navigator.pop(context);
                showAdaptiveModal(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => TafsirSheet(
                    ayah: ayah,
                    surahName: surahName,
                  ),
                );
              },
            ),

            // 2. Copy Action
            ListTile(
              leading: Icon(Icons.copy_rounded, color: theme.goldAccent),
              title: Text(
                'نسخ الآية مع التوثيق',
                style: TextStyle(color: theme.textPrimary, fontSize: 15.0),
              ),
              onTap: () {
                Navigator.pop(context);
                final formattedText = '${ayah.textUthmani} [$surahName: ${ayah.ayahNumber}]';
                Clipboard.setData(ClipboardData(text: formattedText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم نسخ الآية إلى الحافظة'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),

            // 3. Bookmark Toggle Action
            ListTile(
              leading: Icon(
                isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: theme.goldAccent,
              ),
              title: Text(
                isBookmarked ? 'إزالة من الفواصل' : 'إضافة إلى الفواصل',
                style: TextStyle(color: theme.textPrimary, fontSize: 15.0),
              ),
              onTap: () async {
                Navigator.pop(context);
                final repo = ref.read(bookmarkRepositoryProvider);
                await repo.toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBookmarked ? 'تمت إزالة الفاصلة' : 'تم حفظ الآية في الفواصل',
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),

            // 4. Share Action
            ListTile(
              leading: Icon(Icons.share_rounded, color: theme.goldAccent),
              title: Text(
                'مشاركة الآية',
                style: TextStyle(color: theme.textPrimary, fontSize: 15.0),
              ),
              onTap: () async {
                Navigator.pop(context);
                final shareContent = '${ayah.textUthmani}\n\n[$surahName: ${ayah.ayahNumber}]';
                try {
                  await Share.share(shareContent, subject: 'آية من سورة $surahName');
                } catch (_) {
                  Clipboard.setData(ClipboardData(text: shareContent));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم نسخ الآية للمشاركة'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                }
              },
            ),

            const SizedBox(height: 8.0),
          ],
        ),
      ),
    );
  }
}
