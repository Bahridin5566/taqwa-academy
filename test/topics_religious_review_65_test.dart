import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/standards_test_helpers.dart';

const reviewedTopicContentFiles = <String>[
  'faith_dua',
  'faith_shirk',
  'faith_superstitions',
  'faith_fortune_telling',
  'family_honoring_parents',
  'family_children_duties',
  'family_elderly_care',
  'family_kinship',
  'family_restoring_ties',
  'family_obedience_limits',
  'family_non_muslim_relatives',
  'family_property_disputes',
  'life_halal_income',
  'life_honest_trade',
  'life_work_worship',
  'life_diligence',
  'life_buyer_deception',
  'life_hiding_defects',
  'life_honest_measure',
  'life_bribery',
  'life_embezzlement',
  'life_work_time',
  'life_employer_duty',
  'life_worker_rights',
  'life_delayed_wages',
  'life_business_partnership',
  'life_trust_accountability',
  'life_fair_competition',
  'life_keeping_promises',
  'life_wealth_attitude',
  'life_debt_responsibility',
  'life_dangerous_debt',
  'life_repaying_debts',
  'life_wastefulness',
  'life_greed',
  'life_household_budget',
  'life_savings',
  'life_zakat_wealth',
  'life_sadaqah',
  'life_inheritance',
  'life_others_property',
  'life_usury',
  'life_time_value',
  'life_daily_planning',
  'life_procrastination',
  'life_balance',
  'life_discipline',
  'life_sleep_routine',
  'life_early_morning',
  'life_rest',
  'life_internet_time',
  'life_finishing_tasks',
  'life_neighbors_rights',
  'life_helping_needy',
  'life_public_responsibility',
  'life_law_compliance',
  'life_environment',
  'life_public_cleanliness',
  'life_online_words',
  'life_unverified_info',
  'life_disagreement_adab',
  'life_helping_hardship',
  'life_non_muslim_justice',
  'life_societal_benefit',
  'life_hard_decisions',
];

void main() {
  const locales = ['ru', 'tg', 'uz', 'en'];

  test('religious review scope is exactly 65 topics', () {
    expect(reviewedTopicContentFiles, hasLength(65));
    expect(reviewedTopicContentFiles.toSet(), hasLength(65));
  });

  test('all 65 topics are wired consistently in every locale', () {
    final root = projectRoot();

    for (final locale in locales) {
      final base = '$root/assets/content/$locale/development_topics';
      final index =
          jsonDecode(File('$base/index.json').readAsStringSync())
              as Map<String, dynamic>;
      final indexedIds =
          (index['topics'] as List<dynamic>)
              .map((topic) => (topic as Map<String, dynamic>)['id'] as String)
              .toSet();

      for (final contentFile in reviewedTopicContentFiles) {
        final topicId = 'topic_$contentFile';
        final manifestFile = File('$base/manifests/$topicId.json');
        final content = File('$base/$contentFile.json');

        expect(indexedIds, contains(topicId), reason: '$locale/$topicId');
        expect(manifestFile.existsSync(), isTrue, reason: '$locale/$topicId');
        expect(content.existsSync(), isTrue, reason: '$locale/$contentFile');

        final manifest =
            jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
        final body =
            jsonDecode(content.readAsStringSync()) as Map<String, dynamic>;

        expect(manifest['id'], topicId, reason: '$locale/$topicId');
        expect(manifest['language'], locale, reason: '$locale/$topicId');
        expect(
          manifest['contentFile'],
          contentFile,
          reason: '$locale/$topicId',
        );
        expect(
          manifest['publicationStatus'],
          'published',
          reason: '$locale/$topicId',
        );
        expect(
          manifest['religiousReviewStatus'],
          isIn(const ['pending', 'notStarted']),
          reason: 'Scholar sign-off is still required: $locale/$topicId',
        );
        expect(body['lessonId'], topicId, reason: '$locale/$topicId');
        expect(body['blocks'], isNotEmpty, reason: '$locale/$topicId');
      }
    }
  });
}
