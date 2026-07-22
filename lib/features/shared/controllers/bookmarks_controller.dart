import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../articles/data/models/article.dart';
import '../../articles/data/sources/bookmarks_local.dart';

final bookmarksLocalProvider = Provider<BookmarksLocal>((ref) {
  return BookmarksLocal();
});

final bookmarksProvider = FutureProvider<List<Article>>((ref) async {
  return ref.watch(bookmarksLocalProvider).getAll();
});

final isBookmarkedProvider = FutureProvider.family<bool, String>((ref, id) async {
  return ref.watch(bookmarksLocalProvider).isBookmarked(id);
});

final toggleBookmarkProvider = FutureProvider.family<void, Article>((ref, a) async {
  await ref.watch(bookmarksLocalProvider).toggle(a);
  ref.invalidate(bookmarksProvider);
  ref.invalidate(isBookmarkedProvider(a.id));
});