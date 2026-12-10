import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// Native display name of a supported language (same in every locale, like a
/// standard language picker).
String languageDisplayName(AppLocalizations l10n, String languageCode) {
  return switch (languageCode) {
    'tg' => l10n.languageTg,
    'ru' => l10n.languageRu,
    'uz' => l10n.languageUz,
    _ => l10n.languageEn,
  };
}

/// Shows a localized, non-destructive language suggestion. Returns `true` when
/// the user accepts switching, `false`/`null` otherwise. Never changes the
/// language itself.
Future<bool?> showLanguageSuggestionDialog(
  BuildContext context, {
  required Locale targetLocale,
  required String countryName,
}) {
  final l10n = AppLocalizations.of(context)!;
  final languageName = languageDisplayName(l10n, targetLocale.languageCode);

  return showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.languageSuggestionTitle),
        content: Text(
          l10n.languageSuggestionMessage(countryName, languageName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.languageSuggestionKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.languageSuggestionSwitch(languageName)),
          ),
        ],
      );
    },
  );
}
