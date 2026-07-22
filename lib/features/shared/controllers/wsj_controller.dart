import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constant/errors/failures.dart';
import '../../articles/data/models/article.dart';
import '../../articles/data/sources/newsapi_remote.dart';
import '../../../core/errors/failures.dart';
import 'articles_controller.dart';

// final wsjProvider = FutureProvider<List<Article>>((ref) async {
//   try {
//     return await ref.watch(remoteProvider).fetchWsj();
//   } catch (e) {
//     throw Failure(e.toString());
//   }
// });
final wsjProvider = FutureProvider<List<Article>>((ref) async {
  return await ref.watch(remoteProvider).fetchWsj();
});