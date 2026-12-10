enum DevelopmentPathStatus { notStarted, active, paused, completed }

class ActiveDevelopmentPath {
  const ActiveDevelopmentPath({
    required this.goalId,
    this.currentStepIndex = 0,
    this.practiceId,
    this.startDate,
    this.durationDays = 7,
    this.status = DevelopmentPathStatus.notStarted,
    this.completedDates = const [],
    this.dayNotes = const {},
    this.chapterRead = false,
    this.completedAt,
    this.personalConclusion = '',
  });

  final String goalId;
  final int currentStepIndex;
  final String? practiceId;
  final String? startDate;
  final int durationDays;
  final DevelopmentPathStatus status;
  final List<String> completedDates;
  final Map<String, String> dayNotes;
  final bool chapterRead;
  final String? completedAt;
  final String personalConclusion;

  bool get isActive => status == DevelopmentPathStatus.active;
  bool get isPaused => status == DevelopmentPathStatus.paused;
  bool get isCompleted => status == DevelopmentPathStatus.completed;

  int get markedDaysCount => completedDates.length;

  ActiveDevelopmentPath copyWith({
    String? goalId,
    int? currentStepIndex,
    String? practiceId,
    String? startDate,
    int? durationDays,
    DevelopmentPathStatus? status,
    List<String>? completedDates,
    Map<String, String>? dayNotes,
    bool? chapterRead,
    String? completedAt,
    String? personalConclusion,
    bool clearPracticeId = false,
    bool clearStartDate = false,
    bool clearCompletedAt = false,
  }) {
    return ActiveDevelopmentPath(
      goalId: goalId ?? this.goalId,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      practiceId: clearPracticeId ? null : (practiceId ?? this.practiceId),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      durationDays: durationDays ?? this.durationDays,
      status: status ?? this.status,
      completedDates: completedDates ?? this.completedDates,
      dayNotes: dayNotes ?? this.dayNotes,
      chapterRead: chapterRead ?? this.chapterRead,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      personalConclusion: personalConclusion ?? this.personalConclusion,
    );
  }

  Map<String, dynamic> toJson() => {
    'goalId': goalId,
    'currentStepIndex': currentStepIndex,
    'practiceId': practiceId,
    'startDate': startDate,
    'durationDays': durationDays,
    'status': status.name,
    'completedDates': completedDates,
    'dayNotes': dayNotes,
    'chapterRead': chapterRead,
    'completedAt': completedAt,
    'personalConclusion': personalConclusion,
  };

  factory ActiveDevelopmentPath.fromJson(Map<String, dynamic> json) =>
      ActiveDevelopmentPath(
        goalId: json['goalId'] as String,
        currentStepIndex: json['currentStepIndex'] as int? ?? 0,
        practiceId: json['practiceId'] as String?,
        startDate: json['startDate'] as String?,
        durationDays: json['durationDays'] as int? ?? 7,
        status: DevelopmentPathStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => DevelopmentPathStatus.notStarted,
        ),
        completedDates:
            (json['completedDates'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        dayNotes:
            (json['dayNotes'] as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(key, value as String),
            ) ??
            const {},
        chapterRead: json['chapterRead'] as bool? ?? false,
        completedAt: json['completedAt'] as String?,
        personalConclusion: json['personalConclusion'] as String? ?? '',
      );
}
