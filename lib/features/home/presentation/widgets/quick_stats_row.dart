import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../library/presentation/providers/bookmark_providers.dart';
import '../../../memorize/presentation/providers/memorization_providers.dart';

class QuickStatsRow extends ConsumerWidget {
  const QuickStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarksStreamProvider);
    final bookmarkCount = bookmarksAsync.when(
      data: (list) => list.length,
      loading: () => 0,
      error: (_, __) => 0,
    );
    final memorizedCount = ref.watch(memorizedCountProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.auto_stories_rounded,
              value: '١١٤',
              label: 'سورة قرآنية',
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.bookmark_rounded,
              value: '$bookmarkCount',
              label: 'فواصل محفوظة',
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: _buildStatItem(
              context,
              icon: Icons.psychology_rounded,
              value: '$memorizedCount',
              label: 'سور محفوظة',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    final theme = context.quranTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: theme.borderColor, width: 1.0),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20.0, color: theme.goldAccent),
          const SizedBox(height: 6.0),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.0,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
