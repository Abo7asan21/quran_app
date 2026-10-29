import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/audio/audio_download_providers.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../reader/presentation/providers/surah_providers.dart';
import '../../data/repositories/backup_repository.dart';
import '../../domain/entities/quranic_dua.dart';
import '../providers/bookmark_providers.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../tafsir/domain/models/tafseer_book.dart';
import '../../../tafsir/presentation/providers/tafsir_providers.dart';

class ToolsBookmarksScreen extends ConsumerStatefulWidget {
  const ToolsBookmarksScreen({super.key});

  @override
  ConsumerState<ToolsBookmarksScreen> createState() => _ToolsBookmarksScreenState();
}

class _ToolsBookmarksScreenState extends ConsumerState<ToolsBookmarksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'أدواتي والمكتبة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.center,
          indicatorColor: theme.goldAccent,
          indicatorWeight: 3.0,
          labelColor: theme.goldAccent,
          unselectedLabelColor: theme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0),
          labelPadding: const EdgeInsets.symmetric(horizontal: 16.0),
          tabs: const [
            Tab(
              icon: Icon(Icons.bookmark_rounded, size: 20),
              text: 'الفواصل المحفوظة',
            ),
            Tab(
              icon: Icon(Icons.favorite_rounded, size: 20),
              text: 'أدعية قرآنية',
            ),
            Tab(
              icon: Icon(Icons.settings_rounded, size: 20),
              text: 'الإعدادات والنسخ',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookmarksSegment(context),
          _buildDuasSegment(context),
          _buildSettingsSegment(context),
        ],
      ),
    );
  }

  // 1. Bookmarks Library Segment
  Widget _buildBookmarksSegment(BuildContext context) {
    final theme = context.quranTheme;
    final bookmarksAsync = ref.watch(bookmarksStreamProvider);

    return bookmarksAsync.when(
      data: (bookmarks) {
        if (bookmarks.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 72,
                    color: theme.goldAccent.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد فواصل محفوظة حتى الآن',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'يمكنك حفظ أي آية أثناء القراءة بالضغط على زر الفاصلة في قارئ المصحف الشريف للرجوع إليها لاحقاً.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
          itemCount: bookmarks.length,
          itemBuilder: (context, index) {
            final bookmark = bookmarks[index];
            final surahAsync = ref.watch(singleSurahProvider(bookmark.surahNumber));

            return Container(
              margin: const EdgeInsets.only(bottom: 10.0),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(color: theme.borderColor),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.bookmark_rounded, color: theme.goldAccent, size: 22),
                ),
                title: surahAsync.when(
                  data: (surah) => Text(
                    'سورة ${surah?.nameArabic ?? bookmark.surahNumber} • آية ${bookmark.ayahNumber}',
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  loading: () => Text('سورة ${bookmark.surahNumber} • آية ${bookmark.ayahNumber}'),
                  error: (_, __) => Text('سورة ${bookmark.surahNumber} • آية ${bookmark.ayahNumber}'),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    'تاريخ الحفظ: ${bookmark.createdAt.day}/${bookmark.createdAt.month}/${bookmark.createdAt.year}',
                    style: TextStyle(fontSize: 12.0, color: theme.textSecondary),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 22),
                  tooltip: 'حذف الفاصلة',
                  onPressed: () async {
                    final repo = ref.read(bookmarkRepositoryProvider);
                    await repo.toggleBookmark(bookmark.surahNumber, bookmark.ayahNumber);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تمت إزالة الفاصلة'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                ),
                onTap: () {
                  context.push('/mushaf/surah/${bookmark.surahNumber}?ayah=${bookmark.ayahNumber}');
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, __) => Center(child: Text('خطأ في تحميل الفواصل: $err')),
    );
  }

  // 2. Quranic Duas Segment
  Widget _buildDuasSegment(BuildContext context) {
    final theme = context.quranTheme;
    const duas = QuranicDua.defaultDuas;

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: duas.length,
      itemBuilder: (context, index) {
        final dua = duas[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: theme.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      dua.title,
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: theme.goldAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      'سورة ${dua.surahNameArabic}: ${dua.ayahNumber}',
                      style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              Container(
                width: double.infinity,
                alignment: Alignment.centerRight,
                child: Text(
                  dua.textArabic,
                  style: AppTypography.uthmaniStyle(
                    fontSize: 22.0,
                    color: theme.textPrimary,
                    height: 2.1,
                  ),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                ),
              ),
              const SizedBox(height: 12.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                        text: '${dua.textArabic} [سورة ${dua.surahNameArabic}: ${dua.ayahNumber}]',
                      ));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ الدعاء إلى الحافظة'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('نسخ الدعاء'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.textSecondary,
                      side: BorderSide(color: theme.borderColor),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.push('/mushaf/surah/${dua.surahNumber}?ayah=${dua.ayahNumber}');
                    },
                    icon: const Icon(Icons.auto_stories_rounded, size: 16),
                    label: const Text('اقرأ في المصحف'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.goldAccent,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // 3. Settings & Backup Segment
  Widget _buildSettingsSegment(BuildContext context) {
    final theme = context.quranTheme;
    final khatmaGoal = ref.watch(khatmaProvider);
    final khatmaNotifier = ref.read(khatmaProvider.notifier);
    final currentThemeMode = ref.watch(themeModeProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 0: Prayer Times & Qibla Shortcut
          Container(
            margin: const EdgeInsets.only(bottom: 20.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              leading: CircleAvatar(
                backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                child: Icon(Icons.mosque_rounded, color: theme.goldAccent),
              ),
              title: Text(
                'مواقيت الصلاة واتجاه القِبلة',
                style: TextStyle(fontWeight: FontWeight.bold, color: theme.textPrimary),
              ),
              subtitle: Text(
                'طريقة الفقه الجعفري (حقيبة المؤمن) والبوصلة',
                style: TextStyle(fontSize: 12, color: theme.textSecondary),
              ),
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: theme.goldAccent),
              onTap: () => context.push('/prayer'),
            ),
          ),

          // Section A: Khatma Planner Settings
          Text(
            'تخطيط الختمة القرآنية',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المدة المستهدفة للختمة:',
                      style: TextStyle(color: theme.textPrimary, fontSize: 14.0),
                    ),
                    Text(
                      '${khatmaGoal.targetDays} يوماً',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: theme.goldAccent,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: khatmaGoal.targetDays.toDouble(),
                  min: 10,
                  max: 180,
                  divisions: 34,
                  activeColor: theme.goldAccent,
                  label: '${khatmaGoal.targetDays} يوم',
                  onChanged: (val) {
                    khatmaNotifier.updateTargetDays(val.round());
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الورد اليومي المطلوب:',
                      style: TextStyle(color: theme.textSecondary, fontSize: 13.0),
                    ),
                    Text(
                      '${khatmaGoal.dailyQuota} صفحة / يومياً',
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      khatmaNotifier.resetProgress();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تمت إعادة ضبط تقدم الختمة')),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.orange),
                    label: const Text(
                      'إعادة ضبط الختمة من البداية',
                      style: TextStyle(color: Colors.orange),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.orange),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20.0),

          // Section B: Theme Selection
          Text(
            'مظهر وقارئ المصحف',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8.0),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildThemeChip(context, 'فاتح ☀️', AppThemeMode.light, currentThemeMode),
                _buildThemeChip(context, 'سيبيا 📜', AppThemeMode.sepia, currentThemeMode),
                _buildThemeChip(context, 'داكن 🌙', AppThemeMode.dark, currentThemeMode),
                _buildThemeChip(context, 'ليلي 🌌', AppThemeMode.night, currentThemeMode),
              ],
            ),
          ),

          const SizedBox(height: 20.0),

          // Section C: Notifications & Alerts Settings
          Text(
            'التنبيهات والإشعارات',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: Consumer(
              builder: (context, ref, child) {
                final notifPrefs = ref.watch(notificationPreferencesProvider);
                final notifNotifier =
                    ref.read(notificationPreferencesProvider.notifier);

                return Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: CircleAvatar(
                        backgroundColor:
                            theme.goldAccent.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: theme.goldAccent,
                        ),
                      ),
                      title: Text(
                        'إشعارات مواقيت الصلاة',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'تنبيهات الأذان عند حلول صلاة الصبح، الظهر، والمغرب',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                      value: notifPrefs.prayersEnabled,
                      activeThumbColor: theme.goldAccent,
                      onChanged: (val) {
                        notifNotifier.setPrayersEnabled(val);
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: CircleAvatar(
                        backgroundColor:
                            theme.goldAccent.withValues(alpha: 0.15),
                        child: Icon(
                          Icons.event_note_rounded,
                          color: theme.goldAccent,
                        ),
                      ),
                      title: Text(
                        'إشعارات المناسبات الدينية',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'تنبيهات مواليد ووفيات وأعياد أهل البيت (عليهم السلام)',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                      value: notifPrefs.occasionsEnabled,
                      activeThumbColor: theme.goldAccent,
                      onChanged: (val) {
                        notifNotifier.setOccasionsEnabled(val);
                      },
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 20.0),

          // Section C: Backup & Restore
          Text(
            'النسخ الاحتياطي والاستعادة',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                    child: Icon(Icons.file_upload_rounded, color: theme.goldAccent),
                  ),
                  title: Text(
                    'تصدير نسخة احتياطية (JSON)',
                    style: TextStyle(fontWeight: FontWeight.bold, color: theme.textPrimary),
                  ),
                  subtitle: Text(
                    'تصدير الفواصل والمحفوظات والختمة في ملف نصي',
                    style: TextStyle(fontSize: 12, color: theme.textSecondary),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () async {
                    final backupRepo = ref.read(backupRepositoryProvider);
                    final jsonStr = await backupRepo.exportBackupData(ref);

                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('تصدير النسخة الاحتياطية'),
                          content: SingleChildScrollView(
                            child: SelectableText(
                              jsonStr,
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: jsonStr));
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تم نسخ بيانات النسخة الاحتياطية إلى الحافظة')),
                                );
                              },
                              child: const Text('نسخ البيانات'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('إغلاق'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                    child: Icon(Icons.file_download_rounded, color: theme.goldAccent),
                  ),
                  title: Text(
                    'استعادة نسخة احتياطية',
                    style: TextStyle(fontWeight: FontWeight.bold, color: theme.textPrimary),
                  ),
                  subtitle: Text(
                    'استرجاع الفواصل والمحفوظات من نص JSON',
                    style: TextStyle(fontSize: 12, color: theme.textSecondary),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: () {
                    final controller = TextEditingController();
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('استعادة نسخة احتياطية'),
                        content: TextField(
                          controller: controller,
                          maxLines: 6,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                          decoration: const InputDecoration(
                            hintText: 'ألصق نص الـ JSON الخاص بالنسخة الاحتياطية هنا...',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              final text = controller.text.trim();
                              if (text.isNotEmpty) {
                                final backupRepo = ref.read(backupRepositoryProvider);
                                final success = await backupRepo.importBackupData(ref, text);
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        success
                                            ? 'تمت استعادة البيانات بنجاح 🎉'
                                            : 'فشلت الاستعادة! تأكد من صحة نص الـ JSON',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            child: const Text('استعادة'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('إلغاء'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20.0),

          // Section D: Audio Storage Management
          Text(
            'إدارة التخزين والتنزيلات',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8.0),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              children: [
                Consumer(
                  builder: (context, ref, child) {
                    final usageAsync = ref.watch(storageUsageProvider);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                        child: Icon(Icons.sd_storage_rounded, color: theme.goldAccent),
                      ),
                      title: Text(
                        'إجمالي التنزيلات الصوتية',
                        style: TextStyle(fontWeight: FontWeight.bold, color: theme.textPrimary),
                      ),
                      subtitle: usageAsync.when(
                        data: (mb) => Text(
                          '${mb.toStringAsFixed(1)} ميغابايت مستخدمة',
                          style: TextStyle(fontSize: 12, color: theme.textSecondary),
                        ),
                        loading: () => const Text('جاري حساب المساحة...', style: TextStyle(fontSize: 12)),
                        error: (_, __) => const Text('0.0 ميغابايت مستخدمة', style: TextStyle(fontSize: 12)),
                      ),
                    );
                  },
                ),
                const Divider(),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('مسح جميع التنزيلات'),
                          content: const Text(
                            'هل أنت تأكد من رغبتك في حذف كافة التلاوات الصوتية المحفوظة محلياً لإخلاء مساحة الجهاز؟',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('إلغاء'),
                            ),
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(dialogContext);
                                final service = ref.read(audioDownloadServiceProvider);
                                await service.clearAllDownloads();
                                ref.read(downloadedSurahsProvider.notifier).clearAll();
                                ref.invalidate(storageUsageProvider);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم مسح جميع الملفات الصوتية وإخلاء المساحة 🗑️'),
                                    ),
                                  );
                                }
                              },
                              child: const Text('مسح الكل', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_forever_rounded, color: Colors.red, size: 18),
                    label: const Text(
                      'مسح جميع التنزيلات لإخلاء المساحة',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20.0),

          // Section E: Tafseer Storage Management
          Text(
            'إدارة كتب التفسير',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8.0),
          _buildTafseerStorageCard(context),
        ],
      ),
    );
  }

  Widget _buildTafseerStorageCard(BuildContext context) {
    final theme = context.quranTheme;
    final tafseerUsageAsync = ref.watch(tafseerStorageUsageProvider);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: theme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
              child: Icon(Icons.auto_stories_rounded, color: theme.goldAccent),
            ),
            title: Text(
              'إجمالي تفاسير القرآن المحملة',
              style: TextStyle(fontWeight: FontWeight.bold, color: theme.textPrimary),
            ),
            subtitle: tafseerUsageAsync.when(
              data: (mb) => Text(
                '${mb.toStringAsFixed(1)} ميغابايت مستخدمة محلياً',
                style: TextStyle(fontSize: 12, color: theme.textSecondary),
              ),
              loading: () => const Text('جاري حساب المساحة...', style: TextStyle(fontSize: 12)),
              error: (_, __) => const Text('0.0 ميغابايت مستخدمة', style: TextStyle(fontSize: 12)),
            ),
          ),
          const Divider(),
          const SizedBox(height: 6),
          Text(
            'حالة حزم التفاسير (8 تفاسير معتمدة):',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: theme.goldAccent,
            ),
          ),
          const SizedBox(height: 10),
          ...TafseerBook.allBooks.map((book) {
            return Consumer(
              builder: (context, ref, _) {
                final isDownloadedAsync = ref.watch(isPackDownloadedProvider(book.id));
                final isDownloaded = book.isBundled || (isDownloadedAsync.valueOrNull ?? false);
                final downloadProgress = ref.watch(packDownloadProgressProvider(book.id));
                final isDownloading = downloadProgress != null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8.0),
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: theme.backgroundColor.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                    border: Border.all(color: theme.borderColor.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        book.isBundled
                            ? Icons.verified_rounded
                            : (isDownloaded
                                ? Icons.check_circle_rounded
                                : (isDownloading ? Icons.sync_rounded : Icons.cloud_download_outlined)),
                        color: book.isBundled || isDownloaded
                            ? theme.goldAccent
                            : (isDownloading ? Colors.amberAccent : theme.textSecondary),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: theme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              book.isBundled
                                  ? 'مُضمّن في التطبيق (5.8 ميغابايت)'
                                  : (isDownloaded
                                      ? 'مُحمّل ومتاح بدون إنترنت (${book.approxSizeMb.toStringAsFixed(0)} ميغابايت)'
                                      : (isDownloading
                                          ? (downloadProgress < 0
                                              ? 'جارٍ التحميل والتهيئة...'
                                              : (downloadProgress == 0.0
                                                  ? 'جاري بدء التحميل...'
                                                  : 'جارٍ التحميل (${(downloadProgress * 100).toInt()}%)'))
                                          : 'غير مُحمّل (~${book.approxSizeMb.toStringAsFixed(0)} ميغابايت)')),
                              style: TextStyle(
                                fontSize: 11,
                                color: isDownloading
                                    ? Colors.amberAccent
                                    : (isDownloaded ? theme.goldAccent : theme.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (book.isBundled)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: theme.goldAccent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: theme.goldAccent.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            'أساسي',
                            style: TextStyle(fontSize: 10.5, color: theme.goldAccent, fontWeight: FontWeight.bold),
                          ),
                        )
                      else if (isDownloading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else if (isDownloaded)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                          tooltip: 'حذف التفسير',
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (dialogCtx) => AlertDialog(
                                title: Text('حذف ${book.shortTitle}'),
                                content: Text(
                                  'هل ترغب في حذف ملف تفسير «${book.title}» لإخلاء مساحة الجهاز؟',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogCtx),
                                    child: const Text('إلغاء'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      Navigator.pop(dialogCtx);
                                      await ref.read(tafseerPackManagerProvider).deletePack(book.id);
                                      ref.invalidate(isPackDownloadedProvider(book.id));
                                      ref.invalidate(tafseerStorageUsageProvider);
                                      ref.invalidate(tafseerQueryProvider);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('تم حذف «${book.shortTitle}» بنجاح'),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text('حذف', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      else
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.download_rounded, color: theme.goldAccent, size: 20),
                          tooltip: 'تحميل التفسير',
                          onPressed: () async {
                            try {
                              ref.read(packDownloadProgressProvider(book.id).notifier).state = 0.0;
                              await ref.read(tafseerPackManagerProvider).downloadPack(
                                book.id,
                                onProgress: (p) {
                                  ref.read(packDownloadProgressProvider(book.id).notifier).state = p;
                                },
                              );
                              ref.read(packDownloadProgressProvider(book.id).notifier).state = null;
                              ref.invalidate(isPackDownloadedProvider(book.id));
                              await ref.read(isPackDownloadedProvider(book.id).future);
                              ref.invalidate(tafseerStorageUsageProvider);
                              ref.invalidate(tafseerQueryProvider);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: Colors.amber, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text('تم تحميل «${book.shortTitle}» بنجاح! 📖')),
                                      ],
                                    ),
                                    backgroundColor: const Color(0xFF1B5E46),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } catch (e) {
                              ref.read(packDownloadProgressProvider(book.id).notifier).state = null;
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'تعذر تحميل التفسير (تأكد من رفع الملف في Firebase Storage أو تحقق من اتصال الإنترنت).',
                                            style: TextStyle(fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: Colors.redAccent,
                                    behavior: SnackBarBehavior.floating,
                                    duration: Duration(seconds: 4),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                    ],
                  ),
                );
              },
            );
          }),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('حذف جميع التفاسير المحملة'),
                    content: const Text(
                      'هل ترغب في مسح كافة حزم التفاسير المحملة لإخلاء مساحة الجهاز بالكامل؟ (سيبقى التفسير الميسر المضمّن متاحاً دائماً).',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('إلغاء'),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(dialogContext);
                          await ref.read(tafseerPackManagerProvider).deleteAllPacks();
                          for (final book in TafseerBook.allBooks) {
                            ref.invalidate(isPackDownloadedProvider(book.id));
                          }
                          ref.invalidate(tafseerStorageUsageProvider);
                          ref.invalidate(tafseerQueryProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم حذف جميع حزم التفاسير المحملة بنجاح 🗑️'),
                              ),
                            );
                          }
                        },
                        child: const Text('حذف الكل', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.red, size: 18),
              label: const Text(
                'حذف جميع التفاسير المحملة',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeChip(
    BuildContext context,
    String label,
    AppThemeMode mode,
    AppThemeMode currentMode,
  ) {
    final theme = context.quranTheme;
    final isSelected = currentMode == mode;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: theme.goldAccent,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : theme.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12.0,
      ),
      onSelected: (_) {
        ref.read(themeModeProvider.notifier).setThemeMode(mode);
      },
    );
  }
}
