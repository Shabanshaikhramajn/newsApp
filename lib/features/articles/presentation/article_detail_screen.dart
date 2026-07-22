import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/controllers/bookmarks_controller.dart';
import '../data/models/article.dart';

class ArticleDetailScreen extends ConsumerWidget {
   ArticleDetailScreen({super.key, required this.article});
  final Article article;
  final descriptionExpandedProvider =
  StateProvider.autoDispose<bool>((ref) => false);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = article;
    if (a == null) {
      return const Scaffold(body: Center(child: Text('Open WSJ from menu'))); // placeholder if none passed
    }

    final isBm = ref.watch(isBookmarkedProvider(a.id)).maybeWhen(data: (v) => v, orElse: () => false);
    final isExpanded = ref.watch(descriptionExpandedProvider);
    return Scaffold(
      appBar: AppBar(title: Text(a.sourceName ?? 'Article')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (a.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(a.imageUrl!, height: 200, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          Text(a.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (a.description != null)
            Text(
              a.description!,
              maxLines: isExpanded ? null : 3,
              overflow:
              isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
          const SizedBox(height: 12),
          if (a.url != null)
            FilledButton(
              onPressed: () => launchUrl(Uri.parse(a.url!), mode: LaunchMode.externalApplication),
              child: const Text('Read more'),
            ),
          TextButton(
            onPressed: () {
              ref.read(descriptionExpandedProvider.notifier).state =
              !isExpanded;
            },
            child: Text(
              isExpanded ? 'Show Less' : 'Show More',
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final local = ref.read(bookmarksLocalProvider);

          final isSaved = await local.isBookmarked(a.id);

          if (isSaved) {
            await local.remove(a.id);
          } else {
            await local.toggle(a);
          }

          ref.invalidate(isBookmarkedProvider(a.id));
          ref.invalidate(bookmarksProvider);
        },

        child: Icon(
          isBm
              ? Icons.bookmark
              : Icons.bookmark_border,
        ),
      ),
    );
  }
}
