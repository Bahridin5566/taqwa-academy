import 'package:flutter/material.dart';

import 'package:taqwa_academy/core/l10n/locale_service.dart';

/// Maps device / user language codes to one of the app's supported locales.
class SupportedLocaleResolver {
  SupportedLocaleResolver._();

  static const _supportedCodes = {'tg', 'ru', 'uz', 'en'};

  static Locale fromLanguageCode(String languageCode) {
    final normalized = languageCode.split('_').first.toLowerCase();
    if (_supportedCodes.contains(normalized)) {
      return Locale(normalized);
    }
    return const Locale('en');
  }

  static Locale fromPlatformDispatcher() {
    return fromLanguageCode(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
  }

  static bool isSupported(String languageCode) {
    final normalized = languageCode.split('_').first.toLowerCase();
    return _supportedCodes.contains(normalized);
  }

  static List<Locale> get supportedLocales => LocaleService.supportedLocales;
}
