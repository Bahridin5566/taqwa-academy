enum DuaSectionKind { catalog, favorites }

enum DuaTimeSlot {
  morning,
  evening,
  night,
  afterPrayer,
  afterWaking,
  travel,
  mosque,
}

DuaTimeSlot parseDuaTimeSlot(String value) => switch (value) {
  'morning' => DuaTimeSlot.morning,
  'evening' => DuaTimeSlot.evening,
  'night' => DuaTimeSlot.night,
  'after_prayer' => DuaTimeSlot.afterPrayer,
  'after_waking' => DuaTimeSlot.afterWaking,
  'travel' => DuaTimeSlot.travel,
  'mosque' => DuaTimeSlot.mosque,
  _ => DuaTimeSlot.morning,
};

String duaTimeSlotJson(DuaTimeSlot slot) => switch (slot) {
  DuaTimeSlot.morning => 'morning',
  DuaTimeSlot.evening => 'evening',
  DuaTimeSlot.night => 'night',
  DuaTimeSlot.afterPrayer => 'after_prayer',
  DuaTimeSlot.afterWaking => 'after_waking',
  DuaTimeSlot.travel => 'travel',
  DuaTimeSlot.mosque => 'mosque',
};

class DuaCatalogItemRef {
  const DuaCatalogItemRef({
    required this.id,
    required this.title,
    required this.timeSlots,
  });

  final String id;
  final String title;
  final List<DuaTimeSlot> timeSlots;

  factory DuaCatalogItemRef.fromJson(Map<String, dynamic> json) {
    return DuaCatalogItemRef(
      id: json['id'] as String,
      title: json['title'] as String,
      timeSlots:
          (json['timeSlots'] as List<dynamic>? ?? [])
              .map((e) => parseDuaTimeSlot(e as String))
              .toList(),
    );
  }
}

class DuaCatalogSection {
  const DuaCatalogSection({
    required this.id,
    required this.emoji,
    required this.title,
    required this.items,
    this.kind = DuaSectionKind.catalog,
    this.disclaimer,
  });

  final String id;
  final String emoji;
  final String title;
  final List<DuaCatalogItemRef> items;
  final DuaSectionKind kind;
  final String? disclaimer;

  bool get isFavorites => kind == DuaSectionKind.favorites;

  factory DuaCatalogSection.fromJson(Map<String, dynamic> json) {
    final kindRaw = json['kind'] as String?;
    return DuaCatalogSection(
      id: json['id'] as String,
      emoji: json['emoji'] as String? ?? '',
      title: json['title'] as String,
      kind:
          kindRaw == 'favorites'
              ? DuaSectionKind.favorites
              : DuaSectionKind.catalog,
      items:
          (json['items'] as List<dynamic>? ?? [])
              .map(
                (e) => DuaCatalogItemRef.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
      disclaimer: json['disclaimer'] as String?,
    );
  }
}

class DuaOfDayPriority {
  const DuaOfDayPriority({required this.slot, required this.itemId});

  final DuaTimeSlot slot;
  final String itemId;

  factory DuaOfDayPriority.fromJson(Map<String, dynamic> json) {
    return DuaOfDayPriority(
      slot: parseDuaTimeSlot(json['slot'] as String),
      itemId: json['itemId'] as String,
    );
  }
}

class DuasCatalog {
  const DuasCatalog({
    required this.sections,
    required this.duaOfDayPriority,
  });

  final List<DuaCatalogSection> sections;
  final List<DuaOfDayPriority> duaOfDayPriority;

  DuaCatalogItemRef? findItem(String itemId) {
    for (final section in sections) {
      for (final item in section.items) {
        if (item.id == itemId) return item;
      }
    }
    return null;
  }

  DuaCatalogItemRef? findItemInSection(String itemId, String sectionId) {
    for (final section in sections) {
      if (section.id != sectionId) continue;
      for (final item in section.items) {
        if (item.id == itemId) return item;
      }
    }
    return null;
  }

  DuaCatalogSection? sectionForItem(String itemId) {
    for (final section in sections) {
      if (section.items.any((item) => item.id == itemId)) return section;
    }
    return null;
  }

  String titleFor(String itemId, {String? sectionId}) {
    if (sectionId != null) {
      final inSection = findItemInSection(itemId, sectionId);
      if (inSection != null) return inSection.title;
    }
    return findItem(itemId)?.title ?? itemId;
  }

