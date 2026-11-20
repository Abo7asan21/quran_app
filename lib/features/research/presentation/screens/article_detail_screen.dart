import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../domain/models/research_article.dart';
import '../providers/research_providers.dart';
import '../widgets/verse_reference_chip.dart';

class ArticleDetailScreen extends ConsumerWidget {
  final String articleId;

  const ArticleDetailScreen({
    super.key,
    required this.articleId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final articleAsync = ref.watch(articleDetailProvider(articleId));
    final fontSize = ref.watch(researchFontSizeProvider);
    final isBookmarked = ref.watch(bookmarkedArticlesProvider).contains(articleId);

    return articleAsync.when(
      data: (article) {
        if (article == null) {
          return Scaffold(
            backgroundColor: theme.backgroundColor,
            appBar: AppBar(
              title: const Text('بحث'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(child: Text('لم يتم العثور على البحث المطلوب')),
          );
        }

        return Scaffold(
          backgroundColor: theme.backgroundColor,
          appBar: AppBar(
            title: Text(
              'بحث',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.goldAccent,
              ),
            ),
            centerTitle: true,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.goldAccent),
              onPressed: () => context.pop(),
            ),
            actions: [
              // Font Size Scaler: A-
              IconButton(
                tooltip: 'تصغير الخط',
                icon: const Icon(Icons.text_decrease_rounded),
                onPressed: () {
                  if (fontSize > 14.0) {
                    ref.read(researchFontSizeProvider.notifier).state = fontSize - 2.0;
                  }
                },
              ),
              // Font Size Scaler: A+
              IconButton(
                tooltip: 'تكبير الخط',
                icon: const Icon(Icons.text_increase_rounded),
                onPressed: () {
                  if (fontSize < 30.0) {
                    ref.read(researchFontSizeProvider.notifier).state = fontSize + 2.0;
                  }
                },
              ),
              // Bookmark toggle
              IconButton(
                tooltip: isBookmarked ? 'إزالة من المحفوظات' : 'حفظ البحث',
                icon: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isBookmarked ? theme.goldAccent : null,
                ),
                onPressed: () {
                  ref.read(bookmarkedArticlesProvider.notifier).toggleBookmark(article.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isBookmarked ? 'تمت إزالة البحث من المحفوظات' : 'تم حفظ البحث بنجاح',
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
              // Copy text
              IconButton(
                tooltip: 'نسخ النص',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () {
                  Clipboard.setData(ClipboardData(
                    text: '${article.title}\n\n${article.content}\n\n${article.source ?? ""}',
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ نص البحث إلى الحافظة'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              // Share article
              IconButton(
                tooltip: 'مشاركة',
                icon: const Icon(Icons.share_rounded),
                onPressed: () {
                  Share.share(
                    '${article.title}\n${article.author}\n\n${article.content}\n\n${article.source ?? ""}',
                    subject: article.title,
                  );
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner Image (Photo of Author / Sheikh Sanqoor)
                _buildHeaderBanner(article),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Tag Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: theme.goldAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.goldAccent.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          article.category,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Article Title
                      Text(
                        article.title,
                        style: GoogleFonts.amiri(
                          fontSize: fontSize + 6.0,
                          fontWeight: FontWeight.bold,
                          color: theme.textPrimary,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Author & Date
                      Text(
                        '${article.author}${article.date != null ? " · ${article.date}" : ""}',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 16),
                      Divider(color: theme.borderColor),
                      const SizedBox(height: 16),

                      // Article Text Content
                      SelectableText(
                        article.content,
                        style: GoogleFonts.amiri(
                          fontSize: fontSize,
                          color: theme.textPrimary,
                          height: 2.0,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Interactive Linked Quran Verses
                      if (article.linkedVerses.isNotEmpty) ...[
                        Text(
                          'الآيات القرآنية المستشهد بها:',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.goldAccent,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: article.linkedVerses
                              .map((refStr) => VerseReferenceChip(verseRef: refStr))
                              .toList(),
                        ),
                        const SizedBox(height: 28),
                      ],

                      // Source Banner
                      if (article.source != null && article.source!.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.borderColor),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.verified_rounded, color: theme.goldAccent, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'المصدر: ${article.source!}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: theme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: AppBar(title: const Text('بحث')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: theme.backgroundColor,
        appBar: AppBar(title: const Text('بحث')),
        body: Center(child: Text('حدث خطأ: $err')),
      ),
    );
  }

  Widget _buildHeaderBanner(ResearchArticle article) {
    final imgUrl = article.imageUrl;
    if (imgUrl != null && imgUrl.isNotEmpty) {
      if (imgUrl.startsWith('assets/')) {
        return Image.asset(
          imgUrl,
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        );
      } else if (imgUrl.startsWith('http')) {
        return Image.network(
          imgUrl,
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        );
      } else if (File(imgUrl).existsSync()) {
        return Image.file(
          File(imgUrl),
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        );
      }
    }
    return const SizedBox.shrink();
  }
}
