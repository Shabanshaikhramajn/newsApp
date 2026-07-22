import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/article.dart';
import '../../../auth/data/auth_local.dart';

class BookmarksLocal {

  Future<Box<Map>> _getBox() async {
    final (_, email) = await AuthLocal().status();

    final boxName = 'bookmarks_${email ?? "guest"}';

    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<Map>(boxName);
    }

    return Hive.box<Map>(boxName);
  }
  Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }

  Future<List<Article>> getAll() async {
    final box = await _getBox();

    return box.values
        .map((m) => Article.fromMap(Map<String, dynamic>.from(m)))
        .toList();
  }

  Future<bool> isBookmarked(String id) async {
    final box = await _getBox();

    return box.containsKey(id);
  }

  Future<void> toggle(Article a) async {
    final box = await _getBox();

    if (box.containsKey(a.id)) {
      await box.delete(a.id);
    } else {
      await box.put(a.id, a.toMap());
    }
  }

  Future<void> remove(String id) async {
    final box = await _getBox();

    await box.delete(id);
  }
}