import 'package:taqwa_academy/features/development/data/self_reflection_repository.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/journal/data/heart_journal_repository.dart';
import 'package:taqwa_academy/features/journal/domain/heart_journal_entry.dart';
import 'package:taqwa_academy/shared/data/notes_repository.dart';

class HeartJournalService {
  HeartJournalService({
    required HeartJournalRepository heartJournalRepository,
    required SelfReflectionRepository selfReflectionRepository,
    required NotesRepository notesRepository,
    required TopicsCatalogService topicsCatalogService,
  }) : _heartJournalRepository = heartJournalRepository,
       _selfReflectionRepository = selfReflectionRepository,
       _notesRepository = notesRepository,
       _topicsCatalogService = topicsCatalogService;

  final HeartJournalRepository _heartJournalRepository;
  final SelfReflectionRepository _selfReflectionRepository;
  final NotesRepository _notesRepository;
  final TopicsCatalogService _topicsCatalogService;

  Future<List<HeartJournalListItem>> loadItems({
    HeartJournalFilter filter = HeartJournalFilter.all,
  }) async {
    final items = <HeartJournalListItem>[];

    if (filter == HeartJournalFilter.all ||
        filter == HeartJournalFilter.reflections) {
      for (final entry in _selfReflectionRepository.getAll()) {
        items.add(
          HeartJournalListItem(
            kind: HeartJournalListItemKind.developmentReflection,
            sortDate: entry.updatedAt,
            developmentReflection: entry,
          ),
        );
      }

      final stored = await _heartJournalRepository.getAllStored();
      for (final entry in stored) {
        if (entry.entryType == HeartJournalEntryType.topicReflection) {
          items.add(
            HeartJournalListItem(
              kind: HeartJournalListItemKind.topicReflection,
              sortDate: entry.updatedAt,
              storedEntry: entry,
            ),
          );
        } else if (entry.entryType == HeartJournalEntryType.free) {
          items.add(
            HeartJournalListItem(
              kind: HeartJournalListItemKind.freeEntry,
              sortDate: entry.updatedAt,
              storedEntry: entry,
            ),
          );
        }
      }
    }

    if (filter == HeartJournalFilter.all ||
        filter == HeartJournalFilter.materialNotes) {
      final notes = await _notesRepository.getAllNotes();
      for (final note in notes) {
        items.add(
          HeartJournalListItem(
            kind: HeartJournalListItemKind.materialNote,
            sortDate: note.updatedAt ?? note.createdAt,
            materialNote: note,
          ),
        );
      }
    }

    items.sort((a, b) => b.sortDate.compareTo(a.sortDate));
    return items;
  }

  String resolveTopicTitle({
    required String topicId,
    required String? savedTitle,
  }) {
    final localized = _topicsCatalogService.topicById(topicId)?.title;
    if (localized != null && localized.isNotEmpty) {
      return localized;
    }
    return savedTitle ?? topicId;
  }
}
