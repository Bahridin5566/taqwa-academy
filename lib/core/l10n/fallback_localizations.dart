import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Framework localizations (Material/Cupertino) with fallback for tg and uz.
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  static const _frameworkFallback = Locale('ru');

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    final resolved =
        GlobalMaterialLocalizations.delegate.isSupported(locale)
            ? locale
            : _frameworkFallback;
    return GlobalMaterialLocalizations.delegate.load(resolved);
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<MaterialLocalizations> old,
  ) => false;
}

class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  static const _frameworkFallback = Locale('ru');

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    final resolved =
        GlobalCupertinoLocalizations.delegate.isSupported(locale)
            ? locale
            : _frameworkFallback;
    return GlobalCupertinoLocalizations.delegate.load(resolved);
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<CupertinoLocalizations> old,
  ) => false;
}

class FallbackWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const FallbackWidgetsLocalizationsDelegate();

  static const _frameworkFallback = Locale('ru');

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    final resolved =
        GlobalWidgetsLocalizations.delegate.isSupported(locale)
            ? locale
            : _frameworkFallback;
    return GlobalWidgetsLocalizations.delegate.load(resolved);
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<WidgetsLocalizations> old,
  ) => false;
}
