import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/intl_locale_resolver.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/official_calendar_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_geolocation_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_notification_service.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_schedule_metadata_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_settings_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_cache_repository.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_times_service.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:taqwa_academy/features/prayer_times/presentation/widgets/home_prayer_time_card.dart';
import 'package:timezone/data/latest_all.dart' as tz;

void main() {
  setUpAll(() async {
    tz.initializeTimeZones();
    await IntlLocaleResolver.initializeDateFormatting();
  });

  Future<PrayerTimesService> serviceWithLocation() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locationRepo = PrayerLocationRepository(prefs);
    await locationRepo.save(
      PrayerLocation(
        latitude: 38.5598,
        longitude: 68.7870,
        cityName: 'Dushanbe',
        countryName: 'Tajikistan',
        countryCode: 'TJ',
        timezoneId: 'Asia/Dushanbe',
        updatedAt: DateTime(2026, 7, 14),
        source: PrayerLocationSource.manual,
        matchedRegionId: 'dushanbe',
      ),
    );

    final service = PrayerTimesService(
      locationRepository: locationRepo,
      settingsRepository: PrayerSettingsRepository(prefs),
      cacheRepository: PrayerTimesCacheRepository(prefs),
      officialCacheRepository: OfficialCalendarCacheRepository(prefs),
      metadataRepository: PrayerScheduleMetadataRepository(prefs),
      geolocationService: PrayerGeolocationService(),
      notificationService: PrayerNotificationService.forTesting(),
    );
    await AppLocalizations.delegate.load(const Locale('tg'));
    service.updateLocale(const Locale('tg'));
    await service.refreshSchedules();
    return service;
  }

  Future<PrayerTimesService> emptyService() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return PrayerTimesService(
      locationRepository: PrayerLocationRepository(prefs),
      settingsRepository: PrayerSettingsRepository(prefs),
      cacheRepository: PrayerTimesCacheRepository(prefs),
      officialCacheRepository: OfficialCalendarCacheRepository(prefs),
      metadataRepository: PrayerScheduleMetadataRepository(prefs),
      geolocationService: PrayerGeolocationService(),
      notificationService: PrayerNotificationService.forTesting(),
    );
  }

  Widget wrap(Widget child, {Locale locale = const Locale('tg')}) {
    return MaterialApp(
      locale: locale,
      supportedLocales: LocaleService.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('home card shows only schedule button', (tester) async {
    final service = await serviceWithLocation();
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context)!;
            return HomePrayerTimeCard(
              service: service,
              l10n: l10n,
              onSetupLocation: () {},
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ҷадвал'), findsOneWidget);
    expect(find.textContaining('Дар бораи панҷ намоз'), findsNothing);
    expect(find.textContaining('Манбаъ:'), findsNothing);
    expect(find.textContaining('adhan_dart'), findsNothing);
    expect(find.textContaining('Muslim World League'), findsNothing);
    expect(find.textContaining('Структура намаза'), findsNothing);
    expect(find.textContaining('Тартиби намоз'), findsNothing);
  });

  testWidgets('home card empty state offers city selection', (tester) async {
    final service = await emptyService();

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context)!;
            return HomePrayerTimeCard(
              service: service,
              l10n: l10n,
              onSetupLocation: () {},
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10nKey('tg', 'prayerSelectCity')), findsOneWidget);
    expect(find.textContaining('Дар бораи панҷ намоз'), findsNothing);
  });

  testWidgets('home card renders in ru locale', (tester) async {
    final service = await serviceWithLocation();
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context)!;
            return HomePrayerTimeCard(service: service, l10n: l10n);
          },
        ),
        locale: const Locale('ru'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Расписание'), findsOneWidget);
  });

  testWidgets('home card does not show Hanafi Asr label', (tester) async {
    final service = await serviceWithLocation();
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context)!;
            return HomePrayerTimeCard(service: service, l10n: l10n);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('ҳанафӣ'), findsNothing);
    expect(find.textContaining('Hanafi'), findsNothing);
    expect(find.textContaining('Ханаф'), findsNothing);
  });

  testWidgets('home card has no overflow at 360px text scale 1.3', (
    tester,
  ) async {
    final service = await serviceWithLocation();
    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context)!;
            return HomePrayerTimeCard(service: service, l10n: l10n);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('prayer locale keys parity across tg/ru/en/uz', () {
    const keys = [
      'prayerNameFajr',
      'prayerNameSunrise',
      'prayerNameDhuhr',
      'prayerNameAsr',
      'prayerNameMaghrib',
      'prayerNameIsha',
      'prayerCardSchedule',
      'prayerCardNow',
      'prayerRakaatFardShort',
      'prayerRakaatSunnahShort',
      'prayerRakaatWitrWajib',
      'prayerCurrentStructure',
      'prayerNextStructure',
      'locationSearchHint',
      'locationSearchNoResults',
      'locationSearchOfflineLocalOnly',
      'locationSearchLoading',
      'prayerNotificationBodyTemplate',
      'prayerScheduleColumnPeriod',
      'prayerScheduleColumnStart',
      'prayerScheduleColumnEnd',
      'prayerKarahaBeforeMaghribTitle',
      'prayerKarahaApproximateLabel',
      'prayerKarahaUnavailableForAstronomical',
    ];
    for (final locale in ['tg', 'ru', 'en', 'uz']) {
      final arb = _loadArb(locale);
      for (final key in keys) {
        expect(arb.containsKey(key), isTrue, reason: '$locale missing $key');
      }
    }
  });
}

String l10nKey(String locale, String key) {
  return _loadArb(locale)[key] as String;
}

Map<String, dynamic> _loadArb(String locale) {
  final file = File('lib/l10n/app_$locale.arb');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}
