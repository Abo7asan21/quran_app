import 'package:flutter/material.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../domain/entities/surah.dart';
import 'islamic_star_badge.dart';

class SurahCard extends StatelessWidget {
  final Surah surah;
  final VoidCallback? onTap;

  const SurahCard({
    super.key,
    required this.surah,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final isTablet = context.isTablet;

    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: isTablet ? 0.0 : 16.0,
        vertical: isTablet ? 0.0 : 6.0,
      ),
      color: theme.cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: BorderSide(color: theme.borderColor, width: 1.0),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
          child: Row(
            children: [
              // Surah Number inside Islamic Star Badge
              IslamicStarBadge(number: surah.number),
              const SizedBox(width: 14.0),

              // English Title & Meta Information
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.nameEnglish,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.latinStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                        color: theme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      surah.nameTranslation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.latinStyle(
                        fontSize: 13.0,
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6.0),
                    Row(
                      children: [
                        // Revelation Type Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 2.0,
                          ),
                          decoration: BoxDecoration(
                            color: theme.goldAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.0),
                          ),
                          child: Text(
                            surah.revelationTypeArabic,
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: theme.goldAccent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          '•  ${surah.ayahCount} آية',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: theme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          '•  ص ${surah.pageNumber}',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arabic Surah Name
              Text(
                surah.nameArabic,
                style: AppTypography.tafsirStyle(
                  fontSize: 22.0,
                  color: theme.textPrimary,
                ),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
