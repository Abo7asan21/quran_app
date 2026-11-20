import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../data/authors.dart';
import '../../domain/models/research_article.dart';
import '../providers/research_providers.dart';

class ResearchArticleCard extends ConsumerWidget {
  final ResearchArticle article;
  final bool isGrid;

  const ResearchArticleCard({
    super.key,
    required this.article,
    this.isGrid = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final isBookmarked =
        ref.watch(bookmarkedArticlesProvider).contains(article.id);

    return InkWell(
      onTap: () => context.push('/research/${article.id}'),
      borderRadius: BorderRadius.circular(16),
      child: isGrid
          ? _buildGridCard(context, theme, ref, isBookmarked)
          : _buildListCard(context, theme, ref, isBookmarked),
    );
  }

  Widget _buildImage(double height, {BoxFit fit = BoxFit.cover}) {
    final scholar = ScholarAuthor.findByName(article.author);
    final imgUrl = (article.imageUrl != null && article.imageUrl!.isNotEmpty)
        ? article.imageUrl
        : scholar.avatarUrl;

    if (imgUrl != null && imgUrl.isNotEmpty) {
      if (imgUrl.startsWith('assets/')) {
        return Image.asset(
          imgUrl,
          height: height,
          width: double.infinity,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildPlaceholder(height),
        );
      } else if (imgUrl.startsWith('http')) {
        return Image.network(
          imgUrl,
          height: height,
          width: double.infinity,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildPlaceholder(height),
        );
      } else if (File(imgUrl).existsSync()) {
        return Image.file(
          File(imgUrl),
          height: height,
          width: double.infinity,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildPlaceholder(height),
        );
      }
    }
    return _buildPlaceholder(height);
  }

  Widget _buildPlaceholder(double height) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E242B), Color(0xFF13171C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.school_rounded,
          color: Color(0xFFD4AF37),
          size: 40,
        ),
      ),
    );
  }

  Widget _buildGridCard(
    BuildContext context,
    QuranThemeExtension theme,
    WidgetRef ref,
    bool isBookmarked,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Card Header Image
          Stack(
            children: [
              _buildImage(135),
              // Category tag pill
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: theme.goldAccent.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    article.category,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.goldAccent,
                    ),
                  ),
                ),
              ),
              // Bookmark toggle button
              Positioned(
                top: 6,
                left: 6,
                child: IconButton(
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isBookmarked ? theme.goldAccent : Colors.white70,
                    size: 22,
                  ),
                  onPressed: () {
                    ref
                        .read(bookmarkedArticlesProvider.notifier)
                        .toggleBookmark(article.id);
                  },
                ),
              ),
            ],
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.textPrimary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.school_rounded,
                      size: 14,
                      color: theme.goldAccent,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${article.author}${article.date != null ? " · ${article.date}" : ""}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.schedule_rounded,
                        size: 14, color: theme.goldAccent),
                    const SizedBox(width: 4),
                    Text(
                      'قراءة ${article.readingTimeMinutes} دقيقة',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.goldAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (article.linkedVerses.isNotEmpty) ...[
                      Icon(Icons.auto_stories_outlined,
                          size: 14, color: theme.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${article.linkedVerses.length} آيات',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListCard(
    BuildContext context,
    QuranThemeExtension theme,
    WidgetRef ref,
    bool isBookmarked,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail image
          SizedBox(
            width: 110,
            height: 110,
            child: _buildImage(110),
          ),
          // Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: theme.goldAccent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          article.category,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked
                              ? theme.goldAccent
                              : theme.textSecondary,
                          size: 18,
                        ),
                        onPressed: () {
                          ref
                              .read(bookmarkedArticlesProvider.notifier)
                              .toggleBookmark(article.id);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.school_rounded,
                        size: 13,
                        color: theme.goldAccent,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${article.author}${article.date != null ? " · ${article.date}" : ""}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
