import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constant/network/dio_client.dart';
import '../../articles/data/models/article.dart';
import '../../articles/data/sources/newsapi_remote.dart';
import '../../../core/constant/errors/failures.dart';

/// API KEY (optional use)
final apiKeyProvider = Provider<String>(
      (_) => const String.fromEnvironment(
    'NEWSAPI_KEY',
    defaultValue: 'YOUR_KEY',
  ),
);

/// Dio client
final dioProvider = Provider<DioClient>((ref) => DioClient());

/// Remote API source
final remoteProvider = Provider<NewsApiRemote>((ref) {
  return NewsApiRemote(ref.watch(dioProvider));
});

/// Headlines provider
final headlinesProvider = FutureProvider<List<Article>>((ref) async {
  try {
    final remote = ref.watch(remoteProvider);
    return await remote.fetchTopHeadlines();
  } catch (e) {
    throw Failure(e.toString());
  }
});