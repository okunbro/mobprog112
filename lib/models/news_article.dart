class NewsArticle {
  final String title;
  final String sourceName;
  final String url;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.title,
    required this.sourceName,
    required this.url,
    required this.publishedAt,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    final source = Map<String, dynamic>.from(json['source'] ?? {});

    return NewsArticle(
      title: json['title']?.toString() ?? 'No title',
      sourceName: source['name']?.toString() ?? 'Unknown source',
      url: json['url']?.toString() ?? '',
      publishedAt: DateTime.tryParse(json['publishedAt']?.toString() ?? ''),
    );
  }
}