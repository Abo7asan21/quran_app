class ResearchArticle {
  final String id;
  final String title;
  final String category;
  final String author;
  final String? date;
  final String? source;
  final String content;
  final String? imageUrl;
  final List<String> linkedVerses;

  const ResearchArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    this.date,
    this.source,
    required this.content,
    this.imageUrl,
    this.linkedVerses = const [],
  });

  factory ResearchArticle.fromMap(Map<String, dynamic> map) {
    final versesStr = map['linked_verses'] as String?;
    final verses = versesStr != null && versesStr.isNotEmpty
        ? versesStr
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : <String>[];

    return ResearchArticle(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      author: map['author'] as String,
      date: map['date'] as String?,
      source: map['source'] as String?,
      content: map['content'] as String,
      imageUrl: map['image_url'] as String?,
      linkedVerses: verses,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'author': author,
      'date': date,
      'source': source,
      'content': content,
      'image_url': imageUrl,
      'linked_verses': linkedVerses.join(','),
    };
  }

  int get readingTimeMinutes {
    final words = content.trim().split(RegExp(r'\s+')).length;
    final minutes = (words / 150).ceil();
    return minutes < 1 ? 1 : minutes;
  }
}
