import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Topics structure 8B', () {
    late TopicsCatalogService catalog;

    setUp(() async {
      catalog = TopicsCatalogService(locale: const Locale('ru'));
      await catalog.ensureLoaded();
    });

    test('loads 236 topics in Russian catalog', () {
      expect(catalog.topicCount, 236);
    });

    test('has six areas with expected counts', () {
      expect(catalog.topicsForArea(DevelopmentAreaId.faith).length, 25);
      expect(catalog.topicsForArea(DevelopmentAreaId.worship).length, 33);
      expect(catalog.topicsForArea(DevelopmentAreaId.heart).length, 32);
      expect(catalog.topicsForArea(DevelopmentAreaId.character).length, 41);
      expect(catalog.topicsForArea(DevelopmentAreaId.family).length, 44);
      expect(
        catalog.topicsForArea(DevelopmentAreaId.lifeResponsibility).length,
        61,
      );
    });

    test('develop_patience is permanent id under character', () {
      final sabr = catalog.topicById('develop_patience');
      expect(sabr, isNotNull);
      expect(sabr!.areaId, DevelopmentAreaId.character);
      expect(sabr.title, 'Сабр');
      expect(catalog.hasPublishedContent('develop_patience'), isTrue);
    });

    test('all catalog topics are published', () {
      expect(
        catalog.topics.where((t) => !catalog.hasPublishedContent(t.id)),
        isEmpty,
      );
    });

    test('what_is_iman manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_what_is_iman');
      expect(manifest, isNotNull);
      expect(manifest!.authoringStatus, 'reviewed');
      expect(manifest.publicationStatus, 'published');
      expect(manifest.contentFile, 'what_is_iman');
      expect(catalog.hasPublishedContent('topic_faith_what_is_iman'), isTrue);
    });

    test('what_is_ibadah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest(
        'topic_worship_what_is_ibadah',
      );
      expect(manifest, isNotNull);
      expect(manifest!.authoringStatus, 'reviewed');
      expect(manifest.publicationStatus, 'published');
      expect(manifest.contentFile, 'what_is_ibadah');
      expect(
        catalog.hasPublishedContent('topic_worship_what_is_ibadah'),
        isTrue,
      );
    });

    test('heart_tawbah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_tawbah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_tawbah');
      expect(catalog.hasPublishedContent('topic_heart_tawbah'), isTrue);
    });

    test(
      'heart_purification_need manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_purification_need',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_purification_need');
        expect(
          catalog.hasPublishedContent('topic_heart_purification_need'),
          isTrue,
        );
      },
    );

    test('worship_sincerity manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_sincerity');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_sincerity');
      expect(catalog.hasPublishedContent('topic_worship_sincerity'), isTrue);
    });

    test('six_pillars manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_six_pillars');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'six_pillars');
      expect(catalog.hasPublishedContent('topic_faith_six_pillars'), isTrue);
    });

    test('belief_in_allah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest(
        'topic_faith_belief_in_allah',
      );
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'belief_in_allah');
      expect(
        catalog.hasPublishedContent('topic_faith_belief_in_allah'),
        isTrue,
      );
    });

    test('tawhid_meaning manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_tawhid_meaning');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'tawhid_meaning');
      expect(catalog.hasPublishedContent('topic_faith_tawhid_meaning'), isTrue);
    });

    test('beautiful_names manifest is published with content file', () async {
      final manifest = await catalog.loadManifest(
        'topic_faith_beautiful_names',
      );
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'beautiful_names');
      expect(
        catalog.hasPublishedContent('topic_faith_beautiful_names'),
        isTrue,
      );
    });

    test('angels manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_angels');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'angels');
      expect(catalog.hasPublishedContent('topic_faith_angels'), isTrue);
    });

    test('faith_books manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_books');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_books');
      expect(catalog.hasPublishedContent('topic_faith_books'), isTrue);
    });

    test('faith_prophets manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_prophets');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_prophets');
      expect(catalog.hasPublishedContent('topic_faith_prophets'), isTrue);
    });

    test('faith_last_day manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_last_day');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_last_day');
      expect(catalog.hasPublishedContent('topic_faith_last_day'), isTrue);
    });

    test('faith_qadar manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_qadar');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_qadar');
      expect(catalog.hasPublishedContent('topic_faith_qadar'), isTrue);
    });

    test(
      'faith_strengthening manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_strengthening',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_strengthening');
        expect(
          catalog.hasPublishedContent('topic_faith_strengthening'),
          isTrue,
        );
      },
    );

    test(
      'faith_strength_weakness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_strength_weakness',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_strength_weakness');
        expect(
          catalog.hasPublishedContent('topic_faith_strength_weakness'),
          isTrue,
        );
      },
    );

    test(
      'faith_live_heart_signs manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_live_heart_signs',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_live_heart_signs');
        expect(
          catalog.hasPublishedContent('topic_faith_live_heart_signs'),
          isTrue,
        );
      },
    );

    test(
      'faith_quran_strengthens manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_quran_strengthens',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_quran_strengthens');
        expect(
          catalog.hasPublishedContent('topic_faith_quran_strengthens'),
          isTrue,
        );
      },
    );

    test(
      'faith_signs_contemplation manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_signs_contemplation',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_signs_contemplation');
        expect(
          catalog.hasPublishedContent('topic_faith_signs_contemplation'),
          isTrue,
        );
      },
    );

    test('faith_in_trials manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_in_trials');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_in_trials');
      expect(catalog.hasPublishedContent('topic_faith_in_trials'), isTrue);
    });

    test('faith_dua manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_dua');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_dua');
      expect(catalog.hasPublishedContent('topic_faith_dua'), isTrue);
    });

    test('faith_shirk manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_faith_shirk');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'faith_shirk');
      expect(catalog.hasPublishedContent('topic_faith_shirk'), isTrue);
    });

    test(
      'faith_superstitions manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_superstitions',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_superstitions');
        expect(
          catalog.hasPublishedContent('topic_faith_superstitions'),
          isTrue,
        );
      },
    );

    test(
      'faith_fortune_telling manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_fortune_telling',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_fortune_telling');
        expect(
          catalog.hasPublishedContent('topic_faith_fortune_telling'),
          isTrue,
        );
      },
    );

    test(
      'faith_tawakkul_causes manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_tawakkul_causes',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_tawakkul_causes');
        expect(
          catalog.hasPublishedContent('topic_faith_tawakkul_causes'),
          isTrue,
        );
      },
    );

    test(
      'faith_religious_doubts manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_religious_doubts',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_religious_doubts');
        expect(
          catalog.hasPublishedContent('topic_faith_religious_doubts'),
          isTrue,
        );
      },
    );

    test(
      'faith_intrusive_thoughts manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_intrusive_thoughts',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_intrusive_thoughts');
        expect(
          catalog.hasPublishedContent('topic_faith_intrusive_thoughts'),
          isTrue,
        );
      },
    );

    test(
      'faith_speaking_without_knowledge manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_speaking_without_knowledge',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_speaking_without_knowledge');
        expect(
          catalog.hasPublishedContent('topic_faith_speaking_without_knowledge'),
          isTrue,
        );
      },
    );

    test(
      'faith_love_fear_hope manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_faith_love_fear_hope',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'faith_love_fear_hope');
        expect(
          catalog.hasPublishedContent('topic_faith_love_fear_hope'),
          isTrue,
        );
      },
    );

    test(
      'worship_following_sunnah manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_following_sunnah',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_following_sunnah');
        expect(
          catalog.hasPublishedContent('topic_worship_following_sunnah'),
          isTrue,
        );
      },
    );

    test('worship_intention manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_intention');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_intention');
      expect(catalog.hasPublishedContent('topic_worship_intention'), isTrue);
    });

    test(
      'worship_small_deeds manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_small_deeds',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_small_deeds');
        expect(
          catalog.hasPublishedContent('topic_worship_small_deeds'),
          isTrue,
        );
      },
    );

    test(
      'worship_obligatory_optional manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_obligatory_optional',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_obligatory_optional');
        expect(
          catalog.hasPublishedContent('topic_worship_obligatory_optional'),
          isTrue,
        );
      },
    );

    test(
      'worship_transforms manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_worship_transforms');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_transforms');
        expect(catalog.hasPublishedContent('topic_worship_transforms'), isTrue);
      },
    );

    test(
      'worship_acceptance_reasons manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_acceptance_reasons',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_acceptance_reasons');
        expect(
          catalog.hasPublishedContent('topic_worship_acceptance_reasons'),
          isTrue,
        );
      },
    );

    test(
      'worship_reduced_reward manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_reduced_reward',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_reduced_reward');
        expect(
          catalog.hasPublishedContent('topic_worship_reduced_reward'),
          isTrue,
        );
      },
    );

    test(
      'worship_spiritual_laziness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_spiritual_laziness',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_spiritual_laziness');
        expect(
          catalog.hasPublishedContent('topic_worship_spiritual_laziness'),
          isTrue,
        );
      },
    );

    test(
      'worship_salah_importance manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_salah_importance',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_salah_importance');
        expect(
          catalog.hasPublishedContent('topic_worship_salah_importance'),
          isTrue,
        );
      },
    );

    test(
      'worship_salah_preparation manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_salah_preparation',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_salah_preparation');
        expect(
          catalog.hasPublishedContent('topic_worship_salah_preparation'),
          isTrue,
        );
      },
    );

    test(
      'worship_five_daily manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_worship_five_daily');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_five_daily');
        expect(catalog.hasPublishedContent('topic_worship_five_daily'), isTrue);
      },
    );

    test(
      'worship_salah_on_time manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_salah_on_time',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_salah_on_time');
        expect(
          catalog.hasPublishedContent('topic_worship_salah_on_time'),
          isTrue,
        );
      },
    );

    test('worship_khushu manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_khushu');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_khushu');
      expect(catalog.hasPublishedContent('topic_worship_khushu'), isTrue);
    });

    test('worship_mosque manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_mosque');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_mosque');
      expect(catalog.hasPublishedContent('topic_worship_mosque'), isTrue);
    });

    test('worship_jumuah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_jumuah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_jumuah');
      expect(catalog.hasPublishedContent('topic_worship_jumuah'), isTrue);
    });

    test(
      'worship_witr_night manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_worship_witr_night');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_witr_night');
        expect(catalog.hasPublishedContent('topic_worship_witr_night'), isTrue);
      },
    );

    test(
      'worship_missed_prayers manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_missed_prayers',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_missed_prayers');
        expect(
          catalog.hasPublishedContent('topic_worship_missed_prayers'),
          isTrue,
        );
      },
    );

    test(
      'worship_salah_mistakes manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_salah_mistakes',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_salah_mistakes');
        expect(
          catalog.hasPublishedContent('topic_worship_salah_mistakes'),
          isTrue,
        );
      },
    );

    test('worship_fasting manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_fasting');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_fasting');
      expect(catalog.hasPublishedContent('topic_worship_fasting'), isTrue);
    });

    test('worship_zakat manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_zakat');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_zakat');
      expect(catalog.hasPublishedContent('topic_worship_zakat'), isTrue);
    });

    test('worship_sadaqah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_sadaqah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_sadaqah');
      expect(catalog.hasPublishedContent('topic_worship_sadaqah'), isTrue);
    });

    test(
      'worship_quran_reading manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_quran_reading',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_quran_reading');
        expect(
          catalog.hasPublishedContent('topic_worship_quran_reading'),
          isTrue,
        );
      },
    );

    test('worship_dhikr manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_dhikr');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_dhikr');
      expect(catalog.hasPublishedContent('topic_worship_dhikr'), isTrue);
    });

    test('worship_dua manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_dua');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_dua');
      expect(catalog.hasPublishedContent('topic_worship_dua'), isTrue);
    });

    test('worship_tawbah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_tawbah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_tawbah');
      expect(catalog.hasPublishedContent('topic_worship_tawbah'), isTrue);
    });

    test('worship_hajj manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_hajj');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_hajj');
      expect(catalog.hasPublishedContent('topic_worship_hajj'), isTrue);
    });

    test('worship_udhiyah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_udhiyah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_udhiyah');
      expect(catalog.hasPublishedContent('topic_worship_udhiyah'), isTrue);
    });

    test('worship_istikhara manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_istikhara');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_istikhara');
      expect(catalog.hasPublishedContent('topic_worship_istikhara'), isTrue);
    });

    test('worship_fajr manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_worship_fajr');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'worship_fajr');
      expect(catalog.hasPublishedContent('topic_worship_fajr'), isTrue);
    });

    test(
      'worship_morning_evening_adhkar manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_morning_evening_adhkar',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_morning_evening_adhkar');
        expect(
          catalog.hasPublishedContent('topic_worship_morning_evening_adhkar'),
          isTrue,
        );
      },
    );

    test(
      'worship_dua_before_sleep manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_worship_dua_before_sleep',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'worship_dua_before_sleep');
        expect(
          catalog.hasPublishedContent('topic_worship_dua_before_sleep'),
          isTrue,
        );
      },
    );

    test('heart_ikhlas manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_ikhlas');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_ikhlas');
      expect(catalog.hasPublishedContent('topic_heart_ikhlas'), isTrue);
    });

    test('heart_muhasaba manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_muhasaba');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_muhasaba');
      expect(catalog.hasPublishedContent('topic_heart_muhasaba'), isTrue);
    });

    test('heart_muraqaba manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_muraqaba');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_muraqaba');
      expect(catalog.hasPublishedContent('topic_heart_muraqaba'), isTrue);
    });

    test('heart_love_allah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_love_allah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_love_allah');
      expect(catalog.hasPublishedContent('topic_heart_love_allah'), isTrue);
    });

    test('heart_fear_hope manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_fear_hope');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_fear_hope');
      expect(catalog.hasPublishedContent('topic_heart_fear_hope'), isTrue);
    });

    test('heart_haya manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_haya');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_haya');
      expect(catalog.hasPublishedContent('topic_heart_haya'), isTrue);
    });

    test('heart_ridha manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_ridha');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_ridha');
      expect(catalog.hasPublishedContent('topic_heart_ridha'), isTrue);
    });

    test('heart_tawakkul manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_tawakkul');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_tawakkul');
      expect(catalog.hasPublishedContent('topic_heart_tawakkul'), isTrue);
    });

    test('heart_shukr manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_shukr');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_shukr');
      expect(catalog.hasPublishedContent('topic_heart_shukr'), isTrue);
    });

    test('heart_zuhd manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_zuhd');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_zuhd');
      expect(catalog.hasPublishedContent('topic_heart_zuhd'), isTrue);
    });

    test('heart_riya manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_riya');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_riya');
      expect(catalog.hasPublishedContent('topic_heart_riya'), isTrue);
    });

    test(
      'heart_self_admiration manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_self_admiration',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_self_admiration');
        expect(
          catalog.hasPublishedContent('topic_heart_self_admiration'),
          isTrue,
        );
      },
    );

    test('heart_arrogance manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_arrogance');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_arrogance');
      expect(catalog.hasPublishedContent('topic_heart_arrogance'), isTrue);
    });

    test('heart_envy manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_envy');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_envy');
      expect(catalog.hasPublishedContent('topic_heart_envy'), isTrue);
    });

    test('heart_malice manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_malice');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_malice');
      expect(catalog.hasPublishedContent('topic_heart_malice'), isTrue);
    });

    test(
      'heart_worldly_love manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_heart_worldly_love');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_worldly_love');
        expect(catalog.hasPublishedContent('topic_heart_worldly_love'), isTrue);
      },
    );

    test('heart_greed manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_greed');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_greed');
      expect(catalog.hasPublishedContent('topic_heart_greed'), isTrue);
    });

    test('heart_praise_love manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_praise_love');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_praise_love');
      expect(catalog.hasPublishedContent('topic_heart_praise_love'), isTrue);
    });

    test(
      'heart_bad_opinion_allah manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_bad_opinion_allah',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_bad_opinion_allah');
        expect(
          catalog.hasPublishedContent('topic_heart_bad_opinion_allah'),
          isTrue,
        );
      },
    );

    test('heart_despair manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_despair');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_despair');
      expect(catalog.hasPublishedContent('topic_heart_despair'), isTrue);
    });

    test(
      'heart_heedlessness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_heart_heedlessness');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_heedlessness');
        expect(catalog.hasPublishedContent('topic_heart_heedlessness'), isTrue);
      },
    );

    test('heart_hardness manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_hardness');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_hardness');
      expect(catalog.hasPublishedContent('topic_heart_hardness'), isTrue);
    });

    test('heart_emptiness manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_emptiness');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_emptiness');
      expect(catalog.hasPublishedContent('topic_heart_emptiness'), isTrue);
    });

    test('heart_revival manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_revival');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_revival');
      expect(catalog.hasPublishedContent('topic_heart_revival'), isTrue);
    });

    test('heart_sin_impact manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_heart_sin_impact');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'heart_sin_impact');
      expect(catalog.hasPublishedContent('topic_heart_sin_impact'), isTrue);
    });

    test(
      'heart_quran_impact manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_heart_quran_impact');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_quran_impact');
        expect(catalog.hasPublishedContent('topic_heart_quran_impact'), isTrue);
      },
    );

    test(
      'heart_contemplation manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_contemplation',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_contemplation');
        expect(
          catalog.hasPublishedContent('topic_heart_contemplation'),
          isTrue,
        );
      },
    );

    test(
      'heart_anxiety_faith manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_anxiety_faith',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_anxiety_faith');
        expect(
          catalog.hasPublishedContent('topic_heart_anxiety_faith'),
          isTrue,
        );
      },
    );

    test(
      'heart_return_after_fall manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_return_after_fall',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_return_after_fall');
        expect(
          catalog.hasPublishedContent('topic_heart_return_after_fall'),
          isTrue,
        );
      },
    );

    test(
      'heart_sincere_repentance manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_heart_sincere_repentance',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'heart_sincere_repentance');
        expect(
          catalog.hasPublishedContent('topic_heart_sincere_repentance'),
          isTrue,
        );
      },
    );

    test(
      'character_good_akhlaq manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_good_akhlaq',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'character_good_akhlaq');
        expect(
          catalog.hasPublishedContent('topic_character_good_akhlaq'),
          isTrue,
        );
      },
    );

    test(
      'family_marriage_goals manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_marriage_goals',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_marriage_goals');
        expect(
          catalog.hasPublishedContent('topic_family_marriage_goals'),
          isTrue,
        );
      },
    );

    test(
      'family_spouse_choice manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_spouse_choice',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_spouse_choice');
        expect(
          catalog.hasPublishedContent('topic_family_spouse_choice'),
          isTrue,
        );
      },
    );

    test(
      'family_marriage_prep manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_marriage_prep',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_marriage_prep');
        expect(
          catalog.hasPublishedContent('topic_family_marriage_prep'),
          isTrue,
        );
      },
    );

    test(
      'family_spouse_rights manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_spouse_rights',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_spouse_rights');
        expect(
          catalog.hasPublishedContent('topic_family_spouse_rights'),
          isTrue,
        );
      },
    );

    test(
      'family_mutual_respect manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_mutual_respect',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_mutual_respect');
        expect(
          catalog.hasPublishedContent('topic_family_mutual_respect'),
          isTrue,
        );
      },
    );

    test('family_love_mercy manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_love_mercy');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_love_mercy');
      expect(catalog.hasPublishedContent('topic_family_love_mercy'), isTrue);
    });

    test('family_provision manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_provision');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_provision');
      expect(catalog.hasPublishedContent('topic_family_provision'), isTrue);
    });

    test(
      'family_household_duties manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_household_duties',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_household_duties');
        expect(
          catalog.hasPublishedContent('topic_family_household_duties'),
          isTrue,
        );
      },
    );

    test('family_jealousy manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_jealousy');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_jealousy');
      expect(catalog.hasPublishedContent('topic_family_jealousy'), isTrue);
    });

    test('family_secrets manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_secrets');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_secrets');
      expect(catalog.hasPublishedContent('topic_family_secrets'), isTrue);
    });

    test('family_conflicts manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_conflicts');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_conflicts');
      expect(catalog.hasPublishedContent('topic_family_conflicts'), isTrue);
    });

    test(
      'family_spousal_forgiveness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_spousal_forgiveness',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_spousal_forgiveness');
        expect(
          catalog.hasPublishedContent('topic_family_spousal_forgiveness'),
          isTrue,
        );
      },
    );

    test(
      'family_relatives_interference manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_relatives_interference',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_relatives_interference');
        expect(
          catalog.hasPublishedContent('topic_family_relatives_interference'),
          isTrue,
        );
      },
    );

    test('family_divorce manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_divorce');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_divorce');
      expect(catalog.hasPublishedContent('topic_family_divorce'), isTrue);
    });

    test(
      'family_post_divorce_rights manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_post_divorce_rights',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_post_divorce_rights');
        expect(
          catalog.hasPublishedContent('topic_family_post_divorce_rights'),
          isTrue,
        );
      },
    );

    test(
      'family_children_amanah manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_children_amanah',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_children_amanah');
        expect(
          catalog.hasPublishedContent('topic_family_children_amanah'),
          isTrue,
        );
      },
    );

    test(
      'family_parent_responsibility manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_parent_responsibility',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_parent_responsibility');
        expect(
          catalog.hasPublishedContent('topic_family_parent_responsibility'),
          isTrue,
        );
      },
    );

    test(
      'family_children_faith manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_children_faith',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_children_faith');
        expect(
          catalog.hasPublishedContent('topic_family_children_faith'),
          isTrue,
        );
      },
    );

    test(
      'family_teaching_salah manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_teaching_salah',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_teaching_salah');
        expect(
          catalog.hasPublishedContent('topic_family_teaching_salah'),
          isTrue,
        );
      },
    );

    test('family_discipline manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_discipline');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_discipline');
      expect(catalog.hasPublishedContent('topic_family_discipline'), isTrue);
    });

    test(
      'family_child_humiliation manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_child_humiliation',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_child_humiliation');
        expect(
          catalog.hasPublishedContent('topic_family_child_humiliation'),
          isTrue,
        );
      },
    );

    test(
      'family_fairness_children manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_fairness_children',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_fairness_children');
        expect(
          catalog.hasPublishedContent('topic_family_fairness_children'),
          isTrue,
        );
      },
    );

    test(
      'family_parent_example manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_parent_example',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_parent_example');
        expect(
          catalog.hasPublishedContent('topic_family_parent_example'),
          isTrue,
        );
      },
    );

    test(
      'family_adolescence manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_family_adolescence');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_adolescence');
        expect(catalog.hasPublishedContent('topic_family_adolescence'), isTrue);
      },
    );

    test(
      'family_children_internet manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_children_internet',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_children_internet');
        expect(
          catalog.hasPublishedContent('topic_family_children_internet'),
          isTrue,
        );
      },
    );

    test(
      'family_children_education manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_children_education',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_children_education');
        expect(
          catalog.hasPublishedContent('topic_family_children_education'),
          isTrue,
        );
      },
    );

    test(
      'family_withdrawn_child manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_withdrawn_child',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_withdrawn_child');
        expect(
          catalog.hasPublishedContent('topic_family_withdrawn_child'),
          isTrue,
        );
      },
    );

    test(
      'family_parents_dua manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_family_parents_dua');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_parents_dua');
        expect(catalog.hasPublishedContent('topic_family_parents_dua'), isTrue);
      },
    );

    test(
      'family_islamic_atmosphere manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_islamic_atmosphere',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_islamic_atmosphere');
        expect(
          catalog.hasPublishedContent('topic_family_islamic_atmosphere'),
          isTrue,
        );
      },
    );

    test(
      'family_joint_worship manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_joint_worship',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_joint_worship');
        expect(
          catalog.hasPublishedContent('topic_family_joint_worship'),
          isTrue,
        );
      },
    );

    test('family_council manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_council');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_council');
      expect(catalog.hasPublishedContent('topic_family_council'), isTrue);
    });

    test(
      'family_hospitality manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_family_hospitality');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_hospitality');
        expect(catalog.hasPublishedContent('topic_family_hospitality'), isTrue);
      },
    );

    test('family_neighbors manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_neighbors');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_neighbors');
      expect(catalog.hasPublishedContent('topic_family_neighbors'), isTrue);
    });

    test('family_budget manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_budget');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_budget');
      expect(catalog.hasPublishedContent('topic_family_budget'), isTrue);
    });

    test(
      'family_internal_debts manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_internal_debts',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_internal_debts');
        expect(
          catalog.hasPublishedContent('topic_family_internal_debts'),
          isTrue,
        );
      },
    );

    test(
      'family_sick_relatives manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_sick_relatives',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_sick_relatives');
        expect(
          catalog.hasPublishedContent('topic_family_sick_relatives'),
          isTrue,
        );
      },
    );

    test(
      'life_istikhara_advice manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_istikhara_advice',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_istikhara_advice');
        expect(
          catalog.hasPublishedContent('topic_life_istikhara_advice'),
          isTrue,
        );
      },
    );

    test(
      'life_success_failure manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_success_failure',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_success_failure');
        expect(
          catalog.hasPublishedContent('topic_life_success_failure'),
          isTrue,
        );
      },
    );

    test(
      'life_property_loss manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_property_loss');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_property_loss');
        expect(catalog.hasPublishedContent('topic_life_property_loss'), isTrue);
      },
    );

    test('life_unemployment manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_unemployment');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_unemployment');
      expect(catalog.hasPublishedContent('topic_life_unemployment'), isTrue);
    });

    test(
      'life_illness_treatment manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_illness_treatment',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_illness_treatment');
        expect(
          catalog.hasPublishedContent('topic_life_illness_treatment'),
          isTrue,
        );
      },
    );

    test(
      'life_death_loved_one manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_death_loved_one',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_death_loved_one');
        expect(
          catalog.hasPublishedContent('topic_life_death_loved_one'),
          isTrue,
        );
      },
    );

    test(
      'life_aging_preparation manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_aging_preparation',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_aging_preparation');
        expect(
          catalog.hasPublishedContent('topic_life_aging_preparation'),
          isTrue,
        );
      },
    );

    test(
      'life_redressing_harm manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_redressing_harm',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_redressing_harm');
        expect(
          catalog.hasPublishedContent('topic_life_redressing_harm'),
          isTrue,
        );
      },
    );

    test(
      'family_honoring_parents manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_honoring_parents',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_honoring_parents');
        expect(
          catalog.hasPublishedContent('topic_family_honoring_parents'),
          isTrue,
        );
      },
    );

    test(
      'family_children_duties manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_children_duties',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_children_duties');
        expect(
          catalog.hasPublishedContent('topic_family_children_duties'),
          isTrue,
        );
      },
    );

    test(
      'family_elderly_care manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_elderly_care',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_elderly_care');
        expect(
          catalog.hasPublishedContent('topic_family_elderly_care'),
          isTrue,
        );
      },
    );

    test('family_kinship manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_family_kinship');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'family_kinship');
      expect(catalog.hasPublishedContent('topic_family_kinship'), isTrue);
    });

    test(
      'family_restoring_ties manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_restoring_ties',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_restoring_ties');
        expect(
          catalog.hasPublishedContent('topic_family_restoring_ties'),
          isTrue,
        );
      },
    );

    test(
      'family_obedience_limits manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_obedience_limits',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_obedience_limits');
        expect(
          catalog.hasPublishedContent('topic_family_obedience_limits'),
          isTrue,
        );
      },
    );

    test(
      'family_non_muslim_relatives manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_non_muslim_relatives',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_non_muslim_relatives');
        expect(
          catalog.hasPublishedContent('topic_family_non_muslim_relatives'),
          isTrue,
        );
      },
    );

    test(
      'family_property_disputes manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_family_property_disputes',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'family_property_disputes');
        expect(
          catalog.hasPublishedContent('topic_family_property_disputes'),
          isTrue,
        );
      },
    );
    test('life_halal_income manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_halal_income');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_halal_income');
      expect(catalog.hasPublishedContent('topic_life_halal_income'), isTrue);
    });

    test('life_honest_trade manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_honest_trade');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_honest_trade');
      expect(catalog.hasPublishedContent('topic_life_honest_trade'), isTrue);
    });

    test('life_work_worship manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_work_worship');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_work_worship');
      expect(catalog.hasPublishedContent('topic_life_work_worship'), isTrue);
    });

    test('life_diligence manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_diligence');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_diligence');
      expect(catalog.hasPublishedContent('topic_life_diligence'), isTrue);
    });

    test(
      'life_buyer_deception manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_buyer_deception',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_buyer_deception');
        expect(
          catalog.hasPublishedContent('topic_life_buyer_deception'),
          isTrue,
        );
      },
    );

    test(
      'life_hiding_defects manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_hiding_defects',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_hiding_defects');
        expect(
          catalog.hasPublishedContent('topic_life_hiding_defects'),
          isTrue,
        );
      },
    );

    test(
      'life_honest_measure manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_honest_measure',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_honest_measure');
        expect(
          catalog.hasPublishedContent('topic_life_honest_measure'),
          isTrue,
        );
      },
    );

    test('life_bribery manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_bribery');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_bribery');
      expect(catalog.hasPublishedContent('topic_life_bribery'), isTrue);
    });

    test('life_embezzlement manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_embezzlement');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_embezzlement');
      expect(catalog.hasPublishedContent('topic_life_embezzlement'), isTrue);
    });

    test('life_work_time manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_work_time');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_work_time');
      expect(catalog.hasPublishedContent('topic_life_work_time'), isTrue);
    });

    test(
      'life_employer_duty manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_employer_duty');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_employer_duty');
        expect(catalog.hasPublishedContent('topic_life_employer_duty'), isTrue);
      },
    );

    test(
      'life_worker_rights manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_worker_rights');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_worker_rights');
        expect(catalog.hasPublishedContent('topic_life_worker_rights'), isTrue);
      },
    );

    test(
      'life_delayed_wages manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_delayed_wages');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_delayed_wages');
        expect(catalog.hasPublishedContent('topic_life_delayed_wages'), isTrue);
      },
    );

    test(
      'life_business_partnership manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_business_partnership',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_business_partnership');
        expect(
          catalog.hasPublishedContent('topic_life_business_partnership'),
          isTrue,
        );
      },
    );

    test(
      'life_trust_accountability manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_trust_accountability',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_trust_accountability');
        expect(
          catalog.hasPublishedContent('topic_life_trust_accountability'),
          isTrue,
        );
      },
    );

    test(
      'life_fair_competition manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_fair_competition',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_fair_competition');
        expect(
          catalog.hasPublishedContent('topic_life_fair_competition'),
          isTrue,
        );
      },
    );

    test(
      'life_keeping_promises manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_keeping_promises',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_keeping_promises');
        expect(
          catalog.hasPublishedContent('topic_life_keeping_promises'),
          isTrue,
        );
      },
    );

    test(
      'life_wealth_attitude manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_wealth_attitude',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_wealth_attitude');
        expect(
          catalog.hasPublishedContent('topic_life_wealth_attitude'),
          isTrue,
        );
      },
    );

    test(
      'life_debt_responsibility manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_debt_responsibility',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_debt_responsibility');
        expect(
          catalog.hasPublishedContent('topic_life_debt_responsibility'),
          isTrue,
        );
      },
    );

    test(
      'life_dangerous_debt manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_dangerous_debt',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_dangerous_debt');
        expect(
          catalog.hasPublishedContent('topic_life_dangerous_debt'),
          isTrue,
        );
      },
    );

    test(
      'life_repaying_debts manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_repaying_debts',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_repaying_debts');
        expect(
          catalog.hasPublishedContent('topic_life_repaying_debts'),
          isTrue,
        );
      },
    );

    test('life_wastefulness manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_wastefulness');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_wastefulness');
      expect(catalog.hasPublishedContent('topic_life_wastefulness'), isTrue);
    });

    test('life_greed manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_greed');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_greed');
      expect(catalog.hasPublishedContent('topic_life_greed'), isTrue);
    });

    test(
      'life_household_budget manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_household_budget',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_household_budget');
        expect(
          catalog.hasPublishedContent('topic_life_household_budget'),
          isTrue,
        );
      },
    );

    test('life_savings manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_savings');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_savings');
      expect(catalog.hasPublishedContent('topic_life_savings'), isTrue);
    });

    test('life_zakat_wealth manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_zakat_wealth');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_zakat_wealth');
      expect(catalog.hasPublishedContent('topic_life_zakat_wealth'), isTrue);
    });

    test('life_sadaqah manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_sadaqah');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_sadaqah');
      expect(catalog.hasPublishedContent('topic_life_sadaqah'), isTrue);
    });

    test('life_inheritance manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_inheritance');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_inheritance');
      expect(catalog.hasPublishedContent('topic_life_inheritance'), isTrue);
    });

    test(
      'life_others_property manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_others_property',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_others_property');
        expect(
          catalog.hasPublishedContent('topic_life_others_property'),
          isTrue,
        );
      },
    );

    test('life_usury manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_usury');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_usury');
      expect(catalog.hasPublishedContent('topic_life_usury'), isTrue);
    });

    test('life_time_value manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_time_value');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_time_value');
      expect(catalog.hasPublishedContent('topic_life_time_value'), isTrue);
    });

    test(
      'life_daily_planning manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_daily_planning',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_daily_planning');
        expect(
          catalog.hasPublishedContent('topic_life_daily_planning'),
          isTrue,
        );
      },
    );

    test(
      'life_procrastination manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_procrastination',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_procrastination');
        expect(
          catalog.hasPublishedContent('topic_life_procrastination'),
          isTrue,
        );
      },
    );

    test('life_balance manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_balance');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_balance');
      expect(catalog.hasPublishedContent('topic_life_balance'), isTrue);
    });

    test('life_discipline manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_discipline');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_discipline');
      expect(catalog.hasPublishedContent('topic_life_discipline'), isTrue);
    });

    test(
      'life_sleep_routine manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_sleep_routine');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_sleep_routine');
        expect(catalog.hasPublishedContent('topic_life_sleep_routine'), isTrue);
      },
    );

    test(
      'life_early_morning manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_early_morning');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_early_morning');
        expect(catalog.hasPublishedContent('topic_life_early_morning'), isTrue);
      },
    );

    test('life_rest manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_rest');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_rest');
      expect(catalog.hasPublishedContent('topic_life_rest'), isTrue);
    });

    test(
      'life_internet_time manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_internet_time');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_internet_time');
        expect(catalog.hasPublishedContent('topic_life_internet_time'), isTrue);
      },
    );

    test(
      'life_finishing_tasks manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_finishing_tasks',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_finishing_tasks');
        expect(
          catalog.hasPublishedContent('topic_life_finishing_tasks'),
          isTrue,
        );
      },
    );

    test(
      'life_neighbors_rights manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_neighbors_rights',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_neighbors_rights');
        expect(
          catalog.hasPublishedContent('topic_life_neighbors_rights'),
          isTrue,
        );
      },
    );

    test(
      'life_helping_needy manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_life_helping_needy');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_helping_needy');
        expect(catalog.hasPublishedContent('topic_life_helping_needy'), isTrue);
      },
    );

    test('life_environment manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_environment');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_environment');
      expect(catalog.hasPublishedContent('topic_life_environment'), isTrue);
    });

    test(
      'life_disagreement_adab manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_disagreement_adab',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_disagreement_adab');
        expect(
          catalog.hasPublishedContent('topic_life_disagreement_adab'),
          isTrue,
        );
      },
    );

    test(
      'life_hard_decisions manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_hard_decisions',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_hard_decisions');
        expect(
          catalog.hasPublishedContent('topic_life_hard_decisions'),
          isTrue,
        );
      },
    );

    test(
      'life_public_responsibility manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_public_responsibility',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_public_responsibility');
        expect(
          catalog.hasPublishedContent('topic_life_public_responsibility'),
          isTrue,
        );
      },
    );

    test('life_online_words manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('topic_life_online_words');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'life_online_words');
      expect(catalog.hasPublishedContent('topic_life_online_words'), isTrue);
    });

    test(
      'life_societal_benefit manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_societal_benefit',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_societal_benefit');
        expect(
          catalog.hasPublishedContent('topic_life_societal_benefit'),
          isTrue,
        );
      },
    );

    test(
      'life_helping_hardship manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_helping_hardship',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_helping_hardship');
        expect(
          catalog.hasPublishedContent('topic_life_helping_hardship'),
          isTrue,
        );
      },
    );

    test(
      'life_unverified_info manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_unverified_info',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_unverified_info');
        expect(
          catalog.hasPublishedContent('topic_life_unverified_info'),
          isTrue,
        );
      },
    );

    test(
      'life_law_compliance manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_law_compliance',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_law_compliance');
        expect(
          catalog.hasPublishedContent('topic_life_law_compliance'),
          isTrue,
        );
      },
    );

    test(
      'life_public_cleanliness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_public_cleanliness',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_public_cleanliness');
        expect(
          catalog.hasPublishedContent('topic_life_public_cleanliness'),
          isTrue,
        );
      },
    );

    test(
      'life_non_muslim_justice manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_life_non_muslim_justice',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'life_non_muslim_justice');
        expect(
          catalog.hasPublishedContent('topic_life_non_muslim_justice'),
          isTrue,
        );
      },
    );

    test('develop_patience manifest is published with content file', () async {
      final manifest = await catalog.loadManifest('develop_patience');
      expect(manifest, isNotNull);
      expect(manifest!.publicationStatus, 'published');
      expect(manifest.contentFile, 'sabr');
      expect(catalog.hasPublishedContent('develop_patience'), isTrue);
    });

    test(
      'topic_character_sidq manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_sidq');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'sidq');
        expect(catalog.hasPublishedContent('topic_character_sidq'), isTrue);
      },
    );

    test(
      'topic_character_hilm manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_hilm');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'hilm');
        expect(catalog.hasPublishedContent('topic_character_hilm'), isTrue);
      },
    );

    test(
      'topic_character_haya manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_haya');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'haya');
        expect(catalog.hasPublishedContent('topic_character_haya'), isTrue);
      },
    );

    test(
      'topic_character_tawadu manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_tawadu');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'tawadu');
        expect(catalog.hasPublishedContent('topic_character_tawadu'), isTrue);
      },
    );

    test(
      'topic_character_rahma manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_rahma');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'rahma');
        expect(catalog.hasPublishedContent('topic_character_rahma'), isTrue);
      },
    );

    test(
      'topic_character_adl manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_adl');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'adl');
        expect(catalog.hasPublishedContent('topic_character_adl'), isTrue);
      },
    );

    test(
      'topic_character_keeping_promise manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_keeping_promise',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'keeping_promise');
        expect(
          catalog.hasPublishedContent('topic_character_keeping_promise'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_reliability manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_reliability',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'reliability');
        expect(
          catalog.hasPublishedContent('topic_character_reliability'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_generosity manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_generosity',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'generosity');
        expect(
          catalog.hasPublishedContent('topic_character_generosity'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_courage manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_courage');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'courage');
        expect(catalog.hasPublishedContent('topic_character_courage'), isTrue);
      },
    );

    test(
      'topic_character_chastity manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_chastity');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'chastity');
        expect(catalog.hasPublishedContent('topic_character_chastity'), isTrue);
      },
    );

    test(
      'topic_character_modesty manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_modesty');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'modesty');
        expect(catalog.hasPublishedContent('topic_character_modesty'), isTrue);
      },
    );

    test(
      'topic_character_forgiveness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_forgiveness',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'forgiveness');
        expect(
          catalog.hasPublishedContent('topic_character_forgiveness'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_gratitude_people manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_gratitude_people',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'gratitude_people');
        expect(
          catalog.hasPublishedContent('topic_character_gratitude_people'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_anger_management manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_anger_management',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'anger_management');
        expect(
          catalog.hasPublishedContent('topic_character_anger_management'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_rudeness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_rudeness');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'rudeness');
        expect(catalog.hasPublishedContent('topic_character_rudeness'), isTrue);
      },
    );

    test(
      'topic_character_lying manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_lying');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'lying');
        expect(catalog.hasPublishedContent('topic_character_lying'), isTrue);
      },
    );

    test(
      'topic_character_gossip manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_gossip');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'gossip');
        expect(catalog.hasPublishedContent('topic_character_gossip'), isTrue);
      },
    );

    test(
      'topic_character_slander manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_slander');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'slander');
        expect(catalog.hasPublishedContent('topic_character_slander'), isTrue);
      },
    );

    test(
      'topic_character_mockery manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_mockery');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'mockery');
        expect(catalog.hasPublishedContent('topic_character_mockery'), isTrue);
      },
    );

    test(
      'topic_character_schadenfreude manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_schadenfreude',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'schadenfreude');
        expect(
          catalog.hasPublishedContent('topic_character_schadenfreude'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_suspicion manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_suspicion',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'suspicion');
        expect(
          catalog.hasPublishedContent('topic_character_suspicion'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_resentment manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_resentment',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'resentment');
        expect(
          catalog.hasPublishedContent('topic_character_resentment'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_stubbornness manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_stubbornness',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'stubbornness');
        expect(
          catalog.hasPublishedContent('topic_character_stubbornness'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_haste manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_haste');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'haste');
        expect(catalog.hasPublishedContent('topic_character_haste'), isTrue);
      },
    );

    test(
      'topic_character_idle_talk manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_idle_talk',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'idle_talk');
        expect(
          catalog.hasPublishedContent('topic_character_idle_talk'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_hypocrisy manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_hypocrisy',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'hypocrisy');
        expect(
          catalog.hasPublishedContent('topic_character_hypocrisy'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_injustice manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_injustice',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'injustice');
        expect(
          catalog.hasPublishedContent('topic_character_injustice'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_ingratitude manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_ingratitude',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'ingratitude');
        expect(
          catalog.hasPublishedContent('topic_character_ingratitude'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_speech_adab manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_speech_adab',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'speech_adab');
        expect(
          catalog.hasPublishedContent('topic_character_speech_adab'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_listening manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_listening',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'listening');
        expect(
          catalog.hasPublishedContent('topic_character_listening'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_giving_advice manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_giving_advice',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'giving_advice');
        expect(
          catalog.hasPublishedContent('topic_character_giving_advice'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_accepting_criticism manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_accepting_criticism',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'accepting_criticism');
        expect(
          catalog.hasPublishedContent('topic_character_accepting_criticism'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_admitting_mistakes manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_admitting_mistakes',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'admitting_mistakes');
        expect(
          catalog.hasPublishedContent('topic_character_admitting_mistakes'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_conflict manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_conflict');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'conflict');
        expect(catalog.hasPublishedContent('topic_character_conflict'), isTrue);
      },
    );

    test(
      'topic_character_respect_elders manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_respect_elders',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'respect_elders');
        expect(
          catalog.hasPublishedContent('topic_character_respect_elders'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_husnuz_zan manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_husnuz_zan',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'husnuz_zan');
        expect(
          catalog.hasPublishedContent('topic_character_husnuz_zan'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_others_rights manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest(
          'topic_character_others_rights',
        );
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'others_rights');
        expect(
          catalog.hasPublishedContent('topic_character_others_rights'),
          isTrue,
        );
      },
    );

    test(
      'topic_character_online manifest is published with content file',
      () async {
        final manifest = await catalog.loadManifest('topic_character_online');
        expect(manifest, isNotNull);
        expect(manifest!.publicationStatus, 'published');
        expect(manifest.contentFile, 'character_online');
        expect(catalog.hasPublishedContent('topic_character_online'), isTrue);
      },
    );

    test('en catalog has 236 topics (8E)', () async {
      final enCatalog = TopicsCatalogService(locale: const Locale('en'));
      await enCatalog.ensureLoaded();
      expect(enCatalog.topicCount, 236);
      expect(enCatalog.hasTopicsCatalog, isTrue);
    });

    test('uz catalog has 236 topics (8D)', () async {
      final uzCatalog = TopicsCatalogService(locale: const Locale('uz'));
      await uzCatalog.ensureLoaded();
      expect(uzCatalog.topicCount, 236);
      expect(uzCatalog.hasTopicsCatalog, isTrue);
    });

    test('all topic ids are unique', () {
      final ids = catalog.topics.map((t) => t.id).toList();
      expect(ids.length, ids.toSet().length);
    });
  });
}
