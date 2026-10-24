import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../providers/mushaf_providers.dart';
import 'ayah_ornament_widget.dart';

class AyahContextMenuSheet extends ConsumerStatefulWidget {
  final Ayah ayah;
  final String surahName;
  final List<Ayah>? pageAyahs;
  final VoidCallback onOpenTafsir;
  final VoidCallback onOpenNotes;
  final VoidCallback onOpenRangePlayback;

  const AyahContextMenuSheet({
    super.key,
    required this.ayah,
    required this.surahName,
    this.pageAyahs,
    required this.onOpenTafsir,
    required this.onOpenNotes,
    required this.onOpenRangePlayback,
  });

  @override
  ConsumerState<AyahContextMenuSheet> createState() => _AyahContextMenuSheetState();
}

class _AyahContextMenuSheetState extends ConsumerState<AyahContextMenuSheet> {
  late Ayah _currentAyah;

  @override
  void initState() {
    super.initState();
    _currentAyah = widget.ayah;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final ayah = _currentAyah;
    final surahName = widget.surahName;
    final isBookmarked = ref.watch(isBookmarkedProvider((ayah.surahNumber, ayah.ayahNumber)));
    final surahAsync = ref.watch(singleSurahProvider(ayah.surahNumber));

    final revelationType = surahAsync.when(
      data: (s) => s?.revelationTypeArabic ?? 'مكية',
      loading: () => 'مكية',
      error: (_, __) => 'مكية',
    );

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(26.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.88), // Liquid Glass dark background
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26.0)),
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle pill
                  Center(
                    child: Container(
                      width: 44.0,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14.0),

                  // Header with Ayah ornament & Surah/Ayah title
                  Row(
                    children: [
                      AyahOrnamentWidget(
                        ayahNumber: ayah.ayahNumber,
                        size: 38.0,
                        numberColor: theme.goldAccent,
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'سورة $surahName — آية ${ayah.ayahNumber}',
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'الجزء ${ayah.juzNumber}  •  الحزب ${ayah.hizbNumber}  •  صفحة ${ayah.pageNumber}  •  $revelationType${ayah.sajdah ? "  •  سجدة واجبة" : ""}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: theme.goldAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Ayah Selector Chips if multiple ayahs are available on the page
                  if (widget.pageAyahs != null && widget.pageAyahs!.length > 1) ...[
                    const SizedBox(height: 10.0),
                    SizedBox(
                      height: 34.0,
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.pageAyahs!.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 6.0),
                          itemBuilder: (context, idx) {
                            final item = widget.pageAyahs![idx];
                            final isSel = item.ayahNumber == _currentAyah.ayahNumber &&
                                item.surahNumber == _currentAyah.surahNumber;
                            return ChoiceChip(
                              label: Text(
                                'آية ${item.ayahNumber}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                  color: isSel ? Colors.black : Colors.white70,
                                ),
                              ),
                              selected: isSel,
                              selectedColor: theme.goldAccent,
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              showCheckmark: false,
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) {
                                setState(() {
                                  _currentAyah = item;
                                });
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12.0),
                  // Ayah Text Preview Card
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Text(
                      ayah.textUthmani,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uthmaniStyle(
                        fontSize: 18.0,
                        color: Colors.white,
                        height: 2.0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16.0),

                  // Quick Action Buttons Grid (Glass Pills)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildQuickAction(
                        icon: Icons.play_circle_fill_rounded,
                        label: 'استماع للآية',
                        color: theme.goldAccent,
                        onTap: () {
                          Navigator.pop(context);
                          ref.read(audioPlayerProvider.notifier).playAyah(
                                surahNumber: ayah.surahNumber,
                                surahName: surahName,
                                ayahNumber: ayah.ayahNumber,
                                totalAyahs: 286,
                              );
                          ref.read(floatingPlayerVisibleProvider.notifier).state = true;
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.playlist_play_rounded,
                        label: 'تلاوة بنطاق',
                        color: theme.goldAccent,
                        onTap: () {
                          Navigator.pop(context);
                          widget.onOpenRangePlayback();
                        },
                      ),
                      _buildQuickAction(
                        icon: Icons.menu_book_rounded,
                        label: 'التفسير',
                        color: theme.goldAccent,
                        onTap: () {
                          Navigator.pop(context);
                          widget.onOpenTafsir();
                        },
                      ),
                      _buildQuickAction(
                        icon: isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                        label: isBookmarked ? 'محفوظة' : 'فاصلة',
                        color: isBookmarked ? Colors.amber : Colors.white70,
                        onTap: () async {
                          final repo = ref.read(bookmarkRepositoryProvider);
                          await repo.toggleBookmark(ayah.surahNumber, ayah.ayahNumber);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isBookmarked ? 'تمت إزالة الفاصلة' : 'تم حفظ الفاصلة بنجاح',
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12.0),
                  const Divider(color: Colors.white12),

                  // Secondary Actions List
                  _buildListTile(
                    icon: Icons.flag_rounded,
                    title: 'وقفت هنا (حفظ موضع القراءة)',
                    subtitle: 'تثبيت علامة التوقف لفتح المصحف مباشرة من هذه الآية',
                    onTap: () async {
                      Navigator.pop(context);
                      final ok = await ref.read(mushafSettingsProvider.notifier).setStoppedHere(
                            page: ayah.pageNumber,
                            surah: ayah.surahNumber,
                            ayah: ayah.ayahNumber,
                          );
                      if (context.mounted && ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم تثبيت علامة "وقفت هنا" عند سورة $surahName آية ${ayah.ayahNumber}'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),

                  _buildListTile(
                    icon: Icons.edit_note_rounded,
                    title: 'ملاحظة شخصية',
                    subtitle: 'إضافة أو تعديل تدبر وملاحظة خاصة بهذه الآية',
                    onTap: () {
                      Navigator.pop(context);
                      widget.onOpenNotes();
                    },
                  ),

                  _buildListTile(
                    icon: Icons.copy_rounded,
                    title: 'نسخ الآية مع التوثيق',
                    subtitle: 'نسخ النص القرآني مع اسم السورة ورقم الآية',
                    onTap: () {
                      Navigator.pop(context);
                      final formatted = '${ayah.textUthmani} [سورة $surahName: ${ayah.ayahNumber}]';
                      Clipboard.setData(ClipboardData(text: formatted));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ الآية مع التوثيق إلى الحافظة'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),

                  _buildListTile(
                    icon: Icons.link_rounded,
                    title: 'نسخ رابط الآية المباشر',
                    subtitle: 'رابط عميق للمشاركة والفتح داخل التطبيق',
                    onTap: () {
                      Navigator.pop(context);
                      final link = 'https://mishkat.app/mushaf/surah/${ayah.surahNumber}?ayah=${ayah.ayahNumber}';
                      Clipboard.setData(ClipboardData(text: link));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ رابط الآية إلى الحافظة'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),

                  _buildListTile(
                    icon: Icons.share_rounded,
                    title: 'مشاركة الآية',
                    subtitle: 'إرسال النص والتوثيق عبر التطبيقات الأخرى',
                    onTap: () async {
                      Navigator.pop(context);
                      final shareText = '${ayah.textUthmani}\n\n[سورة $surahName: ${ayah.ayahNumber}]\nعبر تطبيق آيات';
                      try {
                        await Share.share(shareText, subject: 'آية من سورة $surahName');
                      } catch (_) {
                        Clipboard.setData(ClipboardData(text: shareText));
                      }
                    },
                  ),

                  const SizedBox(height: 8.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24.0, color: color),
            const SizedBox(height: 4.0),
            Text(
              label,
              style: const TextStyle(fontSize: 11.5, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.amber, size: 20.0),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.white60, fontSize: 11.5),
      ),
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
    );
  }
}
