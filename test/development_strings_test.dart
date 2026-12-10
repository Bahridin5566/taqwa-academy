import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/presentation/development_strings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<({DevelopmentStrings strings, TopicsCatalogService catalog})> load({
    Locale locale = const Locale('ru'),
  }) async {
    final catalog = TopicsCatalogService(locale: locale);
    await catalog.ensureLoaded();
    await AppLocalizations.delegate.load(locale);
    final l10n = lookupAppLocalizations(locale);
    return (
      strings: DevelopmentStrings(l10n, topicsCatalog: catalog),
      catalog: catalog,
    );
  }

  test('topicTitle uses localized catalog title instead of topic id', () async {
    final loaded = await load();
    expect(
      loaded.strings.topicTitle('topic_character_tawadu'),
      'Смирение',
    );
    expect(
      loaded.strings.topicTitle('topic_character_tawadu'),
      isNot('topic_character_tawadu'),
    );
  });

  test('topicTitle follows active locale catalog', () async {
    final tg = await load(locale: const Locale('tg'));
    expect(
      tg.strings.topicTitle('topic_character_tawadu'),
      'Фурӯтанӣ',
    );

    final uz = await load(locale: const Locale('uz'));
    expect(
      uz.strings.topicTitle('topic_character_tawadu'),
      isNot('topic_character_tawadu'),
    );
    expect(uz.strings.topicTitle('topic_character_tawadu'), isNotEmpty);
  });

  test('topicDescription uses area label for catalog topics', () async {
    final loaded = await load();
    expect(
      loaded.strings.topicDescription('topic_character_tawadu'),
      loaded.strings.areaDescription(
        loaded.catalog.topicById('topic_character_tawadu')!.areaId,
      ),
    );
  });
}
