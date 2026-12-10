import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _locales = ['ru', 'tg', 'uz', 'en'];
const _localizedFields = {
  'title',
  'source',
  'context_source',
  'notes',
  'translation',
  'transliteration',
  'arabic',
};

Map<String, dynamic> _loadItem(String locale, String fileName) {
  return jsonDecode(
        File('assets/content/$locale/duas/items/$fileName').readAsStringSync(),
      )
      as Map<String, dynamic>;
}

List<String> _itemFileNames(String locale) {
  final directory = Directory('assets/content/$locale/duas/items');
  final names =
      directory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .map((file) => file.uri.pathSegments.last)
          .toList()
        ..sort();
  return names;
}

Object? _structuralProjection(Object? value) {
  if (value is List) {
    return value.map(_structuralProjection).toList();
  }
  if (value is Map<String, dynamic>) {
    final result = <String, Object?>{};
    final keys = value.keys.toList()..sort();
    for (final key in keys) {
      if (key == 'item_titles' && value[key] is Map<String, dynamic>) {
        result[key] =
            ((value[key]! as Map<String, dynamic>).keys.toList()..sort());
        continue;
      }
      if (_localizedFields.contains(key)) {
        continue;
      }
      result[key] = _structuralProjection(value[key]);
    }
    return result;
  }
  return value;
}

void _collectFieldValues(
  Object? value,
  String field,
  String path,
  Map<String, String> result,
) {
  if (value is List) {
    for (var index = 0; index < value.length; index++) {
      _collectFieldValues(value[index], field, '$path[$index]', result);
    }
    return;
  }
  if (value is! Map<String, dynamic>) {
    return;
  }
  for (final entry in value.entries) {
    final entryPath = path.isEmpty ? entry.key : '$path.${entry.key}';
    if (entry.key == field && entry.value is String) {
      result[entryPath] = entry.value! as String;
    }
    _collectFieldValues(entry.value, field, entryPath, result);
  }
}

void _collectUserFacingStrings(
  Object? value,
  String path,
  Map<String, String> result,
) {
  if (value is List) {
    for (var index = 0; index < value.length; index++) {
      _collectUserFacingStrings(value[index], '$path[$index]', result);
    }
    return;
  }
  if (value is! Map<String, dynamic>) {
    return;
  }
  for (final entry in value.entries) {
    final entryPath = path.isEmpty ? entry.key : '$path.${entry.key}';
    if (_localizedFields.contains(entry.key) &&
        entry.key != 'arabic' &&
        entry.key != 'transliteration' &&
        entry.value is String) {
      result[entryPath] = entry.value! as String;
    }
    _collectUserFacingStrings(entry.value, entryPath, result);
  }
}

void main() {
  test('dua item file sets are identical in all four locales', () {
    final reference = _itemFileNames('ru');
    for (final locale in _locales.skip(1)) {
      expect(_itemFileNames(locale), reference, reason: locale);
    }
  });

  test('dua item structure and links are identical in all locales', () {
    for (final fileName in _itemFileNames('ru')) {
      final reference = _structuralProjection(_loadItem('ru', fileName));
      for (final locale in _locales.skip(1)) {
        expect(
          _structuralProjection(_loadItem(locale, fileName)),
          reference,
          reason: '$locale/$fileName',
        );
      }
    }
  });

  test('Arabic dua text is identical in all locales', () {
    for (final fileName in _itemFileNames('ru')) {
      final reference = <String, String>{};
      _collectFieldValues(_loadItem('ru', fileName), 'arabic', '', reference);
      for (final locale in _locales.skip(1)) {
        final localized = <String, String>{};
        _collectFieldValues(
          _loadItem(locale, fileName),
          'arabic',
          '',
          localized,
        );
        expect(localized, reference, reason: '$locale/$fileName');
      }
    }
  });

  test(
    'available physical cards have complete text and attribution fields',
    () {
      for (final locale in _locales) {
        for (final fileName in _itemFileNames(locale)) {
          final item = _loadItem(locale, fileName);
          if (item['status'] != 'available' || item['type'] != null) {
            continue;
          }
          if (item.containsKey('notes')) {
            expect(
              (item['notes'] as String?)?.trim(),
              isNotEmpty,
              reason: '$locale/$fileName/notes',
            );
          }
          final entries = item['entries'] as List<dynamic>?;
          expect(entries, isNotNull, reason: '$locale/$fileName/entries');
          expect(entries, isNotEmpty, reason: '$locale/$fileName/entries');
          final itemSource = (item['source'] as String?)?.trim();
          final hasEntrySources = entries!.every((rawEntry) {
            final entry = rawEntry as Map<String, dynamic>;
            return (entry['source'] as String?)?.trim().isNotEmpty ?? false;
          });
          expect(
            itemSource?.isNotEmpty == true || hasEntrySources,
            isTrue,
            reason: '$locale/$fileName/source',
          );
          for (var index = 0; index < entries.length; index++) {
            final entry = entries[index] as Map<String, dynamic>;
            final requiredFields =
                entry['kind'] == 'instruction'
                    ? const ['translation']
                    : const ['arabic', 'transliteration', 'translation'];
            for (final field in requiredFields) {
              expect(
                (entry[field] as String?)?.trim(),
                isNotEmpty,
                reason: '$locale/$fileName/entries[$index].$field',
              );
            }
          }
        }
      }
    },
  );

  test('Uzbek and English card text contains no Cyrillic leakage', () {
    final cyrillic = RegExp(r'[А-Яа-яЁёҒғҚқҲҳҶҷӢӣӮӯ]');
    for (final locale in const ['uz', 'en']) {
      for (final fileName in _itemFileNames(locale)) {
        final strings = <String, String>{};
        _collectUserFacingStrings(_loadItem(locale, fileName), '', strings);
        for (final entry in strings.entries) {
          expect(
            entry.value,
            isNot(matches(cyrillic)),
            reason: '$locale/$fileName/${entry.key}: ${entry.value}',
          );
        }
      }
    }
  });

  test('Tajik card text contains no accidental mixed Latin fragments', () {
    final latin = RegExp(r'[A-Za-z]');
    for (final fileName in _itemFileNames('tg')) {
      final strings = <String, String>{};
      _collectUserFacingStrings(_loadItem('tg', fileName), '', strings);
      for (final entry in strings.entries) {
        final withoutAllowedNames = entry.value
            .replaceAll('Hisnul Muslim', '')
            .replaceAllMapped(
              RegExp(r'(\d)[abc]\b'),
              (match) => match.group(1)!,
            )
            .replaceAll(RegExp(r'`[^`]*`'), '');
        expect(
          withoutAllowedNames,
          isNot(matches(latin)),
          reason: 'tg/$fileName/${entry.key}: ${entry.value}',
        );
      }
    }
  });

  test('card text contains no known corrupted honorific fragments', () {
    final corrupt = RegExp(r'رضi|ALLAH|عنh|عنهма');
    for (final locale in _locales) {
      for (final fileName in _itemFileNames(locale)) {
        final strings = <String, String>{};
        _collectUserFacingStrings(_loadItem(locale, fileName), '', strings);
        for (final entry in strings.entries) {
          expect(
            entry.value,
            isNot(matches(corrupt)),
            reason: '$locale/$fileName/${entry.key}: ${entry.value}',
          );
        }
      }
    }
  });

  test('Tajik dua sources contain no Russian authenticity labels', () {
    for (final fileName in _itemFileNames('tg')) {
      final item = _loadItem('tg', fileName);
      final source = (item['source'] as String? ?? '').toLowerCase();
      expect(
        source,
        isNot(contains('достоверн')),
        reason: 'tg/$fileName/source: $source',
      );
    }
  });
}
