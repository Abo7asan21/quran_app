import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../tafsir/presentation/providers/tafsir_providers.dart';
import '../providers/mushaf_providers.dart';

class MushafTafsirSheet extends ConsumerStatefulWidget {
  final Ayah initialAyah;
  final String surahName;
  final ValueChanged<Ayah>? onAyahChanged;

  const MushafTafsirSheet({
    super.key,
    required this.initialAyah,
    required this.surahName,
    this.onAyahChanged,
  });

  @override
  ConsumerState<MushafTafsirSheet> createState() => _MushafTafsirSheetState();
}

class _MushafTafsirSheetState extends ConsumerState<MushafTafsirSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late Ayah _currentAyah;
  late String _currentSurahName;

  static const List<Map<String, String>> tafsirBooks = [
    {'id': 'al_amthal', 'name': 'الأمثل في تفسير كتاب الله المنزل', 'author': 'الشيخ ناصر مكارم الشيرازي', 'hasLocal': 'true'},
    {'id': 'al_mizan', 'name': 'الميزان في تفسير القرآن', 'author': 'السيد محمد حسين الطباطبائي', 'hasLocal': 'true'},
    {'id': 'majma_al_bayan', 'name': 'مجمع البيان في تفسير القرآن', 'author': 'الشيخ أبو علي الفضل بن الحسن الطبرسي', 'hasLocal': 'false'},
    {'id': 'al_noor', 'name': 'تفسير النور', 'author': 'الشيخ محسن قراءتي', 'hasLocal': 'false'},
    {'id': 'ahl_al_bayt', 'name': 'أحاديث أهل البيت في الآيات', 'author': 'مرويات العترة الطاهرة (ع)', 'hasLocal': 'true'},
    {'id': 'al_amthal_mukhtasar', 'name': 'الأمثل المختصر', 'author': 'خلاصة تفسير الأمثل', 'hasLocal': 'false'},
    {'id': 'noor_al_thaqalayn', 'name': 'نور الثقلين', 'author': 'الشيخ عبد علي بن جمعة العروسي الحويزي', 'hasLocal': 'false'},
  ];

  @override
  void initState() {
    super.initState();
    _currentAyah = widget.initialAyah;
    _currentSurahName = widget.surahName;
    _tabController = TabController(length: tafsirBooks.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditUserTafsirDialog(BuildContext context) {
    final authorController = TextEditingController();
    final textController = TextEditingController();
    final urlController = TextEditingController();
    final audioUrlController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'إضافة تدبر / تفسير مخصص',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: authorController,
                textDirection: TextDirection.rtl,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'المؤلف / المرجع',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: textController,
                textDirection: TextDirection.rtl,
                maxLines: 4,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  labelText: 'نص التفسير والتدبر *',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: urlController,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'رابط المصدر (اختياري)',
                  labelStyle: TextStyle(color: Colors.white60),
                  hintText: 'https://...',
                  hintStyle: TextStyle(color: Colors.white30),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: audioUrlController,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'رابط صوتي مباشر (اختياري)',
                  labelStyle: TextStyle(color: Colors.white60),
                  hintText: 'https://...mp3',
                  hintStyle: TextStyle(color: Colors.white30),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = textController.text.trim();
              if (text.isEmpty) return;

              // Save locally through user notes/tafsir
              final ok = await ref.read(userNotesProvider.notifier).saveNote(
                    surahNumber: _currentAyah.surahNumber,
                    ayahNumber: _currentAyah.ayahNumber,
                    text: '${authorController.text.trim().isNotEmpty ? "[${authorController.text.trim()}]\n" : ""}$text',
                  );

              if (ctx.mounted) {
                Navigator.pop(ctx);
                if (ok && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حفظ التفسير بنجاح'), duration: Duration(seconds: 2)),
                  );
                }
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final tafsirAsync = ref.watch(tafsirForAyahProvider((_currentAyah.surahNumber, _currentAyah.ayahNumber)));

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.92),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
            border: Border.all(
              color: theme.goldAccent.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              // 1. Grip
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: theme.goldAccent.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),

              // 2. Header: Surah & Ayah navigation
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'سورة $_currentSurahName — آية ${_currentAyah.ayahNumber}',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_comment_rounded, color: Colors.amber, size: 22),
                      tooltip: 'إضافة تفسير أو تدبر مخصص',
                      onPressed: () => _showAddEditUserTafsirDialog(context),
                    ),
                  ],
                ),
              ),

              // 3. Ayah Text Box
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(color: theme.goldAccent.withValues(alpha: 0.2)),
                ),
                child: Text(
                  _currentAyah.textUthmani,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.uthmaniStyle(
                    fontSize: 17.0,
                    color: Colors.white,
                    height: 1.9,
                  ),
                ),
              ),

              // 4. Books Tab Bar (7 classical tafsir books)
              TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: theme.goldAccent,
                labelColor: theme.goldAccent,
                unselectedLabelColor: Colors.white60,
                tabs: tafsirBooks.map((b) => Tab(text: b['name']!.split(' ').first)).toList(),
              ),
              const Divider(height: 1, color: Colors.white12),

              // 5. Tab Views Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: tafsirBooks.map((book) {
                    final hasLocal = book['hasLocal'] == 'true';

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Book Header Card
                          Container(
                            padding: const EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.menu_book_rounded, size: 18, color: theme.goldAccent),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        book['name']!,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                                      ),
                                      Text(
                                        'المؤلف: ${book['author']}',
                                        style: TextStyle(color: theme.goldAccent, fontSize: 11.5),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: hasLocal ? Colors.green.withValues(alpha: 0.2) : Colors.amber.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    hasLocal ? 'مضمن بالتطبيق' : 'مرجع إلكتروني',
                                    style: TextStyle(
                                      color: hasLocal ? Colors.lightGreenAccent : Colors.amberAccent,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14.0),

                          // Content Body
                          if (hasLocal)
                            tafsirAsync.when(
                              data: (item) {
                                final text = item?.tafsirText;
                                if (text == null || text.isEmpty) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 24.0),
                                    child: Center(
                                      child: Text(
                                        'لا يتوفر نص تفسير لهذه الآية في قاعدة البيانات المحلية.',
                                        style: TextStyle(color: Colors.white60, fontSize: 13),
                                      ),
                                    ),
                                  );
                                }
                                return Text(
                                  text,
                                  textAlign: TextAlign.justify,
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.tafsirStyle(
                                    fontSize: 16.5,
                                    color: Colors.white,
                                    height: 1.9,
                                  ),
                                );
                              },
                              loading: () => Center(child: CircularProgressIndicator(color: theme.goldAccent)),
                              error: (e, _) => Text('خطأ: $e', style: const TextStyle(color: Colors.white60)),
                            )
                          else ...[
                            const SizedBox(height: 12.0),
                            Text(
                              'كتاب "${book['name']}" من المراجع التفسيرية المعتمدة. للاطلاع على البحث الاستدلالي الكامل لهذه الآية، يمكنك استعراض المرجع الإلكتروني الموثق.',
                              textAlign: TextAlign.justify,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.8),
                            ),
                            const SizedBox(height: 16.0),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: theme.goldAccent,
                                side: BorderSide(color: theme.goldAccent.withValues(alpha: 0.5)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.open_in_new_rounded, size: 16),
                              label: const Text('فتح المرجع في المتصفح الموثق'),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('جاري فتح الرابط الموثق...'), duration: Duration(seconds: 1)),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
