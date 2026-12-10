import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/domain/topic_manifest.dart';

/// Loads the frozen Topics catalog from locale-specific assets (ru, tg, uz, en).
class TopicsCatalogService {
  TopicsCatalogService({required Locale locale}) : _locale = locale;

  static const _catalogLocales = {'ru', 'tg', 'uz', 'en'};

  Locale _locale;
  List<TopicIndexEntry>? _index;
  final Map<String, TopicManifest> _manifestCache = {};
  bool _manifestsPreloaded = false;

  Locale get locale => _locale;

  /// Whether this locale has a topics index (ru, tg, uz, or en).
  bool get hasTopicsCatalog => _catalogLocales.contains(_locale.languageCode);

  /// @deprecated Use [hasTopicsCatalog]. Kept for call-site clarity.
  bool get isRussianCatalog => _locale.languageCode == 'ru';

  String get _base =>
      'assets/content/${_locale.languageCode}/development_topics';

  void updateLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    _index = null;
    _manifestCache.clear();
    _manifestsPreloaded = false;
  }

  Future<void> ensureLoaded() async {
    if (_index != null && _manifestsPreloaded) return;
    if (!hasTopicsCatalog) {
      _index = const [];
      _manifestsPreloaded = true;
      return;
    }
    final raw = await rootBundle.loadString('$_base/index.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final topics = json['topics'] as List<dynamic>;
    _index =
        topics
            .map((e) => TopicIndexEntry.fromJson(e as Map<String, dynamic>))
            .toList();
    if (!_manifestsPreloaded) {
      for (final entry in _index!) {
        await loadManifest(entry.id);
      }
      _manifestsPreloaded = true;
    }
  }

  List<TopicIndexEntry> get topics => _index ?? const [];

  int get topicCount => topics.length;

  TopicIndexEntry? topicById(String id) {
    for (final entry in topics) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  List<TopicIndexEntry> topicsForArea(DevelopmentAreaId areaId) {
    return topics.where((t) => t.areaId == areaId).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<TopicManifest?> loadManifest(String topicId) async {
    if (!hasTopicsCatalog) return null;
    final cached = _manifestCache[topicId];
    if (cached != null) return cached;

    try {
      final raw = await rootBundle.loadString('$_base/manifests/$topicId.json');
      final manifest = TopicManifest.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      _manifestCache[topicId] = manifest;
      return manifest;
    } catch (_) {
      return null;
    }
  }

  /// Topics with published body content in the current locale (manifest-driven).
  bool hasPublishedContent(String topicId) {
    final manifest = _manifestCache[topicId];
    if (manifest == null) return false;
    final file = manifest.contentFile;
    return manifest.publicationStatus == 'published' &&
        file != null &&
        file.isNotEmpty;
  }

  String? contentFileFor(String topicId) {
    if (!hasPublishedContent(topicId)) return null;
    return _manifestCache[topicId]?.contentFile;
  }
}
