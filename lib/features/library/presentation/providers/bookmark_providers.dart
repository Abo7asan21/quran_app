import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/db/user_database.dart';
import '../../data/repositories/bookmark_repository_impl.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/repositories/bookmark_repository.dart';

/// UserDatabase singleton provider
final userDatabaseProvider = Provider<UserDatabase>((ref) {
  final db = UserDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// BookmarkRepository provider
final bookmarkRepositoryProvider = Provider<BookmarkRepository>((ref) {
  final db = ref.watch(userDatabaseProvider);
  return BookmarkRepositoryImpl(db);
});

/// Reactive StreamProvider of all active bookmarks
final bookmarksStreamProvider = StreamProvider<List<Bookmark>>((ref) {
  final repository = ref.watch(bookmarkRepositoryProvider);
  return repository.watchAllBookmarks();
});

/// Provider checking if a specific Ayah is currently bookmarked
final isBookmarkedProvider = Provider.family<bool, (int surahNumber, int ayahNumber)>((ref, key) {
  final bookmarksAsync = ref.watch(bookmarksStreamProvider);
  return bookmarksAsync.when(
    data: (list) => list.any((b) => b.surahNumber == key.$1 && b.ayahNumber == key.$2),
    loading: () => false,
    error: (_, __) => false,
  );
});
