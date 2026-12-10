class LearningNote {
  const LearningNote({
    this.id,
    required this.positionId,
    required this.positionTitle,
    required this.text,
    required this.createdAt,
    this.updatedAt,
    this.blockIndex,
  });

  final int? id;
  final String positionId;
  final String positionTitle;
  final String text;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int? blockIndex;

  LearningNote copyWith({
    int? id,
    String? positionId,
    String? positionTitle,
    String? text,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? blockIndex,
  }) {
    return LearningNote(
      id: id ?? this.id,
      positionId: positionId ?? this.positionId,
      positionTitle: positionTitle ?? this.positionTitle,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      blockIndex: blockIndex ?? this.blockIndex,
    );
  }

  /// Existing database column names are retained for a lossless migration.
  factory LearningNote.fromMap(Map<String, Object?> map) {
    return LearningNote(
      id: map['id'] as int?,
      positionId: map['chapter_id'] as String,
      positionTitle: map['chapter_title'] as String,
      text: map['text'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt:
          map['updated_at'] == null
              ? null
              : DateTime.parse(map['updated_at'] as String),
      blockIndex: map['block_index'] as int?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'chapter_id': positionId,
      'chapter_title': positionTitle,
      'text': text,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'block_index': blockIndex,
    };
  }
}
