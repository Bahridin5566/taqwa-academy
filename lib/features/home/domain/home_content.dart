import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum HomeMaterialType { topic, book, course }

class HomePrayerEntry {
  const HomePrayerEntry({
    required this.id,
    required this.name,
    required this.fardRakaat,
  });

  final String id;
  final String name;
  final int fardRakaat;

  factory HomePrayerEntry.fromJson(Map<String, dynamic> json) {
    return HomePrayerEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      fardRakaat: json['fardRakaat'] as int,
    );
  }
}

class HomeDailyQuote {
  const HomeDailyQuote({required this.text, required this.source});

  final String text;
  final String source;

  factory HomeDailyQuote.fromJson(Map<String, dynamic> json) {
    return HomeDailyQuote(
      text: json['text'] as String,
      source: json['source'] as String? ?? '',
    );
  }
}

class HomePrayerCard {
  const HomePrayerCard({
    required this.title,
    required this.prayers,
    required this.dailyQuotes,
  });

  final String title;
  final List<HomePrayerEntry> prayers;
  final List<HomeDailyQuote> dailyQuotes;

  HomeDailyQuote quoteForDay(DateTime date) {
    if (dailyQuotes.isEmpty) {
      return const HomeDailyQuote(text: '', source: '');
    }
    final dayIndex = date.difference(DateTime(date.year)).inDays;
    return dailyQuotes[dayIndex % dailyQuotes.length];
  }

  factory HomePrayerCard.fromJson(Map<String, dynamic> json) {
    return HomePrayerCard(
      title: json['title'] as String? ?? '',
      prayers:
          (json['prayers'] as List<dynamic>? ?? [])
              .map((e) => HomePrayerEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
      dailyQuotes:
          (json['dailyQuotes'] as List<dynamic>? ?? [])
              .map((e) => HomeDailyQuote.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}

class HomeMaterialRef {
  const HomeMaterialRef({required this.type, required this.id, this.addedAt});

  final HomeMaterialType type;
  final String id;
  final String? addedAt;

  factory HomeMaterialRef.fromJson(Map<String, dynamic> json) {
    return HomeMaterialRef(
      type: _typeFromJson(json['type'] as String? ?? 'book'),
      id: json['id'] as String,
      addedAt: json['addedAt'] as String?,
    );
  }
}

HomeMaterialType _typeFromJson(String value) => switch (value) {
  'topic' => HomeMaterialType.topic,
  'course' => HomeMaterialType.course,
  _ => HomeMaterialType.book,
};

class HomeContent {
  const HomeContent({
    required this.prayerCard,
    required this.recommended,
    required this.newMaterials,
  });

  final HomePrayerCard prayerCard;
  final List<HomeMaterialRef> recommended;
  final List<HomeMaterialRef> newMaterials;

  factory HomeContent.fromJson(Map<String, dynamic> json) {
    return HomeContent(
      prayerCard: HomePrayerCard.fromJson(
        json['prayerCard'] as Map<String, dynamic>? ?? {},
      ),
      recommended:
          (json['recommended'] as List<dynamic>? ?? [])
              .map((e) => HomeMaterialRef.fromJson(e as Map<String, dynamic>))
              .toList(),
      newMaterials:
          (json['newMaterials'] as List<dynamic>? ?? [])
              .map((e) => HomeMaterialRef.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}

class HomeContentService {
  HomeContentService({required Locale locale}) : _locale = locale;

  static const _base = 'assets/content';

  Locale _locale;
  HomeContent? _cache;

  void updateLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    _cache = null;
  }

  Future<HomeContent> load() async {
    if (_cache != null) return _cache!;
    final path = '$_base/${_locale.languageCode}/home/home.json';
    try {
      final raw = await rootBundle.loadString(path);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _cache = HomeContent.fromJson(json);
      return _cache!;
    } catch (_) {
      throw StateError('Home content unavailable for ${_locale.languageCode}');
    }
  }
}
