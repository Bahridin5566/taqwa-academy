import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taqwa_academy/core/catalog/learning_resource.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_lesson.dart';

enum LearningContentError { unavailable, invalid }

class LearningContentException implements Exception {
  const LearningContentException(this.error, {this.path, this.cause});

  final LearningContentError error;
  final String? path;
  final Object? cause;
}

class LearningContentService {
  LearningContentService({required Locale locale}) : _locale = locale;

  Locale _locale;
  final Map<String, LearningResource> _resourceCache = {};
  final Map<String, List<LearningLesson>> _lessonCache = {};
  final Map<String, LearningContent> _contentCache = {};

  Locale get locale => _locale;

  void updateLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    _resourceCache.clear();
    _lessonCache.clear();
    _contentCache.clear();
  }

  Future<LearningResource> getResource(String resourceId) =>
      _getResource(resourceId, _locale.languageCode);

  Future<LearningResource> _getResource(
    String resourceId,
    String localeCode,
  ) async {
    final cacheKey = '$localeCode:$resourceId';
    final cached = _resourceCache[cacheKey];
    if (cached != null) return cached;

    final raw = await _loadStringOrThrow(
      '${_basePath(localeCode, resourceId)}/manifest.json',
    );
    final resource = LearningResource.fromJson(_decodeObject(raw));
    _resourceCache[cacheKey] = resource;
    return resource;
  }

  Future<List<LearningLesson>> getLessons(String resourceId) =>
      _getLessons(resourceId, _locale.languageCode);

  Future<List<LearningLesson>> _getLessons(
    String resourceId,
    String localeCode,
  ) async {
    final cacheKey = '$localeCode:$resourceId';
    final cached = _lessonCache[cacheKey];
    if (cached != null) return cached;

    final resource = await _getResource(resourceId, localeCode);
    final raw = await _loadStringOrThrow(
      '${_basePath(localeCode, resourceId)}/${resource.content.indexFile}',
    );
    final json = _decodeObject(raw);
    final items =
        json['lessons'] as List<dynamic>? ??
        json['chapters'] as List<dynamic>? ??
        const [];
    final lessons =
        items
            .map(
              (item) => LearningLesson.fromJson(
                item as Map<String, dynamic>,
                itemsDirectory: resource.content.itemsDirectory,
              ),
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    _lessonCache[cacheKey] = lessons;
    return lessons;
  }

  Future<LearningContent> getContent(String resourceId, String lessonId) =>
      _getContent(resourceId, lessonId, _locale.languageCode);

  Future<LearningContent> _getContent(
    String resourceId,
    String lessonId,
    String localeCode,
  ) async {
    final cacheKey = '$localeCode:$resourceId:$lessonId';
    final cached = _contentCache[cacheKey];
    if (cached != null) return cached;

    final lessons = await _getLessons(resourceId, localeCode);
    final lesson = lessons.firstWhere(
      (item) => item.id == lessonId,
      orElse:
          () =>
              throw FlutterError(
                'Lesson "$lessonId" not found in resource "$resourceId".',
              ),
    );
    final resource = await _getResource(resourceId, localeCode);
    final primaryPath =
        '${_basePath(localeCode, resourceId)}/${lesson.contentPath}';
    final raw = await _loadContentRaw(
      primaryPath: primaryPath,
      fallbackDirectory: resource.content.fallbackItemsDirectory,
      lessonId: lesson.id,
    );
    final content = LearningContent.fromJson(
      _decodeObject(raw),
      resourceId: resourceId,
    );
    _contentCache[cacheKey] = content;
    return content;
  }

  Future<LearningLesson?> getLesson(String resourceId, String lessonId) async {
    final lessons = await getLessons(resourceId);
    for (final lesson in lessons) {
      if (lesson.id == lessonId) return lesson;
    }
    return null;
  }

  Future<LearningLesson?> getNextLesson(
    String resourceId,
    String lessonId,
  ) async {
    final lessons = await getLessons(resourceId);
    final index = lessons.indexWhere((lesson) => lesson.id == lessonId);
    if (index < 0 || index + 1 >= lessons.length) return null;
    return lessons[index + 1];
  }

  Future<LearningLesson?> getPreviousLesson(
    String resourceId,
    String lessonId,
  ) async {
    final lessons = await getLessons(resourceId);
    final index = lessons.indexWhere((lesson) => lesson.id == lessonId);
    if (index <= 0) return null;
    return lessons[index - 1];
  }

  Future<List<LearningResource>> getRelatedResources(String resourceId) async {
    final resource = await getResource(resourceId);
    final related = <LearningResource>[];
    for (final id in resource.relatedResourceIds) {
      try {
        related.add(await getResource(id));
      } catch (_) {
        // A missing related resource must not block the current material.
      }
    }
    return related;
  }

  String _basePath(String localeCode, String resourceId) =>
      'assets/content/$localeCode/$resourceId';

  Future<String> _loadContentRaw({
    required String primaryPath,
    required String lessonId,
    String? fallbackDirectory,
  }) async {
    try {
      return await _loadStringOrThrow(primaryPath);
    } on LearningContentException catch (error) {
      if (fallbackDirectory == null ||
          error.error != LearningContentError.unavailable) {
        rethrow;
      }
      return _loadStringOrThrow('$fallbackDirectory/$lessonId.json');
    }
  }

  Future<String> _loadStringOrThrow(String path) async {
    try {
      return await rootBundle.loadString(path);
    } catch (error) {
      throw LearningContentException(
        LearningContentError.unavailable,
        path: path,
        cause: error,
      );
    }
  }

  Map<String, dynamic> _decodeObject(String raw) {
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (error) {
      throw LearningContentException(
        LearningContentError.invalid,
        cause: error,
      );
    }
  }
}
