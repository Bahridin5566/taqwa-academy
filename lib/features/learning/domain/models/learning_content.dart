enum ContentBlockType {
  paragraph,
  subtitle,
  quote,
  section,
  summary,
  nature,
  why,
  signs,
  ways,
  exercise,
  weekly,
  questions,
  remember,
  list,
  lessonObjective,
  introduction,
  mainText,
  quranEvidence,
  hadithEvidence,
  importantNote,
  practice,
  commonMistake,
  reviewQuestions,
  fiqhHanafi,
  sources,
  checklist,
  moduleSummary,
}

class LearningContentMetadata {
  const LearningContentMetadata({
    this.authoringStatus = 'draft',
    this.contentReviewStatus = 'draft',
    this.religiousReviewStatus = 'notReviewed',
    this.translationStatus = 'draft',
    this.sourceVerificationStatus = 'pending',
    this.version = '1.0.0',
    this.lastUpdated,
    this.religiousReviewNotes = '',
    this.changeLog = const [],
  });

  final String authoringStatus;
  final String contentReviewStatus;
  final String religiousReviewStatus;
  final String translationStatus;
  final String sourceVerificationStatus;
  final String version;
  final String? lastUpdated;
  final String religiousReviewNotes;
  final List<String> changeLog;

  factory LearningContentMetadata.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LearningContentMetadata();
    return LearningContentMetadata(
      authoringStatus: json['authoringStatus'] as String? ?? 'draft',
      contentReviewStatus: json['contentReviewStatus'] as String? ?? 'draft',
      religiousReviewStatus:
          json['religiousReviewStatus'] as String? ?? 'notReviewed',
      translationStatus: json['translationStatus'] as String? ?? 'draft',
      sourceVerificationStatus:
          json['sourceVerificationStatus'] as String? ?? 'pending',
      version: json['version'] as String? ?? '1.0.0',
      lastUpdated: json['lastUpdated'] as String?,
      religiousReviewNotes: json['religiousReviewNotes'] as String? ?? '',
      changeLog:
          (json['changeLog'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
    );
  }
}

class LearningContentSource {
  const LearningContentSource({
    required this.type,
    required this.title,
    this.reference = '',
    this.verificationStatus = 'pending',
    this.note = '',
    this.sourceVerificationRequired = false,
  });

  final String type;
  final String title;
  final String reference;
  final String verificationStatus;
  final String note;
  final bool sourceVerificationRequired;

  factory LearningContentSource.fromJson(Map<String, dynamic> json) {
    return LearningContentSource(
      type: json['type'] as String? ?? 'commentary',
      title: json['title'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
      verificationStatus: json['verificationStatus'] as String? ?? 'pending',
      note: json['note'] as String? ?? '',
      sourceVerificationRequired:
          json['sourceVerificationRequired'] as bool? ?? false,
    );
  }
}

class LearningReviewQuestion {
  const LearningReviewQuestion({
    required this.id,
    required this.type,
    required this.question,
    this.options = const [],
    this.answer,
    this.answers = const [],
  });

  final String id;
  final String type;
  final String question;
  final List<String> options;
  final String? answer;
  final List<String> answers;

  factory LearningReviewQuestion.fromJson(Map<String, dynamic> json) {
    return LearningReviewQuestion(
      id: json['id'] as String,
      type: json['type'] as String? ?? 'single',
      question: json['question'] as String? ?? '',
      options:
          (json['options'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      answer: json['answer'] as String?,
      answers:
          (json['answers'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
    );
  }
}

class LearningContent {
  const LearningContent({
    required this.resourceId,
    required this.lessonId,
    required this.title,
    required this.blocks,
    this.subtitle = '',
    this.relatedLessonIds = const [],
    this.metadata = const LearningContentMetadata(),
    this.sources = const [],
  });

  final String resourceId;
  final String lessonId;
  final String title;
  final String subtitle;
  final List<LearningContentBlock> blocks;
  final List<String> relatedLessonIds;
  final LearningContentMetadata metadata;
  final List<LearningContentSource> sources;

  factory LearningContent.fromJson(
    Map<String, dynamic> json, {
    required String resourceId,
  }) {
    return LearningContent(
      resourceId: resourceId,
      lessonId: json['lessonId'] as String? ?? json['id'] as String,
      title: json['title'] as String? ?? '',
      subtitle:
          json['subtitle'] as String? ?? json['arabicTitle'] as String? ?? '',
      blocks:
          (json['blocks'] as List<dynamic>? ?? [])
              .map(
                (item) =>
                    LearningContentBlock.fromJson(item as Map<String, dynamic>),
              )
              .toList(),
      relatedLessonIds:
          (json['relatedLessonIds'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      metadata: LearningContentMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>?,
      ),
      sources:
          (json['sources'] as List<dynamic>? ?? [])
              .map(
                (item) => LearningContentSource.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),
    );
  }
}

class LearningContentBlock {
  const LearningContentBlock({
    required this.type,
    this.id,
    this.text,
    this.title,
    this.items = const [],
    this.questions = const [],
  });

  final ContentBlockType type;
  final String? id;
  final String? text;
  final String? title;
  final List<String> items;
  final List<LearningReviewQuestion> questions;

  factory LearningContentBlock.fromJson(Map<String, dynamic> json) {
    return LearningContentBlock(
      type: _contentBlockTypeFromJson(json['type'] as String? ?? 'paragraph'),
      id: json['id'] as String?,
      text: json['text'] as String?,
      title: json['title'] as String?,
      items:
          (json['items'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList(),
      questions:
          (json['questions'] as List<dynamic>? ?? [])
              .map(
                (item) => LearningReviewQuestion.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList(),
    );
  }
}

ContentBlockType _contentBlockTypeFromJson(String value) => switch (value) {
  'subtitle' => ContentBlockType.subtitle,
  'quote' => ContentBlockType.quote,
  'section' => ContentBlockType.section,
  'summary' => ContentBlockType.summary,
  'nature' => ContentBlockType.nature,
  'why' => ContentBlockType.why,
  'signs' => ContentBlockType.signs,
  'ways' => ContentBlockType.ways,
  'exercise' => ContentBlockType.exercise,
  'weekly' => ContentBlockType.weekly,
  'questions' => ContentBlockType.questions,
  'remember' => ContentBlockType.remember,
  'list' => ContentBlockType.list,
  'lessonObjective' => ContentBlockType.lessonObjective,
  'introduction' => ContentBlockType.introduction,
  'mainText' => ContentBlockType.mainText,
  'quranEvidence' => ContentBlockType.quranEvidence,
  'hadithEvidence' => ContentBlockType.hadithEvidence,
  'importantNote' => ContentBlockType.importantNote,
  'practice' => ContentBlockType.practice,
  'commonMistake' => ContentBlockType.commonMistake,
  'reviewQuestions' => ContentBlockType.reviewQuestions,
  'fiqhHanafi' => ContentBlockType.fiqhHanafi,
  'sources' => ContentBlockType.sources,
  'checklist' => ContentBlockType.checklist,
  'moduleSummary' => ContentBlockType.moduleSummary,
  _ => ContentBlockType.paragraph,
};
