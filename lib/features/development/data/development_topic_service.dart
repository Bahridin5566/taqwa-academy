import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:taqwa_academy/features/learning/data/learning_content_service.dart';
import 'package:taqwa_academy/features/learning/domain/models/learning_content.dart';

class DevelopmentTopicService {
  DevelopmentTopicService({required Locale locale}) : _locale = locale;

  static const _base = 'assets/content';

  Locale _locale;
  final Map<String, LearningContent> _cache = {};

  Locale get locale => _locale;

  void updateLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    _cache.clear();
  }

  Future<LearningContent> loadTopic(String contentFile) async {
    final cacheKey = '${_locale.languageCode}:$contentFile';
    final cached = _cache[cacheKey];
    if (cached != null) return cached;

    final path =
        '$_base/${_locale.languageCode}/development_topics/$contentFile.json';
    try {
      final raw = await rootBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final content = LearningContent.fromJson(
        json,
        resourceId: 'development_topics',
      );
      _cache[cacheKey] = content;
      return content;
    } catch (e) {
      throw LearningContentException(
        LearningContentError.unavailable,
        path: path,
        cause: e,
      );
    }
  }
}
