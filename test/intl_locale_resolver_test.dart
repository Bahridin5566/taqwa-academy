import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:taqwa_academy/core/l10n/intl_locale_resolver.dart';

void main() {
  setUpAll(() async {
    await IntlLocaleResolver.initializeDateFormatting();
  });

  group('IntlLocaleResolver', () {
    test('tg maps to tg_TJ or ru_RU fallback', () {
      final resolved = IntlLocaleResolver.resolve(const Locale('tg'));
      expect(
        resolved == 'tg_TJ' ||
            resolved == IntlLocaleResolver.dateFormatFallback,
        isTrue,
      );
    });

    test('ru maps to ru_RU', () {
      expect(IntlLocaleResolver.resolve(const Locale('ru')), 'ru_RU');
    });

    test('en maps to en_US', () {
      expect(IntlLocaleResolver.resolve(const Locale('en')), 'en_US');
    });

    test('uz maps to uz_UZ', () {
      expect(IntlLocaleResolver.resolve(const Locale('uz')), 'uz_UZ');
    });

    test('yMMMMd does not throw for tg', () {
      expect(
        () => IntlLocaleResolver.yMMMMd(
          const Locale('tg'),
        ).format(DateTime(2026, 7, 14)),
        returnsNormally,
      );
    });

    test('invalid bare tg is never passed to DateFormat', () {
      final format = IntlLocaleResolver.yMMMMd(const Locale('tg'));
      expect(format.locale, isNot('tg'));
    });

    test('resolveLanguageCode never returns bare tg', () {
      final tag = IntlLocaleResolver.resolveLanguageCode('tg');
      expect(tag, isNot('tg'));
      expect(() => DateFormat.yMMMMd(tag), returnsNormally);
    });
  });
}
