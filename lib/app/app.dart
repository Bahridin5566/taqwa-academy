import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:taqwa_academy/app/app_dependencies.dart';
import 'package:taqwa_academy/app/shell/main_shell.dart';
import 'package:taqwa_academy/core/config/app_brand.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/core/l10n/supported_locale_resolver.dart';
import 'package:taqwa_academy/core/theme/app_theme.dart';
import 'package:taqwa_academy/features/app_update/presentation/app_update_host.dart';
import 'package:taqwa_academy/features/onboarding/domain/first_run_controller.dart';
import 'package:taqwa_academy/features/onboarding/presentation/first_run_gate.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/screens/prayer_location_screen.dart';

class TaqwaAcademyApp extends StatefulWidget {
  const TaqwaAcademyApp({super.key});

  @override
  State<TaqwaAcademyApp> createState() => _TaqwaAcademyAppState();
}

class _TaqwaAcademyAppState extends State<TaqwaAcademyApp> {
  AppDependencies? _deps;
  bool _ready = false;

  // Resolved synchronously from the system so the loading frame and first real
  // frame already use the correct language — no flash of English.
  Locale _activeLocale = SupportedLocaleResolver.fromPlatformDispatcher();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final deps = await AppDependencies.create();
    deps.prayerTimesService.updateLocale(deps.locale);
    if (deps.prayerTimesService.savedLocation != null) {
      await deps.prayerTimesService.refreshSchedules();
    }
    if (!mounted) return;
    setState(() {
      _deps = deps;
      _activeLocale = deps.locale;
      _ready = true;
    });
  }

  Future<void> _setLocale(Locale locale, LocaleSelectionSource source) async {
    final deps = _deps;
    if (deps == null) return;
    await deps.updateLocale(locale, source: source);
    if (!mounted) return;
    setState(() => _activeLocale = locale);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready || _deps == null) {
      return MaterialApp(
        title: AppBrand.name,
        debugShowCheckedModeBanner: false,
        locale: _activeLocale,
        supportedLocales: LocaleService.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          FallbackMaterialLocalizationsDelegate(),
          FallbackWidgetsLocalizationsDelegate(),
          FallbackCupertinoLocalizationsDelegate(),
        ],
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    final deps = _deps!;
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: _activeLocale,
      supportedLocales: LocaleService.supportedLocales,
      localeResolutionCallback: (locale, supported) {
        if (locale == null) {
          return SupportedLocaleResolver.fromPlatformDispatcher();
        }
        return SupportedLocaleResolver.fromLanguageCode(locale.languageCode);
      },
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      home: FirstRunGate(
        controller: FirstRunController(
          prayerTimesService: deps.prayerTimesService,
          localeService: deps.localeService,
          setupRepository: deps.initialSetupRepository,
        ),
        currentLocale: _activeLocale,
        onLocaleChanged: _setLocale,
        openManualLocation: (context) => _openManualLocation(context, deps),
        child: AppUpdateHost(
          child: MainShell(deps: deps, onLocaleChanged: _setLocale),
        ),
      ),
    );
  }

  Future<bool> _openManualLocation(
    BuildContext context,
    AppDependencies deps,
  ) async {
    final result = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => PrayerLocationScreen(deps: deps),
      ),
    );
    return result == true;
  }
}
