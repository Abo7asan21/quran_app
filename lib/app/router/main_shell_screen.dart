import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/quran_theme_extension.dart';
import '../../features/audio/presentation/widgets/mini_player_dock.dart';

typedef ScaffoldWithNavBar = MainShellScreen;

class MainShellScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return Scaffold(
      extendBody: false,
      body: navigationShell,
      bottomNavigationBar: Container(
        color: theme.surfaceColor,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MiniPlayerDock(),
              BottomNavigationBar(
                currentIndex: navigationShell.currentIndex,
                onTap: _onTap,
                backgroundColor: theme.surfaceColor,
                selectedItemColor: theme.goldAccent,
                unselectedItemColor: theme.textSecondary,
                type: BottomNavigationBarType.fixed,
                elevation: 8.0,
                selectedFontSize: 12.0,
                unselectedFontSize: 11.0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home_rounded),
                    label: 'الرئيسية',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.auto_stories_outlined),
                    activeIcon: Icon(Icons.auto_stories_rounded),
                    label: 'المصحف',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.psychology_outlined),
                    activeIcon: Icon(Icons.psychology_rounded),
                    label: 'التحفيظ',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.graphic_eq_rounded),
                    activeIcon: Icon(Icons.graphic_eq_rounded),
                    label: 'التلاوات',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.bookmark_border_rounded),
                    activeIcon: Icon(Icons.bookmark_rounded),
                    label: 'أدواتي',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
