import 'package:dio/dio.dart';

import '../../../../core/constant/api_endpoints.dart';
import '../../../../core/constant/errors/failures.dart';
import '../../../../core/constant/network/dio_client.dart';
import '../models/article.dart';

class NewsApiRemote {
  final Dio dio;

  NewsApiRemote(DioClient client) : dio = client.dio;

  // ---------------- CACHE ----------------
  final Map<String, _CacheEntry> _cache = {};
  final Duration cacheDuration = const Duration(minutes: 10);

  bool _isValid(String key) {
    final entry = _cache[key];
    if (entry == null) return false;

    return DateTime.now().difference(entry.time) < cacheDuration;
  }

  List<Article>? _getCache(String key) {
    if (_isValid(key)) {
      return _cache[key]?.data;
    }
    return null;
  }

  void _setCache(String key, List<Article> data) {
    _cache[key] = _CacheEntry(
      data: data,
      time: DateTime.now(),
    );
  }

  // ---------------- API METHODS ----------------

  Future<List<Article>> fetchTopHeadlines() async {
    const cacheKey = "top_headlines";

    final cached = _getCache(cacheKey);
    if (cached != null) return cached;

    try {
      final res = await dio.get(ApiEndpoints.topHeadlines);

      final List data = res.data['articles'] ?? [];
      final articles = data.map((e) => Article.fromMap(e)).toList();

      _setCache(cacheKey, articles);

      return articles;
    } on DioException catch (e) {
      throw Failure(e.message ?? 'Network error');
    }
  }

  Future<List<Article>> fetchWsj() async {
    const cacheKey = "wsj";

    final cached = _getCache(cacheKey);
    if (cached != null) return cached;

    try {
      final res = await dio.get(ApiEndpoints.wsj);

      final List data = res.data['articles'] ?? [];
      final articles = data.map((e) => Article.fromMap(e)).toList();

      _setCache(cacheKey, articles);

      return articles;
    } on DioException catch (e) {
      throw Failure(
        e.response?.data.toString() ??
            e.message ??
            'Network error',
      );
    }
  }
}

// ---------------- CACHE MODEL ----------------

class _CacheEntry {
  final List<Article> data;
  final DateTime time;

  _CacheEntry({
    required this.data,
    required this.time,
  });
}