import 'package:equatable/equatable.dart';

class Article extends Equatable {
  final String id; // stable id derived from url
  final String title;
  final String? description;
  final String? url;
  final String? imageUrl;
  final DateTime? publishedAt;
  final String? sourceName;
  final String? content;

  const Article({
    required this.id,
    required this.title,
    this.description,
    this.url,
    this.imageUrl,
    this.publishedAt,
    this.sourceName,
    this.content,
  });

  factory Article.fromMap(Map<String, dynamic> m) {
    final url = m['url'] as String?;
    return Article(
      id: url ?? m['title'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: m['title'] ?? 'Untitled',
      description: m['description'],
      url: url,
      imageUrl: m['urlToImage'],
      publishedAt: m['publishedAt'] != null ? DateTime.tryParse(m['publishedAt']) : null,
      sourceName: m['source']?['name'],
      content: m['content'],
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'url': url,
    'urlToImage': imageUrl,
    'publishedAt': publishedAt?.toIso8601String(),
    'source': {'name': sourceName},
    'content': content,
  };

  @override
  List<Object?> get props => [id, title, url];
}
