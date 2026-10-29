import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/calendar/hijri_calendar_service.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/daily_ayah_card.dart';
import '../widgets/islamic_drawer.dart';
import '../widgets/khatma_tracker_card.dart';
import '../widgets/occasion_banner_card.dart';
import '../widgets/prayer_widget_card.dart';
import '../widgets/quick_stats_row.dart';
import '../widgets/reels_shortcut_card.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final activeThemeMode = ref.watch(themeModeProvider);
    final todayHijri = ref.watch(todayHijriDateProvider);
    final todayOccasion = ref.watch(todayOccasionProvider);

    final now = DateTime.now();
    final formattedDate = intl.DateFormat('EEEE، d MMMM yyyy', 'ar').format(now);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      endDrawer: const IslamicDrawer(),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'آيات',
              style: TextStyle(
                fontSize: 22.0,
                fontWeight: FontWeight.bold,
                color: theme.goldAccent,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          // Theme Switcher Menu Button
          PopupMenuButton<AppThemeMode>(
            icon: Icon(Icons.palette_outlined, color: theme.textPrimary),
            tooltip: 'المظهر',
            initialValue: activeThemeMode,
            onSelected: (mode) {
              ref.read(themeModeProvider.notifier).setThemeMode(mode);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: AppThemeMode.light,
                child: Text('فاتح (Light)'),
              ),
              const PopupMenuItem(
                value: AppThemeMode.sepia,
                child: Text('سبيائي (Sepia)'),
              ),
              const PopupMenuItem(
                value: AppThemeMode.dark,
                child: Text('داكن (Dark)'),
              ),
              const PopupMenuItem(
                value: AppThemeMode.night,
                child: Text('ليلي (Night)'),
              ),
            ],
          ),

          // Comprehensive Islamic Drawer Menu Button (☰)
          Builder(
            builder: (ctx) => IconButton(
              icon: Icon(Icons.menu_rounded, color: theme.goldAccent),
              tooltip: 'الحقيبة الإسلامية الشاملة',
              onPressed: () {
                Scaffold.of(ctx).openEndDrawer();
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8.0, bottom: 32.0),
        children: [
          // Greeting & Hijri / Gregorian Date Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'السلام عليكم ورحمة الله',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.0,
                          color: theme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        formattedDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w600,
                          color: theme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // Clickable Hijri Date Badge (Taqweem Al-Hadee)
                InkWell(
                  onTap: () => context.push('/calendar'),
                  borderRadius: BorderRadius.circular(8.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5.0),
                    decoration: BoxDecoration(
                      color: theme.goldAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(
                        color: theme.goldAccent.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_month_rounded, size: 14, color: theme.goldAccent),
                        const SizedBox(width: 5),
                        Text(
                          todayHijri.formatShort(),
                          style: TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Ahl al-Bayt (ع) Occasion Banner if today has one
          if (todayOccasion != null)
            OccasionBannerCard(
              occasion: todayOccasion,
              onTap: () => context.push('/calendar'),
            ),

          // 1. Prayer Widget Card (Haqibat Al-Momin Ja'fari Prayer Times)
          const PrayerWidgetCard(),

          // 2. YouTube Recitation Reels Banner Shortcut
          const ReelsShortcutCard(),

          // 3. Continue Reading Card
          const ContinueReadingCard(),

          // 4. Daily Ayah Card
          const DailyAyahCard(),

          // 5. Khatma Tracker Card
          const KhatmaTrackerCard(),

          // 6. Quick Stats Row
          const QuickStatsRow(),
        ],
      ),
    );
  }
}
