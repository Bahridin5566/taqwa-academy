import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/development/presentation/screens/topic_preparing_screen.dart';

void main() {
  testWidgets('TopicPreparingScreen shows Russian placeholder copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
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
        home: const TopicPreparingScreen(topicTitle: 'Что такое иман'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('topic-preparing-view')), findsOneWidget);
    expect(find.text('Что такое иман'), findsWidgets);
    expect(find.text('Материал находится в подготовке.'), findsOneWidget);
    expect(
      find.text(
        'Мы готовим этот материал в соответствии с Кораном, достоверной Сунной и ханафитским мазхабом.',
      ),
      findsOneWidget,
    );
    expect(find.text('В разработке'), findsOneWidget);
    expect(find.text('Вернуться к списку тем'), findsOneWidget);
  });
}