  factory DuasCatalog.fromJson(Map<String, dynamic> json) {
    return DuasCatalog(
      sections:
          (json['sections'] as List<dynamic>)
              .map((e) => DuaCatalogSection.fromJson(e as Map<String, dynamic>))
              .toList(),
      duaOfDayPriority:
          (json['duaOfDayPriority'] as List<dynamic>? ?? [])
              .map(
                (e) => DuaOfDayPriority.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
    );
  }
}

class DuaEntry {
  const DuaEntry({
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.kind = DuaEntryKind.prayer,
    this.source,
    this.repeat,
    this.notes,
  });

  final String arabic;
  final String transliteration;
  final String translation;
  final DuaEntryKind kind;
  final String? source;
  final int? repeat;
  final String? notes;

  bool get isInstruction => kind == DuaEntryKind.instruction;

  factory DuaEntry.fromJson(Map<String, dynamic> json) {
    final kindRaw = json['kind'] as String?;
    return DuaEntry(
      arabic: json['arabic'] as String? ?? '',
      transliteration: json['transliteration'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
      kind:
          kindRaw == 'instruction'
              ? DuaEntryKind.instruction
              : DuaEntryKind.prayer,
      source: json['source'] as String?,
      repeat: json['repeat'] as int?,
      notes: json['notes'] as String?,
    );
  }
}

enum DuaEntryKind { prayer, instruction }

enum DuaItemKind { physical, collection, reference, collectionReference }

DuaItemKind parseDuaItemKind(String? value) => switch (value) {
  'collection' => DuaItemKind.collection,
  'reference' => DuaItemKind.reference,
  'collection_reference' => DuaItemKind.collectionReference,
  _ => DuaItemKind.physical,
};

class DuaItemContent {
  const DuaItemContent({
    required this.id,
    required this.status,
    required this.source,
    required this.entries,
    this.kind = DuaItemKind.physical,
    this.repeat,
    this.notes,
    this.itemIds = const [],
    this.relatedDuaId,
    this.relatedCollectionId,
    this.context,
    this.sequenceRepeat,
    this.contextSource,
    this.itemTitles = const {},
    this.relatedItemIds = const [],
  });

  final String id;
  final String status;
  final String source;
  final List<DuaEntry> entries;
  final DuaItemKind kind;
  final int? repeat;
  final String? notes;
  final List<String> itemIds;
  final String? relatedDuaId;
  final String? relatedCollectionId;
  final String? context;
  final int? sequenceRepeat;
  final String? contextSource;
  final Map<String, String> itemTitles;
  final List<String> relatedItemIds;

  bool get isCollection => kind == DuaItemKind.collection;

  bool get isReference => kind == DuaItemKind.reference;

  bool get isCollectionReference => kind == DuaItemKind.collectionReference;

  bool get isAvailable => switch (kind) {
    DuaItemKind.physical =>
      status == 'available' && entries.isNotEmpty,
    DuaItemKind.collection =>
      status == 'available' && itemIds.isNotEmpty,
    DuaItemKind.reference =>
      status == 'available' && relatedDuaId != null,
    DuaItemKind.collectionReference =>
      status == 'available' && relatedCollectionId != null,
  };

  factory DuaItemContent.fromJson(Map<String, dynamic> json) {
    return DuaItemContent(
      id: json['id'] as String,
      status: json['status'] as String? ?? 'preparing',
      kind: parseDuaItemKind(json['type'] as String?),
      source: json['source'] as String? ?? '',
      repeat: json['repeat'] as int?,
      notes: json['notes'] as String?,
      itemIds:
          (json['item_ids'] as List<dynamic>? ?? [])
              .map((e) => e as String)
              .toList(),
      relatedDuaId: json['related_dua_id'] as String?,
      relatedCollectionId: json['related_collection_id'] as String?,
      context: json['context'] as String?,
      sequenceRepeat: json['sequence_repeat'] as int?,
      contextSource: json['context_source'] as String?,
      itemTitles: {
        for (final entry
            in (json['item_titles'] as Map<String, dynamic>? ?? {}).entries)
          entry.key: entry.value as String,
      },
      relatedItemIds:
          (json['related_item_ids'] as List<dynamic>? ?? [])
              .map((e) => e as String)
              .toList(),
      entries:
          (json['entries'] as List<dynamic>? ?? [])
              .map((e) => DuaEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}

class DuaRecommendation {
  const DuaRecommendation({
    required this.itemId,
    required this.title,
    required this.sectionEmoji,
    required this.sectionTitle,
  });

  final String itemId;
  final String title;
  final String sectionEmoji;
  final String sectionTitle;
}
