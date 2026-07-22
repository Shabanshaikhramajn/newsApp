import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:newsapp/features/articles/presentation/widgets/article_tile.dart';

import '../../shared/controllers/bookmarks_controller.dart';
import '../../shared/widgets/empty_view.dart';


class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: bookmarks.when(
        data: (list) {
          if (list.isEmpty) return const EmptyView(message: 'No bookmarks yet');
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 0),
            itemBuilder: (ctx, i) {
              final a = list[i];
              return Dismissible(
                key: ValueKey(a.id),
                background: Container(color: Colors.red),
                onDismissed: (_) => ref.read(toggleBookmarkProvider(a).future),
                child: ArticleTile(
                  article: a,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/home/detail', extra: a),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }
}
