import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/l10n/supported_locale_resolver.dart';
import 'package:taqwa_academy/core/setup/initial_setup_repository.dart';

class InitialSetupBootstrapResult {
  const InitialSetupBootstrapResult({
    required this.setupCompleted,
    required this.locale,
  });

  final bool setupCompleted;
  final Locale locale;
}

/// Resolves startup locale and whether onboarding should be shown.
class InitialSetupBootstrap {
  const InitialSetupBootstrap({
    InitialSetupRepository Function(SharedPreferences prefs)? repositoryFactory,
  }) : _repositoryFactory = repositoryFactory ?? InitialSetupRepository.new;

  final InitialSetupRepository Function(SharedPreferences prefs)
  _repositoryFactory;

  Future<InitialSetupBootstrapResult> resolve({
    required SharedPreferences prefs,
    required LocaleService localeService,
    String? platformLanguageCode,
  }) async {
    final repository = _repositoryFactory(prefs);
    var setupCompleted = repository.isCompleted;
    await localeService.migrateLegacyLocaleSourceIfNeeded();
    final saved = await localeService.getSavedLocale();

    if (!setupCompleted && saved != null) {
      await repository.markCompleted();
      setupCompleted = true;
    }

    final systemCode =
        platformLanguageCode ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;

    // Startup locale priority (new and existing installs):
    // 1) saved locale, 2) supported system language, 3) English.
    final locale =
        saved ?? SupportedLocaleResolver.fromLanguageCode(systemCode);

    return InitialSetupBootstrapResult(
      setupCompleted: setupCompleted,
      locale: locale,
    );
  }
}
