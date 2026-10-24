import 'package:flutter/material.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/calendar/hijri_calendar_service.dart';

class OccasionBannerCard extends StatelessWidget {
  final IslamicOccasion occasion;
  final VoidCallback? onTap;

  const OccasionBannerCard({
    super.key,
    required this.occasion,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final isCelebration = occasion.isCelebration;

    final Color accentBorderColor = isCelebration
        ? const Color(0xFF10B981).withValues(alpha: 0.35)
        : const Color(0xFF52525B);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: accentBorderColor,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isCelebration
                ? const Color(0xFF10B981).withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.0),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              children: [
                // Occasion Icon Badge (Black Flag 🏴 for Wafat/Martyrdom)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isCelebration
                        ? const Color(0xFF10B981).withValues(alpha: 0.15)
                        : const Color(0xFF18181B),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCelebration
                          ? const Color(0xFF10B981).withValues(alpha: 0.4)
                          : const Color(0xFF71717A),
                      width: 1.0,
                    ),
                  ),
                  child: Center(
                    child: isCelebration
                        ? const Icon(Icons.celebration_rounded, color: Color(0xFF10B981), size: 22)
                        : const Text('🏴', style: TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 12.0),

                // Occasion Texts
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: isCelebration
                                  ? const Color(0xFF10B981).withValues(alpha: 0.12)
                                  : const Color(0xFF27272A).withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(6.0),
                              border: Border.all(
                                color: isCelebration
                                    ? const Color(0xFF10B981).withValues(alpha: 0.25)
                                    : const Color(0xFF52525B),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              isCelebration ? 'مناسبة ولادة / فرحة 🌸' : 'ذكرى شهادة / حزن 🏴',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.bold,
                                color: isCelebration ? const Color(0xFF10B981) : Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6.0),
                          Text(
                            'تقويم الهادي',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: theme.textSecondary.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        occasion.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        occasion.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.0,
                          color: theme.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 4.0),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13.0,
                  color: theme.textSecondary.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
