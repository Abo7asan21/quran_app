import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';

class ReelsShortcutCard extends StatelessWidget {
  const ReelsShortcutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.goldAccent.withValues(alpha: 0.15),
            theme.cardColor,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: theme.goldAccent.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: theme.goldAccent.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(20.0),
          onTap: () => context.push('/reels'),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.goldAccent.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.goldAccent, width: 1.5),
                  ),
                  child: const Text('🎥', style: TextStyle(fontSize: 26)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6.0,
                        runSpacing: 4.0,
                        children: [
                          Text(
                            'ريلز التلاوات القرآنية',
                            style: TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'جديد',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'مقاطع مرئية خاشعة ومميزة بكاميرا ريلز لأشهر القراء',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: theme.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, color: theme.goldAccent, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
