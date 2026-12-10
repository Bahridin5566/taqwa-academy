import 'package:flutter/material.dart';

/// Single source of truth for mapping a resolved country to a recommended
/// app language, and for deciding whether to surface a language suggestion.
///
/// Base mapping:
/// - `TJ` → `tg`
/// - `UZ` → `uz`
/// - `RU`, `BY`, `KZ`, `KG` → `ru`
/// - any other known country → `en`
class CountryLanguageRecommender {
  const CountryLanguageRecommender();

  /// Recommended locale for [countryCode], or `null` when the country is
  /// unknown/empty (so callers keep the current language and show nothing).
  Locale? recommendedLocale(String? countryCode) {
    final normalized = countryCode?.trim().toUpperCase() ?? '';
    if (normalized.isEmpty) return null;
    return switch (normalized) {
      'TJ' => const Locale('tg'),
      'UZ' => const Locale('uz'),
      'RU' || 'BY' || 'KZ' || 'KG' => const Locale('ru'),
      _ => const Locale('en'),
    };
  }

  /// Returns the locale to suggest, or `null` when no suggestion should be
  /// shown: the user already decided, the country is unknown, or the
  /// recommendation matches the current language.
  Locale? suggestionFor({
    required String? countryCode,
    required Locale currentLocale,
    required bool userHasDecided,
  }) {
    if (userHasDecided) return null;
    final recommended = recommendedLocale(countryCode);
    if (recommended == null) return null;
    if (recommended.languageCode == currentLocale.languageCode) return null;
    return recommended;
  }
}
