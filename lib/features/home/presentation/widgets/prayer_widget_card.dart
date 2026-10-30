import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/prayer/arabic_time_formatter.dart';
import '../../../../core/prayer/location_notifier.dart';
import '../../../../core/prayer/prayer_time_item.dart';
import '../../../prayer/presentation/providers/prayer_providers.dart';

class PrayerWidgetCard extends ConsumerWidget {
  const PrayerWidgetCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final locationAsync = ref.watch(locationNotifierProvider);
    final prayerStateAsync = ref.watch(prayerTimesStateProvider);
    final cityName = locationAsync.value?.cityName ?? 'الموقع الحالي';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: theme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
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
          onTap: () => context.push('/prayer'),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.mosque_rounded, color: theme.goldAccent, size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'مواقيت الصلاة والقِبلة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on_rounded, color: theme.goldAccent, size: 14),
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 110),
                          child: Text(
                            cityName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.0,
                              color: theme.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 14.0),

                // Live Countdown Banner
                prayerStateAsync.when(
                  data: (state) {
                    final next = state.nextPrayer;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: theme.goldAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: theme.goldAccent.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  next != null ? next.type.iconEmoji : '⏳',
                                  style: const TextStyle(fontSize: 18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    state.headerPhrasing(cityName),
                                    style: TextStyle(
                                      fontSize: 13.0,
                                      fontWeight: FontWeight.bold,
                                      color: theme.goldAccent,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            state.formattedCountdown,
                            style: TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.bold,
                              color: theme.goldAccent,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  loading: () => const SizedBox(height: 40, child: Center(child: CircularProgressIndicator())),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 14.0),

                // Horizontal Timeline Chips
                prayerStateAsync.when(
                  data: (state) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: state.items.map((item) {
                          final timeFormatted = formatPrayerTime(item.time);

                          return Container(
                            margin: const EdgeInsets.only(left: 8.0),
                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                            decoration: BoxDecoration(
                              color: item.isCurrent
                                  ? theme.goldAccent
                                  : (item.isNext
                                      ? theme.goldAccent.withValues(alpha: 0.15)
                                      : theme.backgroundColor),
                              borderRadius: BorderRadius.circular(12.0),
                              border: Border.all(
                                color: item.isCurrent || item.isNext
                                    ? theme.goldAccent
                                    : theme.borderColor,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  item.type.shortNameArabic,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.bold,
                                    color: item.isCurrent ? Colors.white : theme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  timeFormatted,
                                  style: TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: item.isCurrent ? FontWeight.bold : FontWeight.normal,
                                    color: item.isCurrent ? Colors.white : theme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
