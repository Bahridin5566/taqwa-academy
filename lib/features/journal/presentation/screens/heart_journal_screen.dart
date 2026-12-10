import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/navigation/app_routes.dart';
import 'package:taqwa_academy/core/navigation/resource_navigator.dart';
import 'package:taqwa_academy/core/theme/app_colors.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_service.dart';
import 'package:taqwa_academy/features/development/domain/self_reflection_entry.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';
import 'package:taqwa_academy/features/development/presentation/widgets/patience_ui_widgets.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/domain/heart_journal_entry.dart';
import 'package:taqwa_academy/features/journal/domain/learning_position_ref.dart';
import 'package:taqwa_academy/features/journal/presentation/screens/heart_journal_entry_screen.dart';
import 'package:taqwa_academy/shared/domain/learning_note.dart';
import 'package:taqwa_academy/shared/presentation/widgets/managed_text_field_dialog.dart';

class HeartJournalScreen extends StatefulWidget {
  const HeartJournalScreen({
    super.key,
    required this.deps,
    this.resourceNavigator,
  });

  final AppDependencies deps;
  final ResourceNavigator? resourceNavigator;

  @override
  State<HeartJournalScreen> createState() => _HeartJournalScreenState();
}

class _HeartJournalScreenState extends State<HeartJournalScreen> {
  HeartJournalFilter _filter = HeartJournalFilter.all;
  List<HeartJournalListItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final items = await widget.deps.heartJournalService.loadItems(
      filter: _filter,
    );
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  void _setFilter(HeartJournalFilter filter) {
    if (_filter == filter) return;
    setState(() => _filter = filter);
    _reload();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }

  String _preview(String text) {
    if (text.length <= 120) return text;
    return '${text.substring(0, 120)}…';
  }

  Future<void> _openNewEntry() async {
    final saved = await Navigator.of(context).pushNamed(
      AppRoutes.heartJournalEntry,
      arguments: const HeartJournalEntryArgs.free(),
    );
    if (saved == true) await _reload();
  }

  Future<void> _openDailyQuestion() async {
    await Navigator.of(context).pushNamed(AppRoutes.dailyPractice);
    await _reload();
  }

  Future<void> _editDevelopmentReflection(SelfReflectionEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final text = await ManagedTextFieldDialog.show(
      context,
      title: l10n.editReflection,
      cancelLabel: l10n.cancel,
      saveLabel: l10n.save,
      initialText: entry.answer,
      maxLines: 5,
      hintText: l10n.reflectionHint,
    );
    if (!mounted || text == null) return;
    await widget.deps.selfReflectionRepository.save(
      goalId: entry.goalId,
      promptId: entry.promptId,
      answer: text,
      existingId: entry.id,
      practiceId: entry.practiceId,
    );
    await _reload();
  }

