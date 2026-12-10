import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_display.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_factory.dart';
import 'package:taqwa_academy/features/prayer_times/data/prayer_location_search_service.dart';
import 'package:taqwa_academy/features/prayer_times/domain/location_search_result.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';
import 'package:flutter/material.dart';

void main() {
  group('PrayerLocationFactory', () {
    test('official Tajik region always sets TJ country and timezone', () {
      final isfara = TajikistanRegionRegistry.byId('isfara')!;
      final location =
          PrayerLocationFactory.createLocationFromOfficialTajikRegion(isfara);
      expect(location.countryCode, 'TJ');
      expect(location.countryName, 'Tajikistan');
      expect(location.timezoneId, 'Asia/Dushanbe');
      expect(location.source, PrayerLocationSource.manual);
      expect(location.matchedRegionId, 'isfara');
    });

    test('Kokand then Isfara does not keep Uzbekistan country', () {
      final kokand = PrayerLocationFactory.createLocationFromGeocodingResult(
        const LocationSearchResult(
          displayCity: 'Qo\'qon',
          displayCountry: 'O\'zbekiston',
          latitude: 40.5286,
          longitude: 70.9425,
          timezoneId: 'Asia/Tashkent',
          countryName: 'Uzbekistan',
          countryCode: 'UZ',
          cityName: 'Kokand',
          source: LocationSearchSource.geocoder,
          dedupeKey: 'kokand|UZ',
        ),
      );
      expect(kokand.countryCode, 'UZ');

      final isfara =
          PrayerLocationFactory.createLocationFromOfficialTajikRegion(
            TajikistanRegionRegistry.byId('isfara')!,
          );
      expect(isfara.countryCode, 'TJ');
      expect(isfara.countryName, 'Tajikistan');
      expect(isfara.matchedRegionId, 'isfara');
      expect(isfara.countryCode, isNot(kokand.countryCode));
    });

    test('geocoding result does not inherit previous matchedRegionId', () {
      final previous =
          PrayerLocationFactory.createLocationFromOfficialTajikRegion(
            TajikistanRegionRegistry.byId('dushanbe')!,
          );
      final kokand = PrayerLocationFactory.createLocationFromGeocodingResult(
        const LocationSearchResult(
          displayCity: 'Kokand',
          displayCountry: 'Uzbekistan',
          latitude: 40.5286,
          longitude: 70.9425,
          timezoneId: 'Asia/Tashkent',
          countryName: 'Uzbekistan',
          countryCode: 'UZ',
          cityName: 'Kokand',
          source: LocationSearchSource.geocoder,
          dedupeKey: 'kokand|uz',
        ),
      );
      expect(kokand.matchedRegionId, isNull);
      expect(kokand.countryCode, isNot(previous.countryCode));
    });

    test('country label localized on four locales', () {
      final location =
          PrayerLocationFactory.createLocationFromOfficialTajikRegion(
            TajikistanRegionRegistry.byId('isfara')!,
          );
      expect(
        PrayerLocationDisplay.locationLabelFor(location, const Locale('tg')),
        'Исфара • Тоҷикистон',
      );
      expect(
        PrayerLocationDisplay.locationLabelFor(location, const Locale('ru')),
        'Исфара • Таджикистан',
      );
      expect(
        PrayerLocationDisplay.locationLabelFor(location, const Locale('en')),
        'Isfara • Tajikistan',
      );
      expect(
        PrayerLocationDisplay.locationLabelFor(location, const Locale('uz')),
        'Isfara • Tojikiston',
      );
    });
  });

  group('PrayerLocationSearchService', () {
    test('local registry matches Cyrillic and Latin aliases', () async {
      final service = PrayerLocationSearchService();
      final khujand = await service.search(query: 'Худ', localeCode: 'ru');
      expect(khujand.results.any((r) => r.regionId == 'khujand'), isTrue);

      final isfara = await service.search(query: 'Is', localeCode: 'en');
      expect(isfara.results.any((r) => r.regionId == 'isfara'), isTrue);
    });

    test('registry preferred over duplicate geocoder key', () async {
      final service = PrayerLocationSearchService();
      final response = await service.search(query: 'Isfara', localeCode: 'en');
      final registryMatches =
          response.results
              .where((r) => r.source == LocationSearchSource.officialRegistry)
              .toList();
      expect(registryMatches, isNotEmpty);
      expect(registryMatches.first.regionId, 'isfara');
    });

    test('query shorter than two characters returns empty', () async {
      final service = PrayerLocationSearchService();
      final response = await service.search(query: 'I', localeCode: 'en');
      expect(response.results, isEmpty);
    });
  });
}
