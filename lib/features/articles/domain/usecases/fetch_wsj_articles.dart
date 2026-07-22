import '../../data/models/article.dart';
import '../../data/sources/newsapi_remote.dart';

class FetchWsjArticles {
  final NewsApiRemote remote;
  FetchWsjArticles(this.remote);
  Future<List<Article>> call() => remote.fetchWsj();
}
