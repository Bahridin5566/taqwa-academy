class HabitEntry {
  const HabitEntry({
    required this.habitId,
    required this.title,
    required this.date,
    required this.completed,
    this.note = '',
    this.streak = 0,
    this.relatedGoalId,
  });

  final String habitId;
  final String title;
  final DateTime date;
  final bool completed;
  final String note;
  final int streak;
  final String? relatedGoalId;

  Map<String, dynamic> toJson() => {
    'habitId': habitId,
    'title': title,
    'date': date.toIso8601String(),
    'completed': completed,
    'note': note,
    'streak': streak,
    'relatedGoalId': relatedGoalId,
  };

  factory HabitEntry.fromJson(Map<String, dynamic> json) => HabitEntry(
    habitId: json['habitId'] as String,
    title: json['title'] as String? ?? '',
    date: DateTime.parse(json['date'] as String),
    completed: json['completed'] as bool? ?? false,
    note: json['note'] as String? ?? '',
    streak: json['streak'] as int? ?? 0,
    relatedGoalId: json['relatedGoalId'] as String?,
  );
}
