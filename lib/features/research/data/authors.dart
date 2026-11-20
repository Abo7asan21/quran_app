/// Model representing an authorized or recognized Islamic scholar / researcher.
class ScholarAuthor {
  final String id;
  final String name;
  final String title;
  final String? avatarUrl;
  final String? bio;
  final String? defaultSource;

  const ScholarAuthor({
    required this.id,
    required this.name,
    required this.title,
    this.avatarUrl,
    this.bio,
    this.defaultSource,
  });

  /// Registry of verified/authorized scholars
  static const List<ScholarAuthor> authorizedScholars = [
    ScholarAuthor(
      id: 'sheikh_sanqoor',
      name: 'سماحة الشيخ محمد صنقور',
      title: 'سماحة الشيخ',
      avatarUrl: 'assets/images/research/sheikh_sanqoor.jpg',
      bio: 'فقيه ومحقق إسلامي، رئيس حوزة الهدى للدراسات الإسلامية',
      defaultSource: 'حوزة الهدى للدراسات الإسلامية',
    ),
  ];

  /// Resolves a scholar author from author string or returns a graceful generic author.
  static ScholarAuthor findByName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return const ScholarAuthor(
        id: 'generic',
        name: 'باحث إسلامي',
        title: 'باحث إسلامي',
        avatarUrl: null,
        bio: null,
      );
    }

    final trimmed = name.trim();
    for (final scholar in authorizedScholars) {
      if (trimmed == scholar.name ||
          trimmed.contains(scholar.name) ||
          scholar.name.contains(trimmed) ||
          trimmed.contains(scholar.id)) {
        return scholar;
      }
    }

    // Dynamic fallback for any author/scholar
    return ScholarAuthor(
      id: trimmed.toLowerCase().replaceAll(RegExp(r'\s+'), '_'),
      name: trimmed,
      title: 'باحث إسلامي',
      avatarUrl: null,
      bio: null,
    );
  }
}
