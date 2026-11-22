import 'package:flutter/foundation.dart';
import '../../domain/models/research_article.dart';
import '../datasources/research_database_helper.dart';

class ResearchRepository {
  final ResearchDatabaseHelper _dbHelper;

  ResearchRepository({ResearchDatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? ResearchDatabaseHelper();

  /// Paginated query for articles, optionally filtered by category.
  /// Defaults to [limit = 1000] to seamlessly retrieve all available scholarly articles.
  Future<List<ResearchArticle>> getArticles({
    String? category,
    int limit = 1000,
    int offset = 0,
  }) async {
    try {
      final db = await _dbHelper.database;
      final bool filterCategory = category != null &&
          category.isNotEmpty &&
          category != 'الكل';

      final String sql = filterCategory
          ? 'SELECT * FROM articles WHERE category = ? ORDER BY date DESC, rowid ASC LIMIT ? OFFSET ?;'
          : 'SELECT * FROM articles ORDER BY date DESC, rowid ASC LIMIT ? OFFSET ?;';

      final params = filterCategory
          ? [category, limit, offset]
          : [limit, offset];

      final result = db.select(sql, params);
      return result.map((row) => ResearchArticle.fromMap(row)).toList();
    } catch (e) {
      debugPrint('[ResearchRepository] getArticles error: $e');
      return [];
    }
  }

  /// Sub-10ms full-text search using SQLite FTS5 with fallback
  Future<List<ResearchArticle>> searchArticles(String query, {int limit = 100}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return getArticles(limit: limit);
    }

    try {
      final db = await _dbHelper.database;

      // Format query for FTS5 (support prefix matching for each term)
      final terms = trimmed
          .replaceAll(RegExp(r'["\*\^]'), '')
          .split(RegExp(r'\s+'))
          .where((t) => t.isNotEmpty)
          .toList();

      if (terms.isNotEmpty) {
        final ftsExpr = terms.map((t) => '"$t"*').join(' AND ');
        try {
          const ftsSql = '''
            SELECT a.* 
            FROM articles_fts f
            JOIN articles a ON a.rowid = f.rowid
            WHERE articles_fts MATCH ?
            ORDER BY rank
            LIMIT 100;
          ''';
          final result = db.select(ftsSql, [ftsExpr]);
          if (result.isNotEmpty) {
            return result.map((row) => ResearchArticle.fromMap(row)).toList();
          }
        } catch (ftsError) {
          debugPrint('[ResearchRepository] FTS match syntax warning: $ftsError, falling back to LIKE');
        }
      }

      // Robust fallback using LIKE query
      final likePattern = '%$trimmed%';
      const likeSql = '''
        SELECT * FROM articles
        WHERE title LIKE ? OR content LIKE ? OR author LIKE ? OR category LIKE ?
        LIMIT 100;
      ''';
      final fallbackResult = db.select(likeSql, [likePattern, likePattern, likePattern, likePattern]);
      return fallbackResult.map((row) => ResearchArticle.fromMap(row)).toList();
    } catch (e) {
      debugPrint('[ResearchRepository] searchArticles error: $e');
      return [];
    }
  }

  /// Fetch a single article by its unique id
  Future<ResearchArticle?> getArticleById(String id) async {
    try {
      final db = await _dbHelper.database;
      final result = db.select(
        'SELECT * FROM articles WHERE id = ? LIMIT 1;',
        [id],
      );
      if (result.isNotEmpty) {
        return ResearchArticle.fromMap(result.first);
      }
      return null;
    } catch (e) {
      debugPrint('[ResearchRepository] getArticleById error: $e');
      return null;
    }
  }

  /// Get article count per category
  Future<Map<String, int>> getCategoryCounts() async {
    try {
      final db = await _dbHelper.database;
      final result = db.select(
        'SELECT category, COUNT(*) as count FROM articles GROUP BY category;',
      );

      final Map<String, int> counts = {};
      int total = 0;
      for (final row in result) {
        final cat = row['category'] as String;
        final count = row['count'] as int;
        counts[cat] = count;
        total += count;
      }
      counts['الكل'] = total;
      return counts;
    } catch (e) {
      debugPrint('[ResearchRepository] getCategoryCounts error: $e');
      return {'الكل': 0};
    }
  }
}
