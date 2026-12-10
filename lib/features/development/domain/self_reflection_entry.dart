class SelfReflectionEntry {
  const SelfReflectionEntry({
    required this.id,
    required this.date,
    required this.goalId,
    required this.promptId,
    required this.answer,
    required this.createdAt,
    required this.updatedAt,
    this.practiceId,
  });

  final String id;
  final DateTime date;
  final String goalId;
  final String? practiceId;
  final String promptId;
  final String answer;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'goalId': goalId,
    'practiceId': practiceId,
    'promptId': promptId,
    'answer': answer,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory SelfReflectionEntry.fromJson(Map<String, dynamic> json) =>
      SelfReflectionEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        goalId: json['goalId'] as String,
        practiceId: json['practiceId'] as String?,
        promptId: json['promptId'] as String,
        answer: json['answer'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  SelfReflectionEntry copyWith({String? answer, DateTime? updatedAt}) {
    return SelfReflectionEntry(
      id: id,
      date: date,
      goalId: goalId,
      practiceId: practiceId,
      promptId: promptId,
      answer: answer ?? this.answer,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
