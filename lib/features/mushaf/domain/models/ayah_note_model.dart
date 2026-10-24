class AyahNoteModel {
  final String id;
  final int surahNumber;
  final int ayahNumber;
  final String noteText;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AyahNoteModel({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.noteText,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'noteText': noteText,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory AyahNoteModel.fromJson(Map<String, dynamic> json) {
    return AyahNoteModel(
      id: json['id'] as String,
      surahNumber: json['surahNumber'] as int,
      ayahNumber: json['ayahNumber'] as int,
      noteText: json['noteText'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  AyahNoteModel copyWith({
    String? noteText,
    DateTime? updatedAt,
  }) {
    return AyahNoteModel(
      id: id,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      noteText: noteText ?? this.noteText,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
