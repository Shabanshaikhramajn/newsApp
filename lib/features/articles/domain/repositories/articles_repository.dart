import '../../data/models/article.dart';

abstract class ArticlesRepository {
  Future<List<Article>> topHeadlines();
  Future<List<Article>> wsj();
  Future<void> toggleBookmark(Article a);
  Future<List<Article>> bookmarks();
  Future<bool> isBookmarked(String id);
}
