import '../entities/bookmark.dart';

abstract class BookmarkRepository {
  Stream<List<Bookmark>> watchAllBookmarks();
  Future<List<Bookmark>> getAllBookmarks();
  Future<bool> isBookmarked(int surahNumber, int ayahNumber);
  Future<void> toggleBookmark(int surahNumber, int ayahNumber);
  Future<void> addBookmark(int surahNumber, int ayahNumber);
  Future<void> removeBookmark(int surahNumber, int ayahNumber);
}
