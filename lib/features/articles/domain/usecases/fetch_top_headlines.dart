import '../../data/models/article.dart';
import '../../data/sources/newsapi_remote.dart';

class FetchTopHeadlines {
  final NewsApiRemote remote;
  FetchTopHeadlines(this.remote);
  Future<List<Article>> call() => remote.fetchTopHeadlines();
}
