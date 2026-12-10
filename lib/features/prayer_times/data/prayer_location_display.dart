import 'package:flutter/widgets.dart';
import 'package:taqwa_academy/features/prayer_times/data/official/tajikistan_region_registry.dart';
import 'package:taqwa_academy/features/prayer_times/domain/prayer_location.dart';

/// Locale-aware display names for prayer locations.
class PrayerLocationDisplay {
  const PrayerLocationDisplay._();

  static const _countryNames = {
    'tg': {
      'Tajikistan': 'Тоҷикистон',
      'Russia': 'Русия',
      'Turkey': 'Туркия',
      'Türkiye': 'Туркия',
      'United Kingdom': 'Англия',
      'United States': 'ИМА',
      'Uzbekistan': 'Ӯзбекистон',
      'Kazakhstan': 'Қазоқистон',
      'Afghanistan': 'Афғонистон',
    },
    'ru': {
      'Tajikistan': 'Таджикистан',
      'Russia': 'Россия',
      'Turkey': 'Турция',
      'Türkiye': 'Турция',
      'United Kingdom': 'Великобритания',
      'United States': 'США',
      'Uzbekistan': 'Узбекистан',
      'Kazakhstan': 'Казахстан',
      'Afghanistan': 'Афганистан',
    },
    'en': {
      'Tajikistan': 'Tajikistan',
      'Russia': 'Russia',
      'Turkey': 'Turkey',
      'Türkiye': 'Türkiye',
      'United Kingdom': 'United Kingdom',
      'United States': 'United States',
      'Uzbekistan': 'Uzbekistan',
      'Kazakhstan': 'Kazakhstan',
      'Afghanistan': 'Afghanistan',
    },
    'uz': {
      'Tajikistan': 'Tojikiston',
      'Russia': 'Rossiya',
      'Turkey': 'Turkiya',
      'Türkiye': 'Turkiye',
      'United Kingdom': 'Buyuk Britaniya',
      'United States': 'AQSH',
      'Uzbekistan': 'O\'zbekiston',
      'Kazakhstan': 'Qozog\'iston',
      'Afghanistan': 'Afg\'oniston',
    },
  };

  static const _countryCodes = {
    'TJ': 'Tajikistan',
    'UZ': 'Uzbekistan',
    'RU': 'Russia',
    'KZ': 'Kazakhstan',
    'AF': 'Afghanistan',
    'TR': 'Turkey',
    'GB': 'United Kingdom',
    'US': 'United States',
  };

  static const _cityNames = {
    'tg': {
      'Isfara': 'Исфара',
      'Dushanbe': 'Душанбе',
      'Khujand': 'Хуҷанд',
      'Moscow': 'Москва',
      'Istanbul': 'Стамбул',
      'London': 'Лондон',
      'Kokand': 'Қўқон',
    },
    'ru': {
      'Isfara': 'Исфара',
      'Dushanbe': 'Душанбе',
      'Khujand': 'Худжанд',
      'Moscow': 'Москва',
      'Istanbul': 'Стамбул',
      'London': 'Лондон',
      'Kokand': 'Коканд',
    },
    'en': {
      'Isfara': 'Isfara',
      'Dushanbe': 'Dushanbe',
      'Khujand': 'Khujand',
      'Moscow': 'Moscow',
      'Istanbul': 'Istanbul',
      'London': 'London',
      'Kokand': 'Kokand',
    },
    'uz': {
      'Isfara': 'Isfara',
      'Dushanbe': 'Dushanbe',
      'Khujand': 'Xo\'jand',
      'Moscow': 'Moskva',
      'Istanbul': 'Istanbul',
      'London': 'London',
      'Kokand': 'Qo\'qon',
    },
  };

  static String cityName(String raw, Locale locale) {
    final code = locale.languageCode;
    return _cityNames[code]?[raw] ?? raw;
  }

  static String countryName(String raw, Locale locale) {
    if (raw.isEmpty) return '';
    final code = locale.languageCode;
    return _countryNames[code]?[raw] ?? raw;
  }

  static String canonicalCountryName(
    String canonicalEnglish,
    String localeCode,
  ) {
    return _countryNames[localeCode]?[canonicalEnglish] ?? canonicalEnglish;
  }

  static String countryNameFromCode(String countryCode, Locale locale) {
    final canonical = _countryCodes[countryCode.toUpperCase()];
    if (canonical == null) return '';
    return countryName(canonical, locale);
  }

  static String cityNameForLocation(PrayerLocation location, Locale locale) {
    if (location.matchedRegionId != null) {
      final region = TajikistanRegionRegistry.byId(location.matchedRegionId);
      if (region != null) {
        return region.names.forLocale(locale.languageCode);
      }
    }
    return cityName(location.cityName, locale);
  }

  static String countryNameForLocation(PrayerLocation location, Locale locale) {
    if (location.countryCode == 'TJ') {
      return countryName('Tajikistan', locale);
    }
    if (location.countryCode.isNotEmpty) {
      final fromCode = countryNameFromCode(location.countryCode, locale);
      if (fromCode.isNotEmpty) return fromCode;
    }
    return countryName(location.countryName, locale);
  }

  static String locationLabel({
    required String cityName,
    required String countryName,
    required Locale locale,
  }) {
    final city = PrayerLocationDisplay.cityName(cityName, locale);
    final country = PrayerLocationDisplay.countryName(countryName, locale);
    if (country.isEmpty) return city;
    return '$city • $country';
  }

  static String locationLabelFor(PrayerLocation location, Locale locale) {
    final city = cityNameForLocation(location, locale);
    final country = countryNameForLocation(location, locale);
    if (country.isEmpty) return city;
    return '$city • $country';
  }
}
