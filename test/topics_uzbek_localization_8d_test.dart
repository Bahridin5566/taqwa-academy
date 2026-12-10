import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/l10n/fallback_localizations.dart';
import 'package:taqwa_academy/core/l10n/locale_service.dart';
import 'package:taqwa_academy/features/development/data/development_catalog.dart';
import 'package:taqwa_academy/features/development/data/topics_catalog_service.dart';
import 'package:taqwa_academy/features/development/domain/development_area.dart';
import 'package:taqwa_academy/features/development/presentation/screens/topic_preparing_screen.dart';
import 'package:taqwa_academy/features/learning/presentation/widgets/content_unavailable_view.dart';

import 'support/standards_test_helpers.dart';

Future<Map<String, dynamic>> loadAssetJson(String path) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final data = await rootBundle.loadString(path);
  return jsonDecode(data) as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    FlutterError.onError = (details) {
      final message = details.exceptionAsString();
      if (message.contains('google_fonts') ||
          message.contains('Failed to load font')) {
        return;
      }
      FlutterError.presentError(details);
    };
    await AppLocalizations.delegate.load(const Locale('uz'));
  });

  group('Topics Uzbek localization 8D — catalog', () {
    late TopicsCatalogService ruCatalog;
    late TopicsCatalogService tgCatalog;
    late TopicsCatalogService uzCatalog;
    late List<dynamic> ruTopics;
    late List<dynamic> tgTopics;
    late List<dynamic> uzTopics;

    setUp(() async {
      ruCatalog = TopicsCatalogService(locale: const Locale('ru'));
      tgCatalog = TopicsCatalogService(locale: const Locale('tg'));
      uzCatalog = TopicsCatalogService(locale: const Locale('uz'));
      await ruCatalog.ensureLoaded();
      await tgCatalog.ensureLoaded();
      await uzCatalog.ensureLoaded();

      final ruIndex = await loadAssetJson(
        'assets/content/ru/development_topics/index.json',
      );
      final tgIndex = await loadAssetJson(
        'assets/content/tg/development_topics/index.json',
      );
      final uzIndex = await loadAssetJson(
        'assets/content/uz/development_topics/index.json',
      );
      ruTopics = ruIndex['topics'] as List<dynamic>;
      tgTopics = tgIndex['topics'] as List<dynamic>;
      uzTopics = uzIndex['topics'] as List<dynamic>;
    });

    test('uz catalog has 236 topics and 6 areas', () {
      expect(uzCatalog.topicCount, 236);
      expect(uzCatalog.hasTopicsCatalog, isTrue);
      final areas = uzTopics.map((t) => t['area'] as String).toSet();
      expect(areas.length, 6);
    });

    test('area counts match specification', () {
      expect(uzCatalog.topicsForArea(DevelopmentAreaId.faith).length, 25);
      expect(uzCatalog.topicsForArea(DevelopmentAreaId.worship).length, 33);
      expect(uzCatalog.topicsForArea(DevelopmentAreaId.heart).length, 32);
      expect(uzCatalog.topicsForArea(DevelopmentAreaId.character).length, 41);
      expect(uzCatalog.topicsForArea(DevelopmentAreaId.family).length, 44);
      expect(
        uzCatalog.topicsForArea(DevelopmentAreaId.lifeResponsibility).length,
        61,
      );
    });

    test('all Russian and Tajik resourceIds present in Uzbek catalog', () {
      final ruIds = ruTopics.map((t) => t['id'] as String).toList();
      final tgIds = tgTopics.map((t) => t['id'] as String).toList();
      final uzIds = uzTopics.map((t) => t['id'] as String).toList();
      expect(uzIds, ruIds);
      expect(uzIds, tgIds);
    });

    test('order matches Russian and Tajik catalogs', () {
      for (var i = 0; i < ruTopics.length; i++) {
        expect(uzTopics[i]['id'], ruTopics[i]['id']);
        expect(uzTopics[i]['sortOrder'], ruTopics[i]['sortOrder']);
        expect(uzTopics[i]['globalSortOrder'], ruTopics[i]['globalSortOrder']);
        expect(uzTopics[i]['area'], ruTopics[i]['area']);
        expect(uzTopics[i]['id'], tgTopics[i]['id']);
      }
    });

    test('no extra or missing resourceIds', () {
      final ruSet = ruTopics.map((t) => t['id'] as String).toSet();
      final uzSet = uzTopics.map((t) => t['id'] as String).toSet();
      expect(uzSet.difference(ruSet), isEmpty);
      expect(ruSet.difference(uzSet), isEmpty);
    });

    test('titles are Uzbek, not wholesale Russian copy', () {
      var differing = 0;
      for (var i = 0; i < ruTopics.length; i++) {
        final ruTitle = ruTopics[i]['title'] as String;
        final uzTitle = uzTopics[i]['title'] as String;
        expect(uzTitle, isNotEmpty);
        if (uzTitle != ruTitle) differing++;
      }
      expect(differing, greaterThan(200));
      expect(
        uzCatalog.topicById('topic_faith_what_is_iman')!.title,
        'Iymon nima?',
      );
    });

    test('no duplicate titles within each area', () {
      for (final area in DevelopmentAreaId.values) {
        final titles =
            uzCatalog.topicsForArea(area).map((t) => t.title).toList();
        expect(titles.length, titles.toSet().length);
      }
    });

    test('published manifest metadata for what_is_iman on uz', () async {
      final manifest = await uzCatalog.loadManifest('topic_faith_what_is_iman');
      expect(manifest, isNotNull);
      expect(manifest!.authoringStatus, 'reviewed');
      expect(manifest.publicationStatus, 'published');
      expect(manifest.contentFile, 'what_is_iman');
      expect(manifest.lessons, isEmpty);

      final raw = await loadAssetJson(
        'assets/content/uz/development_topics/manifests/topic_faith_what_is_iman.json',
      );
      expect(raw['locale'], 'uz');
      expect(raw['sourceLocale'], 'ru');
      expect(raw['contentReviewStatus'], 'reviewed');
      expect(raw['religiousReviewStatus'], 'pending');
      expect(raw['translationStatus'], 'reviewed');
    });

    test('develop_patience is published on uz', () {
      final sabr = uzCatalog.topicById('develop_patience');
      expect(sabr, isNotNull);
      expect(sabr!.title, 'Sabr');
      expect(uzCatalog.hasPublishedContent('develop_patience'), isTrue);
      expect(uzCatalog.contentFileFor('develop_patience'), 'sabr');
      expect(tgCatalog.hasPublishedContent('develop_patience'), isTrue);
      expect(
        uzCatalog.hasPublishedContent(DevelopmentCatalog.goalDevelopPatience),
        isTrue,
      );
      expect(DevelopmentCatalog.goalDevelopPatience, 'develop_patience');
    });

    test('ru and tg catalogs unchanged', () {
      expect(ruCatalog.topicCount, 236);
      expect(tgCatalog.topicCount, 236);
    });

    test('en catalog has 236 topics with published sabr (8E)', () async {
      final en = TopicsCatalogService(locale: const Locale('en'));
      await en.ensureLoaded();
      expect(en.topicCount, 236);
      expect(en.hasTopicsCatalog, isTrue);
      expect(en.hasPublishedContent('develop_patience'), isTrue);
      expect(en.contentFileFor('develop_patience'), 'sabr');
    });

    test('177 preparing topics are not published on uz', () async {
      var preparingCount = 0;
      for (final topic in uzCatalog.topics) {
        if (topic.id == 'develop_patience') continue;
        if (topic.id == 'topic_faith_what_is_iman') continue;
        if (topic.id == 'topic_worship_what_is_ibadah') continue;
        if (topic.id == 'topic_heart_tawbah') continue;
        if (topic.id == 'topic_heart_purification_need') continue;
        if (topic.id == 'topic_worship_sincerity') continue;
        if (topic.id == 'topic_faith_six_pillars') continue;
        if (topic.id == 'topic_faith_belief_in_allah') continue;
        if (topic.id == 'topic_faith_tawhid_meaning') continue;
        if (topic.id == 'topic_faith_beautiful_names') continue;
        if (topic.id == 'topic_faith_angels') continue;
        if (topic.id == 'topic_faith_books') continue;
        if (topic.id == 'topic_faith_prophets') continue;
        if (topic.id == 'topic_faith_last_day') continue;
        if (topic.id == 'topic_faith_qadar') continue;
        if (topic.id == 'topic_faith_strengthening') continue;
        if (topic.id == 'topic_faith_strength_weakness') continue;
        if (topic.id == 'topic_faith_live_heart_signs') continue;
        if (topic.id == 'topic_faith_quran_strengthens') continue;
        if (topic.id == 'topic_faith_signs_contemplation') continue;
        if (topic.id == 'topic_faith_in_trials') continue;
        if (topic.id == 'topic_faith_dua') continue;
        if (topic.id == 'topic_faith_shirk') continue;
        if (topic.id == 'topic_faith_superstitions') continue;
        if (topic.id == 'topic_faith_fortune_telling') continue;
        if (topic.id == 'topic_faith_tawakkul_causes') continue;
        if (topic.id == 'topic_faith_religious_doubts') continue;
        if (topic.id == 'topic_faith_intrusive_thoughts') continue;
        if (topic.id == 'topic_faith_speaking_without_knowledge') continue;
        if (topic.id == 'topic_faith_love_fear_hope') continue;
        if (topic.id == 'topic_worship_following_sunnah') continue;
        if (topic.id == 'topic_worship_intention') continue;
        if (topic.id == 'topic_worship_small_deeds') continue;
        if (topic.id == 'topic_worship_obligatory_optional') continue;
        if (topic.id == 'topic_worship_transforms') continue;
        if (topic.id == 'topic_worship_acceptance_reasons') continue;
        if (topic.id == 'topic_worship_reduced_reward') continue;
        if (topic.id == 'topic_worship_spiritual_laziness') continue;
        if (topic.id == 'topic_worship_salah_importance') continue;
        if (topic.id == 'topic_worship_salah_preparation') continue;
        if (topic.id == 'topic_worship_five_daily') continue;
        if (topic.id == 'topic_worship_salah_on_time') continue;
        if (topic.id == 'topic_worship_khushu') continue;
        if (topic.id == 'topic_worship_mosque') continue;
        if (topic.id == 'topic_worship_jumuah') continue;
        if (topic.id == 'topic_worship_witr_night') continue;
        if (topic.id == 'topic_worship_missed_prayers') continue;
        if (topic.id == 'topic_worship_salah_mistakes') continue;
        if (topic.id == 'topic_worship_fasting') continue;
        if (topic.id == 'topic_worship_zakat') continue;
        if (topic.id == 'topic_worship_sadaqah') continue;
        if (topic.id == 'topic_worship_quran_reading') continue;
        if (topic.id == 'topic_worship_dhikr') continue;
        if (topic.id == 'topic_worship_dua') continue;
        if (topic.id == 'topic_worship_tawbah') continue;
        if (topic.id == 'topic_worship_hajj') continue;
        if (topic.id == 'topic_worship_udhiyah') continue;
        if (topic.id == 'topic_worship_istikhara') continue;
        if (topic.id == 'topic_worship_fajr') continue;
        if (topic.id == 'topic_worship_morning_evening_adhkar') continue;
        if (topic.id == 'topic_worship_dua_before_sleep') continue;
        if (topic.id == 'topic_heart_ikhlas') continue;
        if (topic.id == 'topic_heart_muhasaba') continue;
        if (topic.id == 'topic_heart_muraqaba') continue;
        if (topic.id == 'topic_heart_love_allah') continue;
        if (topic.id == 'topic_heart_fear_hope') continue;
        if (topic.id == 'topic_heart_haya') continue;
        if (topic.id == 'topic_heart_ridha') continue;
        if (topic.id == 'topic_heart_tawakkul') continue;
        if (topic.id == 'topic_heart_shukr') continue;
        if (topic.id == 'topic_heart_zuhd') continue;
        if (topic.id == 'topic_heart_riya') continue;
        if (topic.id == 'topic_heart_self_admiration') continue;
        if (topic.id == 'topic_heart_arrogance') continue;
        if (topic.id == 'topic_heart_envy') continue;
        if (topic.id == 'topic_heart_malice') continue;
        if (topic.id == 'topic_heart_worldly_love') continue;
        if (topic.id == 'topic_heart_greed') continue;
        if (topic.id == 'topic_heart_praise_love') continue;
        if (topic.id == 'topic_heart_bad_opinion_allah') continue;
        if (topic.id == 'topic_heart_despair') continue;
        if (topic.id == 'topic_heart_heedlessness') continue;
        if (topic.id == 'topic_heart_hardness') continue;
        if (topic.id == 'topic_heart_emptiness') continue;
        if (topic.id == 'topic_heart_revival') continue;
        if (topic.id == 'topic_heart_sin_impact') continue;
        if (topic.id == 'topic_heart_quran_impact') continue;
        if (topic.id == 'topic_heart_contemplation') continue;
        if (topic.id == 'topic_heart_anxiety_faith') continue;
        if (topic.id == 'topic_heart_return_after_fall') continue;
        if (topic.id == 'topic_heart_sincere_repentance') continue;
        if (topic.id == 'topic_character_good_akhlaq') continue;
        if (topic.id == 'topic_family_marriage_goals') continue;
        if (topic.id == 'topic_family_spouse_choice') continue;
        if (topic.id == 'topic_family_marriage_prep') continue;
        if (topic.id == 'topic_family_spouse_rights') continue;
        if (topic.id == 'topic_family_mutual_respect') continue;
        if (topic.id == 'topic_family_love_mercy') continue;
        if (topic.id == 'topic_family_provision') continue;
        if (topic.id == 'topic_family_household_duties') continue;
        if (topic.id == 'topic_family_jealousy') continue;
        if (topic.id == 'topic_family_secrets') continue;
        if (topic.id == 'topic_family_conflicts') continue;
        if (topic.id == 'topic_family_spousal_forgiveness') continue;
        if (topic.id == 'topic_family_relatives_interference') continue;
        if (topic.id == 'topic_family_divorce') continue;
        if (topic.id == 'topic_family_post_divorce_rights') continue;
        if (topic.id == 'topic_family_children_amanah') continue;
        if (topic.id == 'topic_family_parent_responsibility') continue;
        if (topic.id == 'topic_family_children_faith') continue;
        if (topic.id == 'topic_family_teaching_salah') continue;
        if (topic.id == 'topic_family_discipline') continue;
        if (topic.id == 'topic_family_child_humiliation') continue;
        if (topic.id == 'topic_family_fairness_children') continue;
        if (topic.id == 'topic_family_parent_example') continue;
        if (topic.id == 'topic_family_adolescence') continue;
        if (topic.id == 'topic_family_children_internet') continue;
        if (topic.id == 'topic_family_children_education') continue;
        if (topic.id == 'topic_family_withdrawn_child') continue;
        if (topic.id == 'topic_family_parents_dua') continue;
        if (topic.id == 'topic_family_islamic_atmosphere') continue;
        if (topic.id == 'topic_family_joint_worship') continue;
        if (topic.id == 'topic_family_council') continue;
        if (topic.id == 'topic_family_hospitality') continue;
        if (topic.id == 'topic_family_neighbors') continue;
        if (topic.id == 'topic_family_budget') continue;
        if (topic.id == 'topic_family_internal_debts') continue;
        if (topic.id == 'topic_family_sick_relatives') continue;
        if (topic.id == 'topic_life_istikhara_advice') continue;
        if (topic.id == 'topic_life_success_failure') continue;
        if (topic.id == 'topic_life_property_loss') continue;
        if (topic.id == 'topic_life_unemployment') continue;
        if (topic.id == 'topic_life_illness_treatment') continue;
        if (topic.id == 'topic_life_death_loved_one') continue;
        if (topic.id == 'topic_life_aging_preparation') continue;
        if (topic.id == 'topic_life_redressing_harm') continue;
        if (topic.id == 'topic_family_honoring_parents') continue;
        if (topic.id == 'topic_family_children_duties') continue;
        if (topic.id == 'topic_family_elderly_care') continue;
        if (topic.id == 'topic_family_kinship') continue;
        if (topic.id == 'topic_family_restoring_ties') continue;
        if (topic.id == 'topic_family_obedience_limits') continue;
        if (topic.id == 'topic_family_non_muslim_relatives') continue;
        if (topic.id == 'topic_family_property_disputes') continue;
        if (topic.id == 'topic_life_halal_income') continue;
        if (topic.id == 'topic_life_honest_trade') continue;
        if (topic.id == 'topic_life_work_worship') continue;
        if (topic.id == 'topic_life_diligence') continue;
        if (topic.id == 'topic_life_buyer_deception') continue;
        if (topic.id == 'topic_life_hiding_defects') continue;
        if (topic.id == 'topic_life_honest_measure') continue;
        if (topic.id == 'topic_life_bribery') continue;
        if (topic.id == 'topic_life_embezzlement') continue;
        if (topic.id == 'topic_life_work_time') continue;
        if (topic.id == 'topic_life_employer_duty') continue;
        if (topic.id == 'topic_life_worker_rights') continue;
        if (topic.id == 'topic_life_delayed_wages') continue;
        if (topic.id == 'topic_life_business_partnership') continue;
        if (topic.id == 'topic_life_trust_accountability') continue;
        if (topic.id == 'topic_life_fair_competition') continue;
        if (topic.id == 'topic_life_keeping_promises') continue;
        if (topic.id == 'topic_life_wealth_attitude') continue;
        if (topic.id == 'topic_life_debt_responsibility') continue;
        if (topic.id == 'topic_life_dangerous_debt') continue;
        if (topic.id == 'topic_life_repaying_debts') continue;
        if (topic.id == 'topic_life_wastefulness') continue;
        if (topic.id == 'topic_life_greed') continue;
        if (topic.id == 'topic_life_household_budget') continue;
        if (topic.id == 'topic_life_savings') continue;
        if (topic.id == 'topic_life_zakat_wealth') continue;
        if (topic.id == 'topic_life_sadaqah') continue;
        if (topic.id == 'topic_life_inheritance') continue;
        if (topic.id == 'topic_life_others_property') continue;
        if (topic.id == 'topic_life_usury') continue;
        if (topic.id == 'topic_life_time_value') continue;
        if (topic.id == 'topic_life_daily_planning') continue;
        if (topic.id == 'topic_life_procrastination') continue;
        if (topic.id == 'topic_life_balance') continue;
        if (topic.id == 'topic_life_discipline') continue;
        if (topic.id == 'topic_life_sleep_routine') continue;
        if (topic.id == 'topic_life_early_morning') continue;
        if (topic.id == 'topic_life_rest') continue;
        if (topic.id == 'topic_life_internet_time') continue;
        if (topic.id == 'topic_life_finishing_tasks') continue;
        if (topic.id == 'topic_life_neighbors_rights') continue;
        if (topic.id == 'topic_life_helping_needy') continue;
        if (topic.id == 'topic_life_environment') continue;
        if (topic.id == 'topic_life_disagreement_adab') continue;
        if (topic.id == 'topic_life_hard_decisions') continue;
        if (topic.id == 'topic_life_public_responsibility') continue;
        if (topic.id == 'topic_life_online_words') continue;
        if (topic.id == 'topic_life_societal_benefit') continue;
        if (topic.id == 'topic_life_helping_hardship') continue;
        if (topic.id == 'topic_life_unverified_info') continue;
        if (topic.id == 'topic_life_law_compliance') continue;
        if (topic.id == 'topic_life_public_cleanliness') continue;
        if (topic.id == 'topic_life_non_muslim_justice') continue;
        if (topic.id == 'topic_character_sidq') continue;
        if (topic.id == 'topic_character_hilm') continue;
        if (topic.id == 'topic_character_haya') continue;
        if (topic.id == 'topic_character_tawadu') continue;
        if (topic.id == 'topic_character_rahma') continue;
        if (topic.id == 'topic_character_adl') continue;
        if (topic.id == 'topic_character_keeping_promise') continue;
        if (topic.id == 'topic_character_reliability') continue;
        if (topic.id == 'topic_character_generosity') continue;
        if (topic.id == 'topic_character_courage') continue;
        if (topic.id == 'topic_character_chastity') continue;
        if (topic.id == 'topic_character_modesty') continue;
        if (topic.id == 'topic_character_forgiveness') continue;
        if (topic.id == 'topic_character_gratitude_people') continue;
        if (topic.id == 'topic_character_anger_management') continue;
        if (topic.id == 'topic_character_rudeness') continue;
        if (topic.id == 'topic_character_lying') continue;
        if (topic.id == 'topic_character_gossip') continue;
        if (topic.id == 'topic_character_slander') continue;
        if (topic.id == 'topic_character_mockery') continue;
        if (topic.id == 'topic_character_schadenfreude') continue;
        if (topic.id == 'topic_character_suspicion') continue;
        if (topic.id == 'topic_character_resentment') continue;
        if (topic.id == 'topic_character_stubbornness') continue;
        if (topic.id == 'topic_character_haste') continue;
        if (topic.id == 'topic_character_idle_talk') continue;
        if (topic.id == 'topic_character_hypocrisy') continue;
        if (topic.id == 'topic_character_injustice') continue;
        if (topic.id == 'topic_character_ingratitude') continue;
        if (topic.id == 'topic_character_speech_adab') continue;
        if (topic.id == 'topic_character_listening') continue;
        if (topic.id == 'topic_character_giving_advice') continue;
        if (topic.id == 'topic_character_accepting_criticism') continue;
        if (topic.id == 'topic_character_admitting_mistakes') continue;
        if (topic.id == 'topic_character_conflict') continue;
        if (topic.id == 'topic_character_respect_elders') continue;
        if (topic.id == 'topic_character_husnuz_zan') continue;
        if (topic.id == 'topic_character_others_rights') continue;
        if (topic.id == 'topic_character_online') continue;
        preparingCount++;
        expect(uzCatalog.hasPublishedContent(topic.id), isFalse);
        final manifest = await uzCatalog.loadManifest(topic.id);
        expect(manifest!.publicationStatus, 'preparing');
      }
      expect(preparingCount, 0);
    });

    test('topic_faith_what_is_iman is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_what_is_iman'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_faith_what_is_iman'),
        'what_is_iman',
      );
    });

    test('topic_worship_what_is_ibadah is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_what_is_ibadah'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_what_is_ibadah'),
        'what_is_ibadah',
      );
    });

    test('topic_heart_tawbah is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_heart_tawbah'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_tawbah'), 'heart_tawbah');
    });

    test('topic_heart_purification_need is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_purification_need'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_purification_need'),
        'heart_purification_need',
      );
    });

    test('topic_worship_sincerity is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_worship_sincerity'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_sincerity'),
        'worship_sincerity',
      );
    });

    test('topic_faith_six_pillars is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_six_pillars'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_faith_six_pillars'),
        'six_pillars',
      );
    });

    test('topic_faith_belief_in_allah is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_belief_in_allah'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_belief_in_allah'),
        'belief_in_allah',
      );
    });

    test('topic_faith_tawhid_meaning is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_tawhid_meaning'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_tawhid_meaning'),
        'tawhid_meaning',
      );
    });

    test('topic_faith_beautiful_names is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_beautiful_names'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_beautiful_names'),
        'beautiful_names',
      );
    });

    test('topic_faith_angels is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_angels'), isTrue);
      expect(uzCatalog.contentFileFor('topic_faith_angels'), 'angels');
    });

    test('topic_faith_books is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_books'), isTrue);
      expect(uzCatalog.contentFileFor('topic_faith_books'), 'faith_books');
    });

    test('topic_faith_prophets is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_prophets'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_faith_prophets'),
        'faith_prophets',
      );
    });

    test('topic_faith_last_day is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_last_day'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_faith_last_day'),
        'faith_last_day',
      );
    });

    test('topic_faith_qadar is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_qadar'), isTrue);
      expect(uzCatalog.contentFileFor('topic_faith_qadar'), 'faith_qadar');
    });

    test('topic_faith_strengthening is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_strengthening'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_strengthening'),
        'faith_strengthening',
      );
    });

    test('topic_faith_strength_weakness is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_strength_weakness'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_strength_weakness'),
        'faith_strength_weakness',
      );
    });

    test('topic_faith_live_heart_signs is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_live_heart_signs'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_live_heart_signs'),
        'faith_live_heart_signs',
      );
    });

    test('topic_faith_quran_strengthens is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_quran_strengthens'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_quran_strengthens'),
        'faith_quran_strengthens',
      );
    });

    test('topic_faith_signs_contemplation is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_signs_contemplation'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_signs_contemplation'),
        'faith_signs_contemplation',
      );
    });

    test('topic_faith_in_trials is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_in_trials'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_faith_in_trials'),
        'faith_in_trials',
      );
    });

    test('topic_faith_dua is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_dua'), isTrue);
      expect(uzCatalog.contentFileFor('topic_faith_dua'), 'faith_dua');
    });

    test('topic_faith_shirk is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_faith_shirk'), isTrue);
      expect(uzCatalog.contentFileFor('topic_faith_shirk'), 'faith_shirk');
    });

    test('topic_faith_superstitions is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_superstitions'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_superstitions'),
        'faith_superstitions',
      );
    });

    test('topic_faith_fortune_telling is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_fortune_telling'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_fortune_telling'),
        'faith_fortune_telling',
      );
    });

    test('topic_family_honoring_parents is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_honoring_parents'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_honoring_parents'),
        'family_honoring_parents',
      );
    });

    test('topic_family_children_duties is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_children_duties'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_children_duties'),
        'family_children_duties',
      );
    });

    test('topic_family_elderly_care is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_elderly_care'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_elderly_care'),
        'family_elderly_care',
      );
    });

    test('topic_family_kinship is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_family_kinship'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_kinship'),
        'family_kinship',
      );
    });

    test('topic_family_restoring_ties is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_restoring_ties'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_restoring_ties'),
        'family_restoring_ties',
      );
    });

    test('topic_family_obedience_limits is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_obedience_limits'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_obedience_limits'),
        'family_obedience_limits',
      );
    });

    test('topic_family_non_muslim_relatives is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_non_muslim_relatives'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_non_muslim_relatives'),
        'family_non_muslim_relatives',
      );
    });

    test('topic_family_property_disputes is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_family_property_disputes'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_property_disputes'),
        'family_property_disputes',
      );
    });
    test('topic_life_halal_income is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_halal_income'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_halal_income'),
        'life_halal_income',
      );
    });

    test('topic_life_honest_trade is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_honest_trade'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_honest_trade'),
        'life_honest_trade',
      );
    });

    test('topic_life_work_worship is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_work_worship'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_work_worship'),
        'life_work_worship',
      );
    });

    test('topic_life_diligence is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_diligence'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_diligence'),
        'life_diligence',
      );
    });

    test('topic_life_buyer_deception is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_buyer_deception'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_buyer_deception'),
        'life_buyer_deception',
      );
    });

    test('topic_life_hiding_defects is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_hiding_defects'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_hiding_defects'),
        'life_hiding_defects',
      );
    });

    test('topic_life_honest_measure is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_honest_measure'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_honest_measure'),
        'life_honest_measure',
      );
    });

    test('topic_life_bribery is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_bribery'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_bribery'), 'life_bribery');
    });

    test('topic_life_embezzlement is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_embezzlement'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_embezzlement'),
        'life_embezzlement',
      );
    });

    test('topic_life_work_time is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_work_time'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_work_time'),
        'life_work_time',
      );
    });

    test('topic_life_employer_duty is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_employer_duty'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_employer_duty'),
        'life_employer_duty',
      );
    });

    test('topic_life_worker_rights is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_worker_rights'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_worker_rights'),
        'life_worker_rights',
      );
    });

    test('topic_life_delayed_wages is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_delayed_wages'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_delayed_wages'),
        'life_delayed_wages',
      );
    });

    test('topic_life_business_partnership is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_business_partnership'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_business_partnership'),
        'life_business_partnership',
      );
    });

    test('topic_life_trust_accountability is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_trust_accountability'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_trust_accountability'),
        'life_trust_accountability',
      );
    });

    test('topic_life_fair_competition is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_fair_competition'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_fair_competition'),
        'life_fair_competition',
      );
    });

    test('topic_life_keeping_promises is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_keeping_promises'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_keeping_promises'),
        'life_keeping_promises',
      );
    });

    test('topic_life_wealth_attitude is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_wealth_attitude'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_wealth_attitude'),
        'life_wealth_attitude',
      );
    });

    test('topic_life_debt_responsibility is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_debt_responsibility'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_debt_responsibility'),
        'life_debt_responsibility',
      );
    });

    test('topic_life_dangerous_debt is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_dangerous_debt'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_dangerous_debt'),
        'life_dangerous_debt',
      );
    });

    test('topic_life_repaying_debts is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_repaying_debts'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_repaying_debts'),
        'life_repaying_debts',
      );
    });

    test('topic_life_wastefulness is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_wastefulness'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_wastefulness'),
        'life_wastefulness',
      );
    });

    test('topic_life_greed is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_greed'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_greed'), 'life_greed');
    });

    test('topic_life_household_budget is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_household_budget'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_household_budget'),
        'life_household_budget',
      );
    });

    test('topic_life_savings is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_savings'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_savings'), 'life_savings');
    });

    test('topic_life_zakat_wealth is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_zakat_wealth'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_zakat_wealth'),
        'life_zakat_wealth',
      );
    });

    test('topic_life_sadaqah is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_sadaqah'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_sadaqah'), 'life_sadaqah');
    });

    test('topic_life_inheritance is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_inheritance'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_inheritance'),
        'life_inheritance',
      );
    });

    test('topic_life_others_property is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_others_property'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_others_property'),
        'life_others_property',
      );
    });

    test('topic_life_usury is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_usury'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_usury'), 'life_usury');
    });

    test('topic_life_time_value is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_time_value'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_time_value'),
        'life_time_value',
      );
    });

    test('topic_life_daily_planning is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_daily_planning'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_daily_planning'),
        'life_daily_planning',
      );
    });

    test('topic_life_procrastination is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_procrastination'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_procrastination'),
        'life_procrastination',
      );
    });

    test('topic_life_balance is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_balance'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_balance'), 'life_balance');
    });

    test('topic_life_discipline is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_discipline'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_discipline'),
        'life_discipline',
      );
    });

    test('topic_life_sleep_routine is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_sleep_routine'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_sleep_routine'),
        'life_sleep_routine',
      );
    });

    test('topic_life_early_morning is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_early_morning'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_early_morning'),
        'life_early_morning',
      );
    });

    test('topic_life_rest is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_rest'), isTrue);
      expect(uzCatalog.contentFileFor('topic_life_rest'), 'life_rest');
    });

    test('topic_life_internet_time is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_internet_time'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_internet_time'),
        'life_internet_time',
      );
    });

    test('topic_life_finishing_tasks is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_finishing_tasks'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_finishing_tasks'),
        'life_finishing_tasks',
      );
    });

    test('topic_life_neighbors_rights is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_neighbors_rights'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_neighbors_rights'),
        'life_neighbors_rights',
      );
    });

    test('topic_life_helping_needy is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_helping_needy'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_helping_needy'),
        'life_helping_needy',
      );
    });

    test('topic_life_environment is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_environment'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_environment'),
        'life_environment',
      );
    });

    test('topic_life_disagreement_adab is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_disagreement_adab'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_disagreement_adab'),
        'life_disagreement_adab',
      );
    });

    test('topic_life_hard_decisions is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_hard_decisions'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_hard_decisions'),
        'life_hard_decisions',
      );
    });

    test('topic_life_public_responsibility is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_public_responsibility'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_public_responsibility'),
        'life_public_responsibility',
      );
    });

    test('topic_life_online_words is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_life_online_words'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_online_words'),
        'life_online_words',
      );
    });

    test('topic_life_societal_benefit is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_societal_benefit'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_societal_benefit'),
        'life_societal_benefit',
      );
    });

    test('topic_life_helping_hardship is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_helping_hardship'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_helping_hardship'),
        'life_helping_hardship',
      );
    });

    test('topic_life_unverified_info is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_unverified_info'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_unverified_info'),
        'life_unverified_info',
      );
    });

    test('topic_life_law_compliance is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_law_compliance'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_law_compliance'),
        'life_law_compliance',
      );
    });

    test('topic_life_public_cleanliness is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_public_cleanliness'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_public_cleanliness'),
        'life_public_cleanliness',
      );
    });

    test('topic_life_non_muslim_justice is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_life_non_muslim_justice'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_non_muslim_justice'),
        'life_non_muslim_justice',
      );
    });

    test('topic_character_sidq is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_sidq'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_sidq'), 'sidq');
    });

    test('topic_character_hilm is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_hilm'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_hilm'), 'hilm');
    });

    test('topic_character_haya is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_haya'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_haya'), 'haya');
    });

    test('topic_character_tawadu is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_tawadu'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_tawadu'), 'tawadu');
    });

    test('topic_character_rahma is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_rahma'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_rahma'), 'rahma');
    });

    test('topic_character_adl is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_adl'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_adl'), 'adl');
    });

    test('topic_character_keeping_promise is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_keeping_promise'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_keeping_promise'),
        'keeping_promise',
      );
    });

    test('topic_character_reliability is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_reliability'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_reliability'),
        'reliability',
      );
    });

    test('topic_character_generosity is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_generosity'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_generosity'),
        'generosity',
      );
    });

    test('topic_character_courage is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_courage'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_courage'), 'courage');
    });

    test('topic_character_chastity is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_chastity'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_chastity'), 'chastity');
    });

    test('topic_character_modesty is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_modesty'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_modesty'), 'modesty');
    });

    test('topic_character_forgiveness is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_forgiveness'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_forgiveness'),
        'forgiveness',
      );
    });

    test('topic_character_gratitude_people is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_gratitude_people'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_gratitude_people'),
        'gratitude_people',
      );
    });

    test('topic_character_anger_management is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_anger_management'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_anger_management'),
        'anger_management',
      );
    });

    test('topic_character_rudeness is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_rudeness'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_rudeness'), 'rudeness');
    });

    test('topic_character_lying is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_lying'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_lying'), 'lying');
    });

    test('topic_character_gossip is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_gossip'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_gossip'), 'gossip');
    });

    test('topic_character_slander is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_slander'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_slander'), 'slander');
    });

    test('topic_character_mockery is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_mockery'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_mockery'), 'mockery');
    });

    test('topic_character_schadenfreude is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_schadenfreude'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_schadenfreude'),
        'schadenfreude',
      );
    });

    test('topic_character_suspicion is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_suspicion'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_suspicion'),
        'suspicion',
      );
    });

    test('topic_character_resentment is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_resentment'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_resentment'),
        'resentment',
      );
    });

    test('topic_character_stubbornness is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_stubbornness'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_stubbornness'),
        'stubbornness',
      );
    });

    test('topic_character_haste is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_haste'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_haste'), 'haste');
    });

    test('topic_character_idle_talk is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_idle_talk'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_idle_talk'),
        'idle_talk',
      );
    });

    test('topic_character_hypocrisy is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_hypocrisy'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_hypocrisy'),
        'hypocrisy',
      );
    });

    test('topic_character_injustice is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_injustice'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_injustice'),
        'injustice',
      );
    });

    test('topic_character_ingratitude is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_ingratitude'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_ingratitude'),
        'ingratitude',
      );
    });

    test('topic_character_speech_adab is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_speech_adab'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_speech_adab'),
        'speech_adab',
      );
    });

    test('topic_character_listening is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_listening'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_listening'),
        'listening',
      );
    });

    test('topic_character_giving_advice is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_giving_advice'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_giving_advice'),
        'giving_advice',
      );
    });

    test('topic_character_accepting_criticism is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_accepting_criticism'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_accepting_criticism'),
        'accepting_criticism',
      );
    });

    test('topic_character_admitting_mistakes is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_admitting_mistakes'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_admitting_mistakes'),
        'admitting_mistakes',
      );
    });

    test('topic_character_conflict is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_conflict'), isTrue);
      expect(uzCatalog.contentFileFor('topic_character_conflict'), 'conflict');
    });

    test('topic_character_respect_elders is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_respect_elders'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_respect_elders'),
        'respect_elders',
      );
    });

    test('topic_character_husnuz_zan is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_husnuz_zan'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_husnuz_zan'),
        'husnuz_zan',
      );
    });

    test('topic_character_others_rights is published on uz', () {
      expect(
        uzCatalog.hasPublishedContent('topic_character_others_rights'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_others_rights'),
        'others_rights',
      );
    });

    test('topic_character_online is published on uz', () {
      expect(uzCatalog.hasPublishedContent('topic_character_online'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_character_online'),
        'character_online',
      );
    });

    test('faith_tawakkul_causes is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_tawakkul_causes'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_tawakkul_causes'),
        'faith_tawakkul_causes',
      );
    });

    test('faith_religious_doubts is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_religious_doubts'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_religious_doubts'),
        'faith_religious_doubts',
      );
    });

    test('faith_intrusive_thoughts is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_intrusive_thoughts'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_intrusive_thoughts'),
        'faith_intrusive_thoughts',
      );
    });

    test('faith_speaking_without_knowledge is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_speaking_without_knowledge'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_speaking_without_knowledge'),
        'faith_speaking_without_knowledge',
      );
    });

    test('faith_love_fear_hope is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_faith_love_fear_hope'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_faith_love_fear_hope'),
        'faith_love_fear_hope',
      );
    });

    test('worship_following_sunnah is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_following_sunnah'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_following_sunnah'),
        'worship_following_sunnah',
      );
    });

    test('worship_intention is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_intention'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_intention'),
        'worship_intention',
      );
    });

    test('worship_small_deeds is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_small_deeds'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_small_deeds'),
        'worship_small_deeds',
      );
    });

    test('worship_obligatory_optional is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_obligatory_optional'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_obligatory_optional'),
        'worship_obligatory_optional',
      );
    });

    test('worship_transforms is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_transforms'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_transforms'),
        'worship_transforms',
      );
    });

    test('worship_acceptance_reasons is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_acceptance_reasons'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_acceptance_reasons'),
        'worship_acceptance_reasons',
      );
    });

    test('worship_reduced_reward is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_reduced_reward'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_reduced_reward'),
        'worship_reduced_reward',
      );
    });

    test('worship_spiritual_laziness is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_spiritual_laziness'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_spiritual_laziness'),
        'worship_spiritual_laziness',
      );
    });

    test('worship_salah_importance is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_salah_importance'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_salah_importance'),
        'worship_salah_importance',
      );
    });

    test('worship_salah_preparation is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_salah_preparation'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_salah_preparation'),
        'worship_salah_preparation',
      );
    });

    test('worship_five_daily is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_five_daily'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_five_daily'),
        'worship_five_daily',
      );
    });

    test('worship_salah_on_time is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_salah_on_time'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_salah_on_time'),
        'worship_salah_on_time',
      );
    });

    test('worship_khushu is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_khushu'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_khushu'),
        'worship_khushu',
      );
    });

    test('worship_mosque is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_mosque'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_mosque'),
        'worship_mosque',
      );
    });

    test('worship_jumuah is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_jumuah'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_jumuah'),
        'worship_jumuah',
      );
    });

    test('worship_witr_night is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_witr_night'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_witr_night'),
        'worship_witr_night',
      );
    });

    test('worship_missed_prayers is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_missed_prayers'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_missed_prayers'),
        'worship_missed_prayers',
      );
    });

    test('worship_salah_mistakes is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_salah_mistakes'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_salah_mistakes'),
        'worship_salah_mistakes',
      );
    });

    test('worship_fasting is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_fasting'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_fasting'),
        'worship_fasting',
      );
    });

    test('worship_zakat is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_zakat'), isTrue);
      expect(uzCatalog.contentFileFor('topic_worship_zakat'), 'worship_zakat');
    });

    test('worship_sadaqah is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_sadaqah'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_sadaqah'),
        'worship_sadaqah',
      );
    });

    test('worship_quran_reading is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_quran_reading'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_quran_reading'),
        'worship_quran_reading',
      );
    });

    test('worship_dhikr is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_dhikr'), isTrue);
      expect(uzCatalog.contentFileFor('topic_worship_dhikr'), 'worship_dhikr');
    });

    test('worship_dua is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_dua'), isTrue);
      expect(uzCatalog.contentFileFor('topic_worship_dua'), 'worship_dua');
    });

    test('worship_tawbah is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_tawbah'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_tawbah'),
        'worship_tawbah',
      );
    });

    test('worship_hajj is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_hajj'), isTrue);
      expect(uzCatalog.contentFileFor('topic_worship_hajj'), 'worship_hajj');
    });

    test('worship_udhiyah is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_udhiyah'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_udhiyah'),
        'worship_udhiyah',
      );
    });

    test('worship_istikhara is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_istikhara'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_worship_istikhara'),
        'worship_istikhara',
      );
    });

    test('worship_fajr is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_worship_fajr'), isTrue);
      expect(uzCatalog.contentFileFor('topic_worship_fajr'), 'worship_fajr');
    });

    test('worship_morning_evening_adhkar is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_morning_evening_adhkar'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_morning_evening_adhkar'),
        'worship_morning_evening_adhkar',
      );
    });

    test('worship_dua_before_sleep is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_worship_dua_before_sleep'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_worship_dua_before_sleep'),
        'worship_dua_before_sleep',
      );
    });

    test('heart_ikhlas is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_ikhlas'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_ikhlas'), 'heart_ikhlas');
    });

    test('heart_muhasaba is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_muhasaba'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_muhasaba'),
        'heart_muhasaba',
      );
    });

    test('heart_muraqaba is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_muraqaba'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_muraqaba'),
        'heart_muraqaba',
      );
    });

    test('heart_love_allah is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_love_allah'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_love_allah'),
        'heart_love_allah',
      );
    });

    test('heart_fear_hope is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_fear_hope'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_fear_hope'),
        'heart_fear_hope',
      );
    });

    test('heart_haya is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_haya'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_haya'), 'heart_haya');
    });

    test('heart_ridha is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_ridha'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_ridha'), 'heart_ridha');
    });

    test('heart_tawakkul is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_tawakkul'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_tawakkul'),
        'heart_tawakkul',
      );
    });

    test('heart_shukr is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_shukr'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_shukr'), 'heart_shukr');
    });

    test('heart_zuhd is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_zuhd'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_zuhd'), 'heart_zuhd');
    });

    test('heart_riya is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_riya'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_riya'), 'heart_riya');
    });

    test('heart_self_admiration is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_self_admiration'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_self_admiration'),
        'heart_self_admiration',
      );
    });

    test('heart_arrogance is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_arrogance'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_arrogance'),
        'heart_arrogance',
      );
    });

    test('heart_envy is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_envy'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_envy'), 'heart_envy');
    });

    test('heart_malice is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_malice'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_malice'), 'heart_malice');
    });

    test('heart_worldly_love is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_worldly_love'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_worldly_love'),
        'heart_worldly_love',
      );
    });

    test('heart_greed is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_greed'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_greed'), 'heart_greed');
    });

    test('heart_praise_love is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_praise_love'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_praise_love'),
        'heart_praise_love',
      );
    });

    test('heart_bad_opinion_allah is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_bad_opinion_allah'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_bad_opinion_allah'),
        'heart_bad_opinion_allah',
      );
    });

    test('heart_despair is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_despair'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_despair'), 'heart_despair');
    });

    test('heart_heedlessness is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_heedlessness'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_heedlessness'),
        'heart_heedlessness',
      );
    });

    test('heart_hardness is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_hardness'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_hardness'),
        'heart_hardness',
      );
    });

    test('heart_emptiness is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_emptiness'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_emptiness'),
        'heart_emptiness',
      );
    });

    test('heart_revival is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_revival'), isTrue);
      expect(uzCatalog.contentFileFor('topic_heart_revival'), 'heart_revival');
    });

    test('heart_sin_impact is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_sin_impact'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_sin_impact'),
        'heart_sin_impact',
      );
    });

    test('heart_quran_impact is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_heart_quran_impact'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_heart_quran_impact'),
        'heart_quran_impact',
      );
    });

    test('heart_contemplation is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_contemplation'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_contemplation'),
        'heart_contemplation',
      );
    });

    test('heart_anxiety_faith is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_anxiety_faith'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_anxiety_faith'),
        'heart_anxiety_faith',
      );
    });

    test('heart_return_after_fall is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_return_after_fall'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_return_after_fall'),
        'heart_return_after_fall',
      );
    });

    test('heart_sincere_repentance is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_heart_sincere_repentance'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_heart_sincere_repentance'),
        'heart_sincere_repentance',
      );
    });

    test('character_good_akhlaq is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_character_good_akhlaq'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_character_good_akhlaq'),
        'character_good_akhlaq',
      );
    });

    test('family_marriage_goals is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_marriage_goals'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_marriage_goals'),
        'family_marriage_goals',
      );
    });

    test('family_spouse_choice is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_spouse_choice'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_spouse_choice'),
        'family_spouse_choice',
      );
    });

    test('family_marriage_prep is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_marriage_prep'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_marriage_prep'),
        'family_marriage_prep',
      );
    });

    test('family_spouse_rights is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_spouse_rights'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_spouse_rights'),
        'family_spouse_rights',
      );
    });

    test('family_mutual_respect is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_mutual_respect'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_mutual_respect'),
        'family_mutual_respect',
      );
    });

    test('family_love_mercy is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_love_mercy'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_love_mercy'),
        'family_love_mercy',
      );
    });

    test('family_provision is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_provision'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_provision'),
        'family_provision',
      );
    });

    test('family_household_duties is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_household_duties'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_household_duties'),
        'family_household_duties',
      );
    });

    test('family_jealousy is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_jealousy'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_jealousy'),
        'family_jealousy',
      );
    });

    test('family_secrets is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_secrets'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_secrets'),
        'family_secrets',
      );
    });

    test('family_conflicts is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_conflicts'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_conflicts'),
        'family_conflicts',
      );
    });

    test('family_spousal_forgiveness is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_spousal_forgiveness'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_spousal_forgiveness'),
        'family_spousal_forgiveness',
      );
    });

    test('family_relatives_interference is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_relatives_interference'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_relatives_interference'),
        'family_relatives_interference',
      );
    });

    test('family_divorce is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_divorce'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_divorce'),
        'family_divorce',
      );
    });

    test('family_post_divorce_rights is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_post_divorce_rights'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_post_divorce_rights'),
        'family_post_divorce_rights',
      );
    });

    test('family_children_amanah is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_children_amanah'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_children_amanah'),
        'family_children_amanah',
      );
    });

    test('family_parent_responsibility is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_parent_responsibility'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_parent_responsibility'),
        'family_parent_responsibility',
      );
    });

    test('family_children_faith is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_children_faith'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_children_faith'),
        'family_children_faith',
      );
    });

    test('family_teaching_salah is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_teaching_salah'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_teaching_salah'),
        'family_teaching_salah',
      );
    });

    test('family_discipline is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_discipline'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_discipline'),
        'family_discipline',
      );
    });

    test('family_child_humiliation is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_child_humiliation'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_child_humiliation'),
        'family_child_humiliation',
      );
    });

    test('family_fairness_children is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_fairness_children'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_fairness_children'),
        'family_fairness_children',
      );
    });

    test('family_parent_example is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_parent_example'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_parent_example'),
        'family_parent_example',
      );
    });

    test('family_adolescence is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_adolescence'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_adolescence'),
        'family_adolescence',
      );
    });

    test('family_children_internet is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_children_internet'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_children_internet'),
        'family_children_internet',
      );
    });

    test('family_children_education is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_children_education'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_children_education'),
        'family_children_education',
      );
    });

    test('family_withdrawn_child is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_withdrawn_child'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_withdrawn_child'),
        'family_withdrawn_child',
      );
    });

    test('family_parents_dua is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_parents_dua'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_parents_dua'),
        'family_parents_dua',
      );
    });

    test('family_islamic_atmosphere is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_islamic_atmosphere'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_islamic_atmosphere'),
        'family_islamic_atmosphere',
      );
    });

    test('family_joint_worship is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_joint_worship'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_joint_worship'),
        'family_joint_worship',
      );
    });

    test('family_council is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_council'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_council'),
        'family_council',
      );
    });

    test('family_hospitality is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_hospitality'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_hospitality'),
        'family_hospitality',
      );
    });

    test('family_neighbors is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_neighbors'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_family_neighbors'),
        'family_neighbors',
      );
    });

    test('family_budget is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_family_budget'), isTrue);
      expect(uzCatalog.contentFileFor('topic_family_budget'), 'family_budget');
    });

    test('family_internal_debts is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_internal_debts'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_internal_debts'),
        'family_internal_debts',
      );
    });

    test('family_sick_relatives is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_family_sick_relatives'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_family_sick_relatives'),
        'family_sick_relatives',
      );
    });

    test('life_istikhara_advice is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_life_istikhara_advice'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_istikhara_advice'),
        'life_istikhara_advice',
      );
    });

    test('life_success_failure is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_life_success_failure'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_success_failure'),
        'life_success_failure',
      );
    });

    test('life_property_loss is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_life_property_loss'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_property_loss'),
        'life_property_loss',
      );
    });

    test('life_unemployment is published', () async {
      expect(uzCatalog.hasPublishedContent('topic_life_unemployment'), isTrue);
      expect(
        uzCatalog.contentFileFor('topic_life_unemployment'),
        'life_unemployment',
      );
    });

    test('life_illness_treatment is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_life_illness_treatment'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_illness_treatment'),
        'life_illness_treatment',
      );
    });

    test('life_death_loved_one is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_life_death_loved_one'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_death_loved_one'),
        'life_death_loved_one',
      );
    });

    test('life_aging_preparation is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_life_aging_preparation'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_aging_preparation'),
        'life_aging_preparation',
      );
    });

    test('life_redressing_harm is published', () async {
      expect(
        uzCatalog.hasPublishedContent('topic_life_redressing_harm'),
        isTrue,
      );
      expect(
        uzCatalog.contentFileFor('topic_life_redressing_harm'),
        'life_redressing_harm',
      );
    });

    test('uz apostrophes use U+2018 in development_topics JSON', () {
      final dir = Directory(
        '${projectRoot()}/assets/content/uz/development_topics',
      );
      final badAscii = RegExp(r"(?<=[ogGO])'|(?<=[ogGO])`");
      final badPlaceholder = RegExp(r'\{AP\}');
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.json')) continue;
        final text = entity.readAsStringSync(encoding: utf8);
        expect(badPlaceholder.hasMatch(text), isFalse, reason: entity.path);
        expect(badAscii.hasMatch(text), isFalse, reason: entity.path);
      }
    });
  });

  group('Topics Uzbek localization 8D — UI', () {
    Future<Widget> uzMaterialApp(Widget home) async {
      return MaterialApp(
        locale: const Locale('uz'),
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
        home: home,
      );
    }

    testWidgets('preparing screen is fully Uzbek', (tester) async {
      await tester.pumpWidget(
        await uzMaterialApp(
          const TopicPreparingScreen(topicTitle: 'Iymon nima?'),
        ),
      );
      await tester.pump();

      expect(find.text('Iymon nima?'), findsWidgets);
      expect(find.text('Ushbu material tayyorlanmoqda.'), findsOneWidget);
      expect(
        find.text(
          'Material tahrir, manbalarni tekshirish va diniy ko‘rib chiqishdan keyin ilovaga qo‘shiladi.',
        ),
        findsOneWidget,
      );
      expect(find.text('Tayyorlanmoqda'), findsOneWidget);
      expect(find.text('Mavzular ro‘yxatiga qaytish'), findsOneWidget);
      expect(find.text('Материал находится в подготовке.'), findsNothing);
      expect(find.text('Ин мавод дар ҳоли омодасозӣ аст.'), findsNothing);
      expect(find.text('В разработке'), findsNothing);
    });

    testWidgets('develop_patience unavailable UI is Uzbek, not Russian', (
      tester,
    ) async {
      await tester.pumpWidget(
        await uzMaterialApp(const Scaffold(body: ContentUnavailableView())),
      );
      await tester.pump();

      expect(find.byType(ContentUnavailableView), findsOneWidget);
      expect(find.text('Tarjima vaqtincha mavjud emas.'), findsOneWidget);
      expect(find.textContaining('Сабр'), findsNothing);
      expect(find.textContaining('терпени'), findsNothing);
      expect(find.text('Материал находится в подготовке.'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('long Uzbek titles render at 360px without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const longTitle = 'Folbinlik, sehr-jodu va folbinlarga murojaat qilish';

      await tester.pumpWidget(
        await uzMaterialApp(
          Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(18),
              children: [Text(longTitle, style: const TextStyle(fontSize: 16))],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(longTitle), findsOneWidget);
    });

    testWidgets('long Uzbek titles at textScaleFactor 1.3', (tester) async {
      const title = 'Qiyin qarorlarni qanday qabul qilish kerak';

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: await uzMaterialApp(
            Scaffold(body: Center(child: Text(title))),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(title), findsOneWidget);
    });
  });
}
