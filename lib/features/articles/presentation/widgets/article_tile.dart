import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../data/models/article.dart';
import 'package:intl/intl.dart';

class ArticleTile extends StatelessWidget {
  const ArticleTile({super.key, required this.article, required this.onTap, required this.trailing});
  final Article article;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final date = article.publishedAt != null ? DateFormat.yMMMd().format(article.publishedAt!) : '';
    return ListTile(
      leading: article.imageUrl != null
          ? ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: CachedNetworkImage(
          imageUrl: article.imageUrl!,
          width: 64, height: 64, fit: BoxFit.cover,
          placeholder: (_, __) => const SizedBox(width: 64, height: 64, child: ColoredBox(color: Colors.black12)),
          errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported),
        ),
      )
          : const SizedBox(width: 64, height: 64, child: Icon(Icons.image)),
      title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text('${article.sourceName ?? ''}  ${date}'),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
