import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taqwa_academy/features/duas/domain/duas_catalog.dart';

class DuasContentService {
  DuasContentService({required Locale locale}) : _locale = locale;

  static const _base = 'assets/content';

  Locale _locale;
  DuasCatalog? _catalogCache;

  void updateLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    _catalogCache = null;
  }

  Future<DuasCatalog> loadCatalog() async {
    if (_catalogCache != null) return _catalogCache!;
    final path = '$_base/${_locale.languageCode}/duas/catalog.json';
    final raw = await rootBundle.loadString(path);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    _catalogCache = DuasCatalog.fromJson(json);
    return _catalogCache!;
  }

  Future<DuaItemContent?> loadItem(String itemId) async {
    final path = '$_base/${_locale.languageCode}/duas/items/$itemId.json';
    try {
      final raw = await rootBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return DuaItemContent.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<DuaItemContent?> resolveItem(String itemId) async {
    final item = await loadItem(itemId);
    if (item == null || !item.isAvailable) return item;

    if (item.isReference && item.relatedDuaId != null) {
      final related = await _resolveReferenceTarget(
        item.relatedDuaId!,
        {itemId},
      );
      if (related == null) return item;
      return DuaItemContent(
        id: item.id,
        status: item.status,
        kind: item.kind,
        source: related.source,
        entries: related.entries,
        repeat: item.repeat ?? related.repeat,
        notes: item.notes,
        relatedDuaId: item.relatedDuaId,
        context: item.context,
        contextSource: item.contextSource,
      );
    }

    return item;
  }

  Future<DuaItemContent?> _resolveReferenceTarget(
    String itemId,
    Set<String> visited,
  ) async {
    if (visited.contains(itemId)) return null;
    visited.add(itemId);

    final item = await loadItem(itemId);
    if (item == null || !item.isAvailable) return null;

    if (item.isReference && item.relatedDuaId != null) {
      return _resolveReferenceTarget(item.relatedDuaId!, visited);
    }

    return item;
  }

  Future<List<String>> resolveCollectionItemIds(DuaItemContent collection) {
    return _resolveCollectionItemIds(collection, {}, loadItem);
  }

  @visibleForTesting
  Future<List<String>> resolveCollectionItemIdsWithLoader(
    DuaItemContent collection,
    Future<DuaItemContent?> Function(String id) loadItem,
  ) {
    return _resolveCollectionItemIds(collection, {}, loadItem);
  }

  Future<List<String>> _resolveCollectionItemIds(
    DuaItemContent collection,
    Set<String> visited,
    Future<DuaItemContent?> Function(String id) loadItem,
  ) async {
    if (!collection.isCollection && !collection.isCollectionReference) {
      return const [];
    }

    if (visited.contains(collection.id)) {
      return const [];
    }
    visited = {...visited, collection.id};

    if (collection.isCollectionReference) {
      final relatedId = collection.relatedCollectionId;
      if (relatedId == null) return const [];
      final related = await loadItem(relatedId);
      if (related == null || !related.isCollection) return const [];
      return _resolveCollectionItemIds(related, visited, loadItem);
    }

    final resolved = <String>[];
    for (final childId in collection.itemIds) {
      final child = await loadItem(childId);
      if (child == null || !child.isAvailable) continue;
      if (child.isCollection || child.isCollectionReference) {
        resolved.addAll(
          await _resolveCollectionItemIds(child, visited, loadItem),
        );
        continue;
      }
      resolved.add(childId);
    }
    return resolved;
  }

  Future<int> countPrayerEntriesForCollection(DuaItemContent collection) async {
    var count = 0;
    for (final childId in collection.itemIds) {
      final child = await loadItem(childId);
      if (child == null || !child.isAvailable) continue;
      if (child.isReference && child.relatedDuaId != null) {
        final related = await _resolveReferenceTarget(child.relatedDuaId!, {
          childId,
        });
        if (related != null) {
          count += related.entries.where((e) => !e.isInstruction).length;
        }
        continue;
      }
      count += child.entries.where((e) => !e.isInstruction).length;
    }
    return count;
  }
}
