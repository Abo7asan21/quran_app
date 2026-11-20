import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/calendar/hijri_calendar_service.dart';

class DrawerGridItem {
  final String title;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const DrawerGridItem({
    required this.title,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });
}

class IslamicDrawer extends ConsumerWidget {
  const IslamicDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final todayHijri = ref.watch(todayHijriDateProvider);
    final todayOccasion = ref.watch(todayOccasionProvider);

    final List<DrawerGridItem> items = [
      // 1. Home
      DrawerGridItem(
        title: 'البداية',
        icon: Icons.home_rounded,
        gradientColors: const [Color(0xFF059669), Color(0xFF10B981)],
        onTap: () {
          Navigator.pop(context);
          context.go('/');
        },
      ),

      // 2. Quran Reader (Surah Index)
      DrawerGridItem(
        title: 'فهرس القرآن',
        icon: Icons.list_alt_rounded,
        gradientColors: const [Color(0xFFD97706), Color(0xFFF59E0B)],
        onTap: () {
          Navigator.pop(context);
          context.go('/mushaf');
        },
      ),

      // 2b. Complete Mushaf Screen (604 pages)
      DrawerGridItem(
        title: 'المصحف الشريف',
        icon: Icons.auto_stories_rounded,
        gradientColors: const [Color(0xFFB45309), Color(0xFFD97706)],
        onTap: () {
          Navigator.pop(context);
          context.push('/reader');
        },
      ),

      // 2c. Quranic Research & Articles Library
      DrawerGridItem(
        title: 'الأبحاث القرآنية',
        icon: Icons.school_rounded,
        gradientColors: const [Color(0xFF0F766E), Color(0xFF14B8A6)],
        onTap: () {
          Navigator.pop(context);
          context.push('/research');
        },
      ),

      // 3. Duas & Ziyarat
      DrawerGridItem(
        title: 'الأدعية والزيارات',
        icon: Icons.menu_book_rounded,
        gradientColors: const [Color(0xFF4F46E5), Color(0xFF6366F1)],
        onTap: () {
          Navigator.pop(context);
          context.push('/duas');
        },
      ),

      // 4. Digital Tasbeeh
      DrawerGridItem(
        title: 'المسبحة الإلكترونية',
        icon: Icons.touch_app_rounded,
        gradientColors: const [Color(0xFF0D9488), Color(0xFF14B8A6)],
        onTap: () {
          Navigator.pop(context);
          context.push('/tasbeeh');
        },
      ),

      // 5. Taqweem Al-Hadee
      DrawerGridItem(
        title: 'التقويم الهجري',
        icon: Icons.calendar_month_rounded,
        gradientColors: const [Color(0xFFB45309), Color(0xFFD97706)],
        onTap: () {
          Navigator.pop(context);
          context.push('/calendar');
        },
      ),

      // 6. Prayer Times
      DrawerGridItem(
        title: 'أوقات الصلاة',
        icon: Icons.access_time_filled_rounded,
        gradientColors: const [Color(0xFF047857), Color(0xFF10B981)],
        onTap: () {
          Navigator.pop(context);
          context.push('/prayer');
        },
      ),

      // 7. Qibla Compass
      DrawerGridItem(
        title: 'اتجاه القبلة',
        icon: Icons.explore_rounded,
        gradientColors: const [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
        onTap: () {
          Navigator.pop(context);
          context.push('/prayer?tab=1');
        },
      ),

      // 8. Memorization
      DrawerGridItem(
        title: 'التحفيظ والتسميع',
        icon: Icons.psychology_rounded,
        gradientColors: const [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
        onTap: () {
          Navigator.pop(context);
          context.go('/memorize');
        },
      ),

      // 9. Recitations Library
      DrawerGridItem(
        title: 'مكتبة التلاوات',
        icon: Icons.graphic_eq_rounded,
        gradientColors: const [Color(0xFFBE185D), Color(0xFFEC4899)],
        onTap: () {
          Navigator.pop(context);
          context.go('/audio');
        },
      ),

      // 10. Quran Reels
      DrawerGridItem(
        title: 'ريلز التلاوات',
        icon: Icons.ondemand_video_rounded,
        gradientColors: const [Color(0xFFDC2626), Color(0xFFEF4444)],
        onTap: () {
          Navigator.pop(context);
          context.push('/reels');
        },
      ),

      // 11. Khatmas
      DrawerGridItem(
        title: 'الختمات والورد',
        icon: Icons.fact_check_rounded,
        gradientColors: const [Color(0xFF0369A1), Color(0xFF0284C7)],
        onTap: () {
          Navigator.pop(context);
          context.go('/tools');
        },
      ),

      // 12. Bookmarks
      DrawerGridItem(
        title: 'الفواصل والمفضلة',
        icon: Icons.bookmark_rounded,
        gradientColors: const [Color(0xFFCA8A04), Color(0xFFEAB308)],
        onTap: () {
          Navigator.pop(context);
          context.go('/tools');
        },
      ),

      // 13. Settings
      DrawerGridItem(
        title: 'الإعدادات والمظهر',
        icon: Icons.settings_rounded,
        gradientColors: const [Color(0xFF475569), Color(0xFF64748B)],
        onTap: () {
          Navigator.pop(context);
          context.go('/tools');
        },
      ),
    ];

    return Drawer(
      backgroundColor: const Color(0xFF121212), // Iconic Dark Background
      child: SafeArea(
        child: Column(
          children: [
            // Top Drawer Header
            Container(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 14.0),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: theme.goldAccent.withValues(alpha: 0.25),
                    width: 1.0,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.goldAccent.withValues(alpha: 0.15),
                          border: Border.all(
                            color: theme.goldAccent,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.mosque_rounded,
                          color: theme.goldAccent,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'آيات — الحقيبة الإسلامية',
                              style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: theme.goldAccent,
                              ),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              todayHijri.formatFull(),
                              style: const TextStyle(
                                fontSize: 12.0,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (todayOccasion != null) ...[
                    const SizedBox(height: 10.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                      decoration: BoxDecoration(
                        color: todayOccasion.isCelebration
                            ? const Color(0xFF10B981).withValues(alpha: 0.15)
                            : const Color(0xFF18181B),
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                          color: todayOccasion.isCelebration
                              ? const Color(0xFF10B981).withValues(alpha: 0.3)
                              : const Color(0xFF52525B),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          todayOccasion.isCelebration
                              ? const Icon(
                                  Icons.celebration_rounded,
                                  size: 14,
                                  color: Color(0xFF10B981),
                                )
                              : const Text('🏴', style: TextStyle(fontSize: 13)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'مناسبة اليوم: ${todayOccasion.title}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: todayOccasion.isCelebration
                                    ? const Color(0xFF10B981)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Iconic Circular Grid Layout (Haqibat Al-Momin Style)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 columns for spacious, comfortable touch targets
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 0.82,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Vibrant Circular Badge
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: item.gradientColors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: item.gradientColors.first.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            item.icon,
                            color: Colors.white,
                            size: 28.0,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        // Title below badge
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Footer note
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Text(
                'آيات — تقويم الهادي وحقيبة المؤمن',
                style: TextStyle(
                  fontSize: 11.0,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
