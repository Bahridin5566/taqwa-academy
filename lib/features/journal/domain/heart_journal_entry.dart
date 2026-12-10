enum HeartJournalEntryType { developmentReflection, topicReflection, free }

enum HeartJournalFilter { all, reflections, materialNotes }

enum HeartJournalListItemKind {
  developmentReflection,
  materialNote,
  topicReflection,
  freeEntry,
}

class HeartJournalStoredEntry {
  const HeartJournalStoredEntry({
    required this.id,
    required this.entryType,
    required this.answer,
    required this.createdAt,
    required this.updatedAt,
    required this.locale,
    this.reflectionDate,
    this.goalId,
    this.practiceId,
    this.promptId,
    this.topicId,
    this.sourceTitle,
    this.blockId,
    this.questionId,
    this.questionText,
    this.title,
  });

  final String id;
  final HeartJournalEntryType entryType;
  final String answer;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String locale;
  final DateTime? reflectionDate;
  final String? goalId;
  final String? practiceId;
  final String? promptId;
  final String? topicId;
  final String? sourceTitle;
  final String? blockId;
  final String? questionId;
  final String? questionText;
  final String? title;

  HeartJournalStoredEntry copyWith({
    String? answer,
    DateTime? updatedAt,
    String? title,
    bool replaceTitle = false,
  }) {
    return HeartJournalStoredEntry(
      id: id,
      entryType: entryType,
      answer: answer ?? this.answer,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      locale: locale,
      reflectionDate: reflectionDate,
      goalId: goalId,
      practiceId: practiceId,
      promptId: promptId,
      topicId: topicId,
      sourceTitle: sourceTitle,
      blockId: blockId,
      questionId: questionId,
      questionText: questionText,
      title: replaceTitle ? title : (title ?? this.title),
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'entry_type': entryType.name,
    'answer': answer,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'locale': locale,
    'reflection_date': reflectionDate?.toIso8601String(),
    'goal_id': goalId,
    'practice_id': practiceId,
    'prompt_id': promptId,
    'topic_id': topicId,
    'source_title': sourceTitle,
    'block_id': blockId,
    'question_id': questionId,
    'question_text': questionText,
    'title': title,
  };

  factory HeartJournalStoredEntry.fromMap(Map<String, Object?> map) {
    return HeartJournalStoredEntry(
      id: map['id'] as String,
      entryType: HeartJournalEntryType.values.byName(
        map['entry_type'] as String,
      ),
      answer: map['answer'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      locale: map['locale'] as String,
      reflectionDate:
          map['reflection_date'] == null
              ? null
              : DateTime.parse(map['reflection_date'] as String),
      goalId: map['goal_id'] as String?,
      practiceId: map['practice_id'] as String?,
      promptId: map['prompt_id'] as String?,
      topicId: map['topic_id'] as String?,
      sourceTitle: map['source_title'] as String?,
      blockId: map['block_id'] as String?,
      questionId: map['question_id'] as String?,
      questionText: map['question_text'] as String?,
      title: map['title'] as String?,
    );
  }
}
