import '../../data/models/article.dart';
import '../../data/sources/bookmarks_local.dart';

class ToggleBookmark {
  final BookmarksLocal local;
  ToggleBookmark(this.local);

  Future<void> call(Article a) => local.toggle(a);
}
