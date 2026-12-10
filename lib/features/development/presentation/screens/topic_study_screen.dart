import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/journal/presentation/widgets/topic_study_blocks_list.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/content_unavailable_view.dart';

/// Book-style study page for a development encyclopedia topic.
class TopicStudyScreen extends StatefulWidget {
  const TopicStudyScreen({
    super.key,
    required this.deps,
    required this.topicId,
    this.onStudiedChanged,
  });

  final AppDependencies deps;
  final String topicId;
  final VoidCallback? onStudiedChanged;

  @override
  State<TopicStudyScreen> createState() => _TopicStudyScreenState();
}

class _TopicStudyScreenState extends State<TopicStudyScreen> {
  LearningContent? _content;
  bool _unavailable = false;
  bool _loading = true;
  bool _marking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = widget.deps.topicsCatalogService;
    final contentFile = catalog.contentFileFor(widget.topicId);
    if (contentFile == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _unavailable = true;
      });
      return;
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _unavailable = false;
      });
    }
    try {
      final content = await widget.deps.developmentTopicService.loadTopic(
        contentFile,
      );
      await widget.deps.topicStudyRepository.recordLastOpened(widget.topicId);
      if (!mounted) return;
      setState(() {
        _content = content;
        _loading = false;
      });
    } on LearningContentException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _unavailable = e.error == LearningContentError.unavailable;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _unavailable = true;
      });
    }
  }

  Future<void> _markStudied() async {
    if (_marking) return;
    setState(() => _marking = true);
    await widget.deps.topicStudyRepository.markStudied(widget.topicId);
    widget.onStudiedChanged?.call();
    if (!mounted) return;
    setState(() => _marking = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.devTopicMarkedStudied),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(
      l10n,
      topicsCatalog: widget.deps.topicsCatalogService,
    );
    final catalog = widget.deps.topicsCatalogService;
    final entry = catalog.topicById(widget.topicId);

    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.topicsTitle)),
        body: Center(child: Text(l10n.devTopicNotFound)),
      );
    }

    final studied = widget.deps.topicStudyRepository.isStudied(widget.topicId);
    final title = entry.title;
    final description = strings.topicDescription(widget.topicId);
    final catalogTopic = DevelopmentCatalog.topicById(widget.topicId);
    final readingMinutes = catalogTopic?.readingTimeMinutes ?? 15;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _unavailable
              ? ContentUnavailableView(onRetry: _load)
              : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                children: [
                  _TopicHeader(
                    arabicSubtitle: _content?.subtitle ?? '',
                    description: description,
                    readingTimeLabel: l10n.devTopicReadingTime(readingMinutes),
                    studied: studied,
                    studiedLabel: l10n.devTopicStudiedBadge,
                  ),
                  const SizedBox(height: 8),
                  TopicStudyBlocksList(
                    deps: widget.deps,
                    topicId: widget.topicId,
                    sourceTitle: title,
                    blocks: _content!.blocks,
                  ),
                  const SizedBox(height: 12),
                  if (!studied)
                    FilledButton.icon(
                      onPressed: _marking ? null : _markStudied,
                      icon:
                          _marking
                              ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Icon(Icons.menu_book_outlined),
                      label: Text(l10n.devMarkTopicStudied),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.summaryCardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.devTopicAlreadyStudied,
                              style: GoogleFonts.sourceSerif4(
                                color: AppColors.primaryDark,
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
    );
  }
}

class _TopicHeader extends StatelessWidget {
  const _TopicHeader({
    required this.arabicSubtitle,
    required this.description,
    required this.readingTimeLabel,
    required this.studied,
    required this.studiedLabel,
  });

  final String arabicSubtitle;
  final String description;
  final String readingTimeLabel;
  final bool studied;
  final String studiedLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (arabicSubtitle.isNotEmpty)
          Text(
            arabicSubtitle,
            style: GoogleFonts.amiri(
              color: AppColors.primary,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 8),
        Text(
          description,
          style: GoogleFonts.sourceSerif4(
            color: AppColors.textMuted,
            fontSize: 16,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text(
              readingTimeLabel,
              style: GoogleFonts.sourceSerif4(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
            ),
            if (studied) ...[
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  studiedLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
        const Divider(height: 32),
      ],
    );
  }
}