  Future<void> _deleteDevelopmentReflection(SelfReflectionEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.deleteReflection),
            content: Text(l10n.deleteReflectionMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.deleteReflection),
              ),
            ],
          ),
    );
    if (!mounted || confirmed != true) return;
    await widget.deps.selfReflectionRepository.delete(entry.id);
    await _reload();
  }

  Future<void> _editStoredEntry(HeartJournalStoredEntry entry) async {
    if (entry.entryType == HeartJournalEntryType.free) {
      final saved = await Navigator.of(context).pushNamed(
        AppRoutes.heartJournalEntry,
        arguments: HeartJournalEntryArgs.free(existingId: entry.id),
      );
      if (saved == true) await _reload();
      return;
    }

    if (entry.entryType == HeartJournalEntryType.topicReflection) {
      final saved = await Navigator.of(context).pushNamed(
        AppRoutes.heartJournalEntry,
        arguments: HeartJournalEntryArgs.topic(
          topicId: entry.topicId!,
          sourceTitle: entry.sourceTitle ?? entry.topicId!,
          blockId: entry.blockId!,
          questionId: entry.questionId!,
          questionText: entry.questionText!,
          existingId: entry.id,
        ),
      );
      if (saved == true) await _reload();
    }
  }

  Future<void> _deleteStoredEntry(HeartJournalStoredEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(l10n.heartJournalDeleteEntry),
            content: Text(l10n.heartJournalDeleteEntryMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.heartJournalDeleteEntry),
              ),
            ],
          ),
    );
    if (!mounted || confirmed != true) return;
    await widget.deps.heartJournalRepository.deleteStored(entry.id);
    await _reload();
  }

  void _openMaterialNote(LearningNote note) {
    final ref = LearningPositionRef.fromPositionId(note.positionId);
    final navigator = widget.resourceNavigator;
    if (navigator == null) {
      Navigator.of(context).pushNamed(
        AppRoutes.learningContent,
        arguments: LearningPositionRouteArgs(
          resourceId: ref.resourceId,
          positionId: ref.lessonId,
        ),
      );
      return;
    }
    navigator.openPosition(
      resourceId: ref.resourceId,
      positionId: ref.lessonId,
    );
  }

  void _openTopicReflection(HeartJournalStoredEntry entry) {
    final topicId = entry.topicId;
    if (topicId == null) return;
    Navigator.of(context).pushNamed(AppRoutes.patiencePath, arguments: topicId);
  }

  Future<void> _onItemTap(HeartJournalListItem item) async {
    switch (item.kind) {
      case HeartJournalListItemKind.developmentReflection:
        await _editDevelopmentReflection(item.developmentReflection!);
      case HeartJournalListItemKind.materialNote:
        _openMaterialNote(item.materialNote!);
      case HeartJournalListItemKind.topicReflection:
        _openTopicReflection(item.storedEntry!);
      case HeartJournalListItemKind.freeEntry:
        await _editStoredEntry(item.storedEntry!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strings = DevelopmentStrings(
      l10n,
      topicsCatalog: widget.deps.topicsCatalogService,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeQuickJournal),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewEntry,
        icon: const Icon(Icons.add),
        label: Text(l10n.heartJournalNewEntry),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
            child: Row(
              children: [
                _FilterChip(
                  label: l10n.heartJournalFilterAll,
                  selected: _filter == HeartJournalFilter.all,
                  onTap: () => _setFilter(HeartJournalFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: l10n.heartJournalFilterReflections,
                  selected: _filter == HeartJournalFilter.reflections,
                  onTap: () => _setFilter(HeartJournalFilter.reflections),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: l10n.heartJournalFilterMaterialNotes,
                  selected: _filter == HeartJournalFilter.materialNotes,
                  onTap: () => _setFilter(HeartJournalFilter.materialNotes),
                ),
              ],
            ),
          ),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                    ? _EmptyJournalState(
                      l10n: l10n,
                      onCreateFirst: _openNewEntry,
                      onDailyQuestion: _openDailyQuestion,
                    )
                    : RefreshIndicator(
                      onRefresh: _reload,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
                        itemCount: _items.length + 1,
                        itemBuilder: (context, index) {
                          if (index == _items.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8, bottom: 8),
                              child: PatienceInfoBanner(
                                text: l10n.selfReflectionSubtitle,
                              ),
                            );
                          }

                          final item = _items[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _JournalItemCard(
                              item: item,
                              strings: strings,
                              service: widget.deps.heartJournalService,
                              formatDate: _formatDate,
                              preview: _preview,
                              l10n: l10n,
                              onTap: () => _onItemTap(item),
                              onEdit: () async {
                                switch (item.kind) {
                                  case HeartJournalListItemKind
                                      .developmentReflection:
                                    await _editDevelopmentReflection(
                                      item.developmentReflection!,
                                    );
                                  case HeartJournalListItemKind.materialNote:
                                    _openMaterialNote(item.materialNote!);
                                  case HeartJournalListItemKind.topicReflection:
                                  case HeartJournalListItemKind.freeEntry:
                                    await _editStoredEntry(item.storedEntry!);
                                }
                              },
                              onDelete:
                                  item.kind ==
                                              HeartJournalListItemKind
                                                  .materialNote ||
                                          item.kind ==
                                              HeartJournalListItemKind
                                                  .developmentReflection
                                      ? () async {
                                        if (item.kind ==
                                            HeartJournalListItemKind
                                                .developmentReflection) {
                                          await _deleteDevelopmentReflection(
                                            item.developmentReflection!,
                                          );
                                        }
                                      }
                                      : () =>
                                          _deleteStoredEntry(item.storedEntry!),
                              onOpenSource:
                                  item.kind ==
                                          HeartJournalListItemKind
                                              .topicReflection
                                      ? () => _openTopicReflection(
                                        item.storedEntry!,
                                      )
                                      : item.kind ==
                                          HeartJournalListItemKind.materialNote
                                      ? () =>
                                          _openMaterialNote(item.materialNote!)
                                      : null,
                            ),
                          );
                        },
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.accentSoft,
      checkmarkColor: AppColors.primary,
    );
  }
}

