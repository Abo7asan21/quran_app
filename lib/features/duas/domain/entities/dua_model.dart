class DuaReciter {
  final String id;
  final String name;
  final String? assetPath;
  final String audioUrl;
  final bool isAvailable;

  const DuaReciter({
    required this.id,
    required this.name,
    this.assetPath,
    required this.audioUrl,
    this.isAvailable = true,
  });
}

class DuaItem {
  final String id;
  final String title;
  final String category;
  final String description;
  final List<String> paragraphs;
  final List<DuaReciter> reciters;

  const DuaItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.paragraphs,
    this.reciters = const [],
  });

  String get fullContent => paragraphs.join('\n\n');

  DuaItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    List<String>? paragraphs,
    List<DuaReciter>? reciters,
  }) {
    return DuaItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      paragraphs: paragraphs ?? this.paragraphs,
      reciters: reciters ?? this.reciters,
    );
  }
}
