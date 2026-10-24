import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/prayer/prayer_offsets_notifier.dart';
import '../../../../core/prayer/prayer_time_item.dart';

class PrayerCalibrationWidget extends ConsumerWidget {
  const PrayerCalibrationWidget({super.key});

  static const activeCalibrationTypes = [
    PrayerType.fajr,
    PrayerType.sunrise,
    PrayerType.dhuhr,
    PrayerType.sunset,
    PrayerType.maghrib,
    PrayerType.midnight,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final offsets = ref.watch(prayerOffsetsProvider);
    final notifier = ref.read(prayerOffsetsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Intro Card
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: theme.borderColor),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
                child: Icon(Icons.tune_rounded, color: theme.goldAccent),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التعديل اليدوي بالدقائق (معايرة التوقيت)',
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      'يمكنك تقديم أو تأخير أي وقت بالدقائق لمطابقة تقويم مسجدك المحلي أو مدينتك بدقة 100%.',
                      style: TextStyle(
                        fontSize: 12.0,
                        color: theme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16.0),

        // Offset List for the 6 Active Items
        ...activeCalibrationTypes.map((type) {
          final currentOffset = offsets[type] ?? 0;

          return Container(
            margin: const EdgeInsets.only(bottom: 10.0),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: theme.borderColor),
            ),
            child: Row(
              children: [
                Text(
                  type.iconEmoji,
                  style: const TextStyle(fontSize: 22.0),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    type.nameArabic,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
                // Decrement Button (-)
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.borderColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.remove_rounded, size: 18, color: theme.textPrimary),
                  ),
                  onPressed: () {
                    notifier.setOffset(type, currentOffset - 1);
                  },
                ),
                // Offset Display Badge
                Container(
                  width: 54,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: currentOffset == 0
                        ? theme.backgroundColor
                        : (currentOffset > 0 ? Colors.green.withValues(alpha: 0.15) : Colors.orange.withValues(alpha: 0.15)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: currentOffset == 0
                          ? theme.borderColor
                          : (currentOffset > 0 ? Colors.green : Colors.orange),
                    ),
                  ),
                  child: Text(
                    currentOffset > 0 ? '+$currentOffset د' : (currentOffset < 0 ? '$currentOffset د' : '0 د'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: currentOffset == 0
                          ? theme.textSecondary
                          : (currentOffset > 0 ? Colors.green : Colors.orange),
                    ),
                  ),
                ),
                // Increment Button (+)
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: theme.borderColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.add_rounded, size: 18, color: theme.textPrimary),
                  ),
                  onPressed: () {
                    notifier.setOffset(type, currentOffset + 1);
                  },
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 16.0),

        // Reset Button
        OutlinedButton.icon(
          onPressed: () {
            notifier.resetOffsets();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تمت إعادة ضبط التعديلات اليدوية إلى 0')),
            );
          },
          icon: const Icon(Icons.refresh_rounded, color: Colors.orange, size: 20),
          label: const Text(
            'إعادة ضبط جميع التعديلات اليدوية',
            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.orange),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }
}
