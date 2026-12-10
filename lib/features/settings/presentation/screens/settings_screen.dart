import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/settings/presentation/screens/about_screen.dart';

/// Settings tab — language selection with native language names.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.deps,
    required this.onLocaleChanged,
  });

  final AppDependencies deps;
  final LocaleChangeCallback onLocaleChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _nativeLanguageNames = {
    'tg': 'Тоҷикӣ',
    'ru': 'Русский',
    'en': 'English',
    'uz': 'O‘zbekcha',
  };

  // Guards against overlapping/parallel language changes and re-taps while an
  // awaited change is still in flight.
  bool _changingLocale = false;

  Future<void> _changeLocale(Locale locale) async {
    if (_changingLocale) return;
    setState(() => _changingLocale = true);
    var failed = false;
    try {
      await widget.onLocaleChanged(locale, LocaleSelectionSource.manual);
    } catch (_) {
      // Swallow the error so the gesture Future never completes with an
      // unhandled error; surface a neutral message instead.
      failed = true;
    } finally {
      if (mounted) {
        setState(() => _changingLocale = false);
      } else {
        _changingLocale = false;
      }
    }
    if (failed && mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.languageChangeFailedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeCode = widget.deps.locale.languageCode;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.settingsTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(l10n.settingsLanguage),
            const SizedBox(height: 8),
            ...LocaleService.supportedLocales.map((locale) {
              final selected = locale.languageCode == activeCode;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(_nativeLanguageNames[locale.languageCode]!),
                  trailing:
                      selected
                          ? const Icon(
                            Icons.check_circle,
                            color: Color(0xFF1F4D3A),
                          )
                          : null,
                  // Disabled while a language change is in progress.
                  onTap: _changingLocale ? null : () => _changeLocale(locale),
                ),
              );
            }),
            const SizedBox(height: 24),
            Text(l10n.settingsAbout),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFF1F4D3A),
                ),
                title: Text(l10n.settingsAbout),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
