import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../../tafsir/presentation/screens/tafseer_detail_sheet.dart';
import '../providers/mushaf_providers.dart';
import 'ayah_note_editor_sheet.dart';

/// Floating 3x3 Dark Action Popover for interactive Mushaf Ayahs
class AyahActionPopover extends ConsumerWidget {
  final Ayah ayah;
  final String surahName;
  final List<Ayah>? pageAyahs;

  const AyahActionPopover({
    super.key,
    required this.ayah,
    required this.surahName,
    this.pageAyahs,
  });

  /// Static helper to show the popover directly
  static Future<void> show(
    BuildContext context, {
    required Ayah ayah,
    required String surahName,
    List<Ayah>? pageAyahs,
    VoidCallback? onDismissed,
  }) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black45,
      barrierDismissible: true,
      builder: (ctx) => AyahActionPopover(
        ayah: ayah,
        surahName: surahName,
        pageAyahs: pageAyahs,
      ),
    );
    onDismissed?.call();
  }

  void _handleAudioPlay(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    ref.read(audioPlayerProvider.notifier).playAyah(
          surahNumber: ayah.surahNumber,
          surahName: surahName,
          ayahNumber: ayah.ayahNumber,
          totalAyahs: 286,
        );
    ref.read(floatingPlayerVisibleProvider.notifier).state = true;
  }

  void _handleAudioTafseer(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    // Play ayah recitation via unified player & show confirmation
    ref.read(audioPlayerProvider.notifier).playAyah(
          surahNumber: ayah.surahNumber,
          surahName: surahName,
          ayahNumber: ayah.ayahNumber,
          totalAyahs: 286,
        );
    ref.read(floatingPlayerVisibleProvider.notifier).state = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('بدء الاستماع للآية (${ayah.ayahNumber}) من سورة $surahName'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleTafseerDetail(BuildContext context) {
    Navigator.of(context).pop();
    TafseerDetailSheet.show(
      context,
      ayah: ayah,
      surahName: surahName,
      pageAyahs: pageAyahs,
    );
  }

  Future<void> _handleBookmark(BuildContext context, WidgetRef ref, bool isBookmarked) async {
    final repo = ref.read(bookmarkRepositoryProvider);
    await repo.toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBookmarked
                ? 'تمت إزالة الفاصلة من الآية ${ayah.ayahNumber}'
                : 'تم حفظ الآية ${ayah.ayahNumber} في الفواصل',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _handleNote(BuildContext context) {
    Navigator.of(context).pop();
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AyahNoteEditorSheet(
        ayah: ayah,
        surahName: surahName,
      ),
    );
  }

  void _handleCopy(BuildContext context) {
    Navigator.of(context).pop();
    final formatted = '${ayah.textUthmani} [سورة $surahName: ${ayah.ayahNumber}]';
    Clipboard.setData(ClipboardData(text: formatted));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ الآية مع التوثيق إلى الحافظة'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _handleShare(BuildContext context) {
    Navigator.of(context).pop();
    final formatted = '﴿ ${ayah.textUthmani} ﴾\n[سورة $surahName - الآية ${ayah.ayahNumber}]';
    Share.share(formatted, subject: 'آية من سورة $surahName');
  }

  void _handleAyahImage(BuildContext context) {
    Navigator.of(context).pop();
    _showAyahImageDialog(context);
  }

  void _handleAyahDetails(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    _showAyahDetailsSheet(context, ref);
  }

  void _showAyahDetailsSheet(BuildContext context, WidgetRef ref) {
    final surahAsync = ref.read(singleSurahProvider(ayah.surahNumber));
    final revelationType = surahAsync.when(
      data: (s) => s?.revelationTypeArabic ?? 'مكية',
      loading: () => 'مكية',
      error: (_, __) => 'مكية',
    );

    showAdaptiveModal(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFFD4AF37), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'بيانات الآية (${ayah.ayahNumberArabic}) — سورة $surahName',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildMetadataTile('مكان النزول:', revelationType),
                _buildMetadataTile('رقم الآية:', '${ayah.ayahNumber} (بالرسم العثماني: ${ayah.ayahNumberArabic})'),
                _buildMetadataTile('الجزء:', 'الجزء ${ayah.juzNumber}'),
                _buildMetadataTile('الحزب والربع:', 'الحزب ${ayah.hizbNumber} — الربع ${ayah.rubNumber}'),
                _buildMetadataTile('الصفحة في المصحف:', 'صفحة ${ayah.pageNumber}'),
                _buildMetadataTile('حكم السجدة:', ayah.sajdah ? 'سجدة واجبة/مستحبة' : 'لا يوجد سجدة في هذه الآية'),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetadataTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13.5, color: Colors.white70),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showAyahImageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1C1E),
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.6),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.7),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'بطاقة الآية',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 20),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Card preview
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 22.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101416),
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        ayah.textUthmani,
                        textAlign: TextAlign.center,
                        style: AppTypography.quranVerseStyle(
                          fontSize: 22.0,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '— سورة $surahName [الآية: ${ayah.ayahNumber}] —',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFFD4AF37),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        final text = '﴿ ${ayah.textUthmani} ﴾\n[سورة $surahName: ${ayah.ayahNumber}]';
                        Clipboard.setData(ClipboardData(text: text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ نص البطاقة')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 16, color: Color(0xFFD4AF37)),
                      label: const Text('نسخ النص', style: TextStyle(color: Color(0xFFD4AF37))),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        final text = '﴿ ${ayah.textUthmani} ﴾\n[سورة $surahName: ${ayah.ayahNumber}]';
                        Share.share(text, subject: 'بطاقة آية من سورة $surahName');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: const Text('مشاركة البطاقة', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final isBookmarked = ref.watch(isBookmarkedProvider((ayah.surahNumber, ayah.ayahNumber)));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF212121), // Charcoal dark slate
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: const Color(0xFF383838),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.65),
                        blurRadius: 26,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header Row
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF37).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    'آية ${ayah.ayahNumberArabic}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD4AF37),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'سورة $surahName',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              borderRadius: BorderRadius.circular(16),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Icon(Icons.close_rounded, size: 20, color: Colors.white54),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Divider(color: Colors.white12, height: 1.0),

                      // 3x3 Grid Layout
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
                        child: Column(
                          children: [
                            // Row 1
                            Row(
                              children: [
                                _buildActionItem(
                                  icon: Icons.play_arrow_rounded,
                                  title: 'الاستماع',
                                  iconColor: theme.goldAccent,
                                  onTap: () => _handleAudioPlay(context, ref),
                                ),
                                _buildActionItem(
                                  icon: Icons.headphones_rounded,
                                  title: 'التفسير الصوتي',
                                  iconColor: theme.goldAccent,
                                  onTap: () => _handleAudioTafseer(context, ref),
                                ),
                                _buildActionItem(
                                  icon: Icons.menu_book_rounded,
                                  title: 'التفسير والإعراب',
                                  iconColor: theme.goldAccent,
                                  onTap: () => _handleTafseerDetail(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Row 2
                            Row(
                              children: [
                                _buildActionItem(
                                  icon: isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                                  iconColor: isBookmarked ? const Color(0xFFFFD700) : Colors.white,
                                  title: 'حفظ علامة',
                                  onTap: () => _handleBookmark(context, ref, isBookmarked),
                                ),
                                _buildActionItem(
                                  icon: Icons.edit_note_rounded,
                                  title: 'ملاحظة',
                                  iconColor: Colors.white,
                                  onTap: () => _handleNote(context),
                                ),
                                _buildActionItem(
                                  icon: Icons.copy_rounded,
                                  title: 'نسخ',
                                  iconColor: Colors.white,
                                  onTap: () => _handleCopy(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Row 3
                            Row(
                              children: [
                                _buildActionItem(
                                  icon: Icons.share_rounded,
                                  title: 'مشاركة',
                                  iconColor: Colors.white,
                                  onTap: () => _handleShare(context),
                                ),
                                _buildActionItem(
                                  icon: Icons.image_outlined,
                                  title: 'صورة الآية',
                                  iconColor: Colors.white,
                                  onTap: () => _handleAyahImage(context),
                                ),
                                _buildActionItem(
                                  icon: Icons.info_outline_rounded,
                                  title: 'تفاصيل الآية',
                                  iconColor: Colors.white,
                                  onTap: () => _handleAyahDetails(context, ref),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C2C2C),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
