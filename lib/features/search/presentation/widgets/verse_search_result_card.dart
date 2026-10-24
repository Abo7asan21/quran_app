import 'package:flutter/material.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/utils/arabic_search_normalizer.dart';

class VerseSearchResultCard extends StatelessWidget {
  final VerseSearchResult result;
  final String searchQuery;
  final VoidCallback onTap;

  const VerseSearchResultCard({
    super.key,
    required this.result,
    required this.searchQuery,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(
          color: theme.borderColor.withValues(alpha: 0.7),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.0),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Top Header: Surah Name & Ayah Number
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                        decoration: BoxDecoration(
                          color: theme.goldAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(
                            color: theme.goldAccent.withValues(alpha: 0.3),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 14.0,
                              color: theme.goldAccent,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              'سورة ${result.surahNameArabic}',
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.bold,
                                color: theme.goldAccent,
                              ),
                            ),
                            Text(
                              ' : آية ${result.ayahNumber}',
                              style: TextStyle(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: theme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        'صفحة ${result.pageNumber}',
                        style: TextStyle(
                          fontSize: 11.0,
                          color: theme.textSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),

                  // Forward Icon Indicator
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14.0,
                    color: theme.textSecondary.withValues(alpha: 0.6),
                  ),
                ],
              ),

              const SizedBox(height: 12.0),

              // Uthmani Verse Text Snippet with Gold Keyword Highlighting
              RichText(
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
                text: ArabicSearchNormalizer.buildHighlightedTextSpan(
                  textUthmani: result.textUthmani,
                  searchQuery: searchQuery,
                  highlightColor: theme.goldAccent,
                  baseStyle: AppTypography.uthmaniStyle(
                    fontSize: 20.0,
                    color: theme.textPrimary,
                    height: 1.8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
