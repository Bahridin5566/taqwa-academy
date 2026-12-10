import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the currently applied app language came from.
enum LocaleSelectionSource {
  /// Derived from the device language on a clean install (not an explicit
  /// user decision — a country suggestion may still be offered).
  system,

  /// Confirmed by the user from a country-based suggestion.
  country,

  /// Chosen explicitly by the user (settings). Highest priority — never
  /// overwritten automatically by geolocation.
  manual,
}

/// Async callback used to change the app locale and wait for persistence and
/// dependency updates to finish before the UI reacts.
typedef LocaleChangeCallback =
    Future<void> Function(Locale locale, LocaleSelectionSource source);

/// Persists and restores the user's locale preference.
///
/// Source of truth for the app language:
/// - `app_locale` — the saved locale;
/// - `app_locale_source` — [LocaleSelectionSource] of that locale;
/// - `language_decision_made` — whether the user made an explicit language
///   decision (confirming/declining a suggestion or choosing in settings).
///   Once set, geolocation never changes the language automatically.
class LocaleService {
  static const defaultLocale = Locale('tg');
  static const supportedLocales = [
    Locale('tg'),
    Locale('ru'),
    Locale('en'),
    Locale('uz'),
  ];

  static const _localeKey = 'app_locale';
  static const _sourceKey = 'app_locale_source';
  static const _decisionKey = 'language_decision_made';

  Future<Locale?> getSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code == null) return null;
    return Locale(code);
  }

  /// Resolves the source of the saved locale.
  ///
  /// Backward compatible: an existing `app_locale` saved before the source was
  /// tracked is treated as an explicit [LocaleSelectionSource.manual] choice.
  Future<LocaleSelectionSource> getLocaleSource() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sourceKey);
    if (raw != null) {
      for (final source in LocaleSelectionSource.values) {
        if (source.name == raw) return source;
      }
      return LocaleSelectionSource.system;
    }
    if (prefs.getString(_localeKey) != null) {
      return LocaleSelectionSource.manual;
    }
    return LocaleSelectionSource.system;
  }

  /// Persists the chosen locale together with its [source].
  ///
  /// A non-system source also records an explicit language decision.
  Future<void> saveLocale(
    Locale locale, {
    required LocaleSelectionSource source,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    await prefs.setString(_sourceKey, source.name);
    if (source != LocaleSelectionSource.system) {
      await prefs.setBool(_decisionKey, true);
    }
  }

  /// One-time migration: stamp a legacy `app_locale` (no recorded source) as an
  /// explicit manual choice so geolocation never overrides it.
  Future<void> migrateLegacyLocaleSourceIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_sourceKey) != null) return;
    if (prefs.getString(_localeKey) == null) return;
    await prefs.setString(_sourceKey, LocaleSelectionSource.manual.name);
    await prefs.setBool(_decisionKey, true);
  }

  /// Whether the user has explicitly decided the app language.
  Future<bool> hasUserDecidedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_decisionKey) ?? false) return true;
    final source = await getLocaleSource();
    return source == LocaleSelectionSource.country ||
        source == LocaleSelectionSource.manual;
  }

  /// Records an explicit language decision without changing the saved locale
  /// (e.g. the user declined a country-based suggestion).
  Future<void> markLanguageDecisionMade() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_decisionKey, true);
  }
}