class _EmptyJournalState extends StatelessWidget {
  const _EmptyJournalState({
    required this.l10n,
    required this.onCreateFirst,
    required this.onDailyQuestion,
  });

  final AppLocalizations l10n;
  final VoidCallback onCreateFirst;
  final VoidCallback onDailyQuestion;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
      children: [
        PatienceEmptyState(
          title: l10n.heartJournalEmptyTitle,
          message: l10n.heartJournalEmptyMessage,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: onCreateFirst,
          child: Text(l10n.heartJournalCreateFirstEntry),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onDailyQuestion,
          child: Text(l10n.heartJournalAnswerDailyQuestion),
        ),
        const SizedBox(height: 20),
        PatienceInfoBanner(text: l10n.selfReflectionSubtitle),
      ],
    );
  }
}

class _JournalItemCard extends StatelessWidget {
  const _JournalItemCard({
    required this.item,
    required this.strings,
    required this.service,
    required this.formatDate,
    required this.preview,
    required this.l10n,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onOpenSource,
  });

  final HeartJournalListItem item;
  final DevelopmentStrings strings;
  final HeartJournalService service;
  final String Function(DateTime) formatDate;
  final String Function(String) preview;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onOpenSource;

  @override
  Widget build(BuildContext context) {
    final kindLabel = switch (item.kind) {
      HeartJournalListItemKind.developmentReflection =>
        l10n.heartJournalFilterReflections,
      HeartJournalListItemKind.materialNote =>
        l10n.heartJournalFilterMaterialNotes,
      HeartJournalListItemKind.topicReflection =>
        l10n.heartJournalTopicReflectionTitle,
      HeartJournalListItemKind.freeEntry => l10n.heartJournalFreeEntryTitle,
    };

    late final String title;
    late final String body;
    late final bool showDelete;
    late final bool showEdit;

    switch (item.kind) {
      case HeartJournalListItemKind.developmentReflection:
        final entry = item.developmentReflection!;
        title = strings.reflectionPrompt(entry.promptId);
        body = preview(entry.answer);
        showDelete = true;
        showEdit = true;
      case HeartJournalListItemKind.materialNote:
        final note = item.materialNote!;
        title = note.positionTitle;
        body = preview(note.text);
        showDelete = false;
        showEdit = false;
      case HeartJournalListItemKind.topicReflection:
        final entry = item.storedEntry!;
        title = entry.questionText ?? l10n.heartJournalTopicReflectionTitle;
        body = preview(entry.answer);
        showDelete = true;
        showEdit = true;
      case HeartJournalListItemKind.freeEntry:
        final entry = item.storedEntry!;
        title = entry.title ?? l10n.heartJournalFreeEntryTitle;
        body = preview(entry.answer);
        showDelete = true;
        showEdit = true;
    }

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      kindLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatDate(item.sortDate),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (item.kind == HeartJournalListItemKind.topicReflection) ...[
                const SizedBox(height: 6),
                Text(
                  service.resolveTopicTitle(
                    topicId: item.storedEntry!.topicId!,
                    savedTitle: item.storedEntry!.sourceTitle,
                  ),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.merriweather(
                  color: AppColors.primaryDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(body),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (showEdit)
                    TextButton(
                      onPressed: onEdit,
                      child: Text(l10n.heartJournalEditEntry),
                    ),
                  if (showDelete)
                    TextButton(
                      onPressed: onDelete,
                      child: Text(l10n.heartJournalDeleteEntry),
                    ),
                  if (onOpenSource != null)
                    TextButton(
                      onPressed: onOpenSource,
                      child: Text(l10n.heartJournalOpenSource),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
