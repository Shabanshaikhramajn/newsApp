import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/controllers/wsj_controller.dart';
import 'widgets/article_tile.dart';

class WsjScreen extends ConsumerWidget {
  const WsjScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wsjNews = ref.watch(wsjProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wall Street Journal'),
      ),
      body: wsjNews.when(
        loading: () =>
        const Center(child: CircularProgressIndicator()),

        error: (e, _) =>
            Center(child: Text(e.toString())),

        data: (articles) {
          if (articles.isEmpty) {
            return const Center(
              child: Text('No WSJ news found'),
            );
          }

          return ListView.builder(
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];

              return ArticleTile(
                article: article,
                trailing: const SizedBox.shrink(),
                onTap: () {
                  context.push(
                    '/home/detail',
                    extra: article,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}