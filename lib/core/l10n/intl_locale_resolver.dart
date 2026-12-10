import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart' as date_symbol_data;
import 'package:intl/intl.dart';

/// Maps app language codes (tg, ru, en, uz) to intl-compatible locale tags.
///
/// UI strings still use [Locale] from Flutter l10n; this resolver is only for
/// [DateFormat] and other intl APIs that reject bare "tg".
class IntlLocaleResolver {
  IntlLocaleResolver._();

  static const fullLocaleTags = {
    'tg': 'tg_TJ',
    'ru': 'ru_RU',
    'en': 'en_US',
    'uz': 'uz_UZ',
  };

  /// When intl has no symbols for Tajik, date/time formatting falls back here.
  /// UI language is unchanged.
  static const dateFormatFallback = 'ru_RU';

  static bool _dateFormattingInitialized = false;

  /// Call once at app startup before any [DateFormat] use.
  static Future<void> initializeDateFormatting() async {
    if (_dateFormattingInitialized) return;
    final tags = <String>{
      ...fullLocaleTags.values,
      dateFormatFallback,
      'en_US',
    };
    for (final tag in tags) {
      try {
        await date_symbol_data.initializeDateFormatting(tag);
      } on Object {
        // Locale data may be missing on some devices; fallback handles it.
      }
    }
    _dateFormattingInitialized = true;
  }

  /// Resolves [locale] to an intl tag safe for [DateFormat].
  static String resolve(Locale locale) =>
      resolveLanguageCode(locale.languageCode);

  static String resolveLanguageCode(String languageCode) {
    final normalized = languageCode.split('_').first;
    final preferred = fullLocaleTags[normalized] ?? languageCode;
    if (_isValidDateLocale(preferred)) return preferred;
    if (_isValidDateLocale(dateFormatFallback)) return dateFormatFallback;
    return 'en_US';
  }

  static bool _isValidDateLocale(String localeTag) {
    try {
      DateFormat.yMMMMd(localeTag);
      return true;
    } on ArgumentError {
      return false;
    } on Object {
      return false;
    }
  }

  static DateFormat yMMMMd(Locale locale) => DateFormat.yMMMMd(resolve(locale));

  static DateFormat yMMMd(Locale locale) => DateFormat.yMMMd(resolve(locale));

  static DateFormat format(String pattern, Locale locale) =>
      DateFormat(pattern, resolve(locale));
}
