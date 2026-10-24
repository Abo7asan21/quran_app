import 'package:drift/drift.dart';
import '../../../../core/db/user_database.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/repositories/bookmark_repository.dart';

class BookmarkRepositoryImpl implements BookmarkRepository {
  final UserDatabase db;

  BookmarkRepositoryImpl(this.db);

  @override
  Stream<List<Bookmark>> watchAllBookmarks() {
    final query = db.select(db.bookmarks)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().map((rows) => rows.map(_mapToEntity).toList());
  }

  @override
  Future<List<Bookmark>> getAllBookmarks() async {
    final query = db.select(db.bookmarks)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rows = await query.get();
    return rows.map(_mapToEntity).toList();
  }

  @override
  Future<bool> isBookmarked(int surahNumber, int ayahNumber) async {
    final query = db.select(db.bookmarks)
      ..where((t) => t.surahNumber.equals(surahNumber) & t.ayahNumber.equals(ayahNumber));
    final match = await query.getSingleOrNull();
    return match != null;
  }

  @override
  Future<void> toggleBookmark(int surahNumber, int ayahNumber) async {
    final exists = await isBookmarked(surahNumber, ayahNumber);
    if (exists) {
      await removeBookmark(surahNumber, ayahNumber);
    } else {
      await addBookmark(surahNumber, ayahNumber);
    }
  }

  @override
  Future<void> addBookmark(int surahNumber, int ayahNumber) async {
    final exists = await isBookmarked(surahNumber, ayahNumber);
    if (!exists) {
      await db.into(db.bookmarks).insert(
            BookmarksCompanion.insert(
              surahNumber: surahNumber,
              ayahNumber: ayahNumber,
            ),
          );
    }
  }

  @override
  Future<void> removeBookmark(int surahNumber, int ayahNumber) async {
    final statement = db.delete(db.bookmarks)
      ..where((t) => t.surahNumber.equals(surahNumber) & t.ayahNumber.equals(ayahNumber));
    await statement.go();
  }

  Bookmark _mapToEntity(BookmarkData data) {
    return Bookmark(
      id: data.id,
      surahNumber: data.surahNumber,
      ayahNumber: data.ayahNumber,
      createdAt: data.createdAt,
    );
  }
}
