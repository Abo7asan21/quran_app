import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/audio/presentation/screens/audio_library_screen.dart';
import '../../features/calendar/presentation/screens/hijri_calendar_screen.dart';
import '../../features/duas/presentation/screens/dua_detail_screen.dart';
import '../../features/duas/presentation/screens/duas_screen.dart';
import '../../features/home/presentation/screens/home_dashboard_screen.dart';
import '../../features/library/presentation/screens/tools_bookmarks_screen.dart';
import '../../features/memorize/presentation/screens/memorize_screen.dart';
import '../../features/mushaf/presentation/screens/mushaf_screen.dart';
import '../../features/prayer/presentation/screens/prayer_times_screen.dart';
import '../../features/reader/presentation/screens/quran_index_screen.dart';
import '../../features/reader/presentation/screens/surah_reader_screen.dart';
import '../../features/reels/presentation/screens/reels_screen.dart';
import '../../features/research/presentation/screens/article_detail_screen.dart';
import '../../features/research/presentation/screens/research_library_screen.dart';
import '../../features/tasbeeh/presentation/screens/tasbeeh_screen.dart';
import 'main_shell_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // 5 Persistent Tab Branches
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          // Tab 1: Home Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomeDashboardScreen(),
              ),
            ],
          ),

          // Tab 2: Quran Index & Reader
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mushaf',
                name: 'mushaf',
                builder: (context, state) => const QuranIndexScreen(),
                routes: [
                  GoRoute(
                    path: 'reader',
                    name: 'mushaf_reader',
                    builder: (context, state) {
                      final pageStr = state.uri.queryParameters['page'];
                      final surahStr = state.uri.queryParameters['surah'];
                      final ayahStr = state.uri.queryParameters['ayah'];
                      return MushafScreen(
                        initialPage: pageStr != null ? int.tryParse(pageStr) : null,
                        initialSurah: surahStr != null ? int.tryParse(surahStr) : null,
                        initialAyah: ayahStr != null ? int.tryParse(ayahStr) : null,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'surah/:number',
                    name: 'mushaf_surah',
                    builder: (context, state) {
                      final numberStr = state.pathParameters['number'] ?? '1';
                      final number = int.tryParse(numberStr) ?? 1;
                      final ayahStr = state.uri.queryParameters['ayah'];
                      final initialAyah = ayahStr != null ? int.tryParse(ayahStr) : null;
                      return SurahReaderScreen(
                        surahNumber: number,
                        initialAyah: initialAyah,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // Tab 3: Memorize
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/memorize',
                name: 'memorize',
                builder: (context, state) => const MemorizeScreen(),
              ),
            ],
          ),

          // Tab 4: Audio Library
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/audio',
                name: 'audio',
                builder: (context, state) => const AudioLibraryScreen(),
              ),
            ],
          ),

          // Tab 5: Tools & Bookmarks
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools',
                name: 'tools',
                builder: (context, state) => const ToolsBookmarksScreen(),
              ),
            ],
          ),
        ],
      ),

      // Direct Mushaf Reader Route
      GoRoute(
        path: '/reader',
        name: 'reader',
        builder: (context, state) {
          final pageStr = state.uri.queryParameters['page'];
          final surahStr = state.uri.queryParameters['surah'];
          final ayahStr = state.uri.queryParameters['ayah'];
          return MushafScreen(
            initialPage: pageStr != null ? int.tryParse(pageStr) : null,
            initialSurah: surahStr != null ? int.tryParse(surahStr) : null,
            initialAyah: ayahStr != null ? int.tryParse(ayahStr) : null,
          );
        },
      ),

      // Page Navigation Deep Link
      GoRoute(
        path: '/mushaf/page/:page',
        name: 'mushaf_page',
        builder: (context, state) {
          final pageStr = state.pathParameters['page'] ?? '1';
          final page = int.tryParse(pageStr) ?? 1;
          return MushafScreen(initialPage: page);
        },
      ),

      // Direct Fallback Route for /surah/:number
      GoRoute(
        path: '/surah/:number',
        name: 'surah',
        redirect: (context, state) {
          final number = state.pathParameters['number'] ?? '1';
          final ayah = state.uri.queryParameters['ayah'];
          if (ayah != null) {
            return '/mushaf/surah/$number?ayah=$ayah';
          }
          return '/mushaf/surah/$number';
        },
      ),

      // Prayer Times & Qibla Screen Route
      GoRoute(
        path: '/prayer',
        name: 'prayer',
        builder: (context, state) {
          final tabStr = state.uri.queryParameters['tab'];
          final initialIndex = tabStr != null ? (int.tryParse(tabStr) ?? 0) : 0;
          return PrayerTimesScreen(initialTabIndex: initialIndex);
        },
      ),

      // Recitation Reels Screen Route
      GoRoute(
        path: '/reels',
        name: 'reels',
        builder: (context, state) => const ReelsScreen(),
      ),

      // Digital Tasbeeh Counter Route
      GoRoute(
        path: '/tasbeeh',
        name: 'tasbeeh',
        builder: (context, state) => const TasbeehScreen(),
      ),

      // Taqweem Al-Hadee Hijri Calendar & Occasions Route
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        builder: (context, state) => const HijriCalendarScreen(),
      ),

      // Sacred Duas & Ziyarat Route
      GoRoute(
        path: '/duas',
        name: 'duas',
        builder: (context, state) => const DuasScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'dua_detail',
            builder: (context, state) {
              final duaId = state.pathParameters['id'] ?? 'kumayl';
              return DuaDetailScreen(duaId: duaId);
            },
          ),
        ],
      ),

      // Quranic Research & Articles Library Route
      GoRoute(
        path: '/research',
        name: 'research',
        builder: (context, state) => const ResearchLibraryScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'research_detail',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? 'earth_seven';
              return ArticleDetailScreen(articleId: id);
            },
          ),
        ],
      ),
    ],
  );
});
