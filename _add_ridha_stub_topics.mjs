/**
 * Add stub topics for ridha-path knowledge links + update indexes/tests counts.
 */
import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const langs = ['ru', 'tg', 'uz', 'en'];

const stubs = [
  {
    id: 'topic_worship_fajr',
    area: 'worship',
    titles: {
      ru: 'Намаз Фаджр',
      tg: 'Намози Бомдод',
      uz: 'Bomdod namozi',
      en: 'Fajr Prayer',
    },
  },
  {
    id: 'topic_worship_morning_evening_adhkar',
    area: 'worship',
    titles: {
      ru: 'Утренние и вечерние азкары',
      tg: 'Зикрҳои саҳар ва шом',
      uz: 'Tonggi va kechki azkorlar',
      en: 'Morning and Evening Adhkar',
    },
  },
  {
    id: 'topic_worship_dua_before_sleep',
    area: 'worship',
    titles: {
      ru: 'Дуа перед сном',
      tg: 'Дуоҳои пеш аз хоб',
      uz: 'Uyqudan oldingi duolar',
      en: 'Supplications Before Sleep',
    },
  },
  {
    id: 'topic_character_good_akhlaq',
    area: 'character',
    titles: {
      ru: 'Хороший нрав',
      tg: 'Ахлоқи нек',
      uz: 'Yaxshi xulq',
      en: 'Good Character',
    },
  },
  {
    id: 'topic_life_redressing_harm',
    area: 'life_responsibility',
    titles: {
      ru: 'Возмещение причинённого вреда',
      tg: 'Ҷуброни зарари расондашуда',
      uz: 'Yetkazilgan zararni qoplash',
      en: 'Redressing Harm Caused to Others',
    },
  },
];

function manifestFor(stub, lang, sortOrder) {
  return {
    schemaVersion: 1,
    id: stub.id,
    type: 'topic',
    area: stub.area,
    title: stub.titles[lang],
    language: lang,
    authoringStatus: 'preparing',
    contentReviewStatus: 'notStarted',
    religiousReviewStatus: 'pending',
    translationStatus: 'notStarted',
    publicationStatus: 'preparing',
    fiqhSchool: 'hanafi',
    sortOrder,
    contentFile: null,
    lessons: [],
    quizzes: [],
    practices: [],
    relatedResourceIds: [],
    metadata: {
      encyclopediaChapterId: null,
      readingTimeMinutes: null,
    },
  };
}

for (const lang of langs) {
  const indexPath = path.join(
    root,
    'assets',
    'content',
    lang,
    'development_topics',
    'index.json',
  );
  const index = JSON.parse(fs.readFileSync(indexPath, 'utf8'));
  const existing = new Set(index.topics.map((t) => t.id));
  let maxGlobal = Math.max(...index.topics.map((t) => t.globalSortOrder));

  for (const stub of stubs) {
    if (existing.has(stub.id)) {
      console.log('skip existing', lang, stub.id);
      continue;
    }
    const areaTopics = index.topics.filter((t) => t.area === stub.area);
    const sortOrder = areaTopics.length + 1;
    maxGlobal += 1;
    index.topics.push({
      id: stub.id,
      area: stub.area,
      title: stub.titles[lang],
      sortOrder,
      globalSortOrder: maxGlobal,
    });

    const manDir = path.join(
      root,
      'assets',
      'content',
      lang,
      'development_topics',
      'manifests',
    );
    const manPath = path.join(manDir, `${stub.id}.json`);
    fs.writeFileSync(
      manPath,
      `${JSON.stringify(manifestFor(stub, lang, sortOrder), null, 2)}\n`,
    );
    console.log('added', lang, stub.id, 'sort', sortOrder, 'global', maxGlobal);
  }

  index.topicCount = index.topics.length;
  fs.writeFileSync(indexPath, `${JSON.stringify(index, null, 2)}\n`);
  console.log(lang, 'topicCount', index.topicCount);
}

// Update hard-coded counts in tests
const replacements = [
  [/topicCount, 231/g, 'topicCount, 236'],
  [/231 topics/g, '236 topics'],
  [/loads 231 topics/g, 'loads 236 topics'],
  [/preparingCount, 106/g, 'preparingCount, 111'],
  [
    /topicsForArea\(DevelopmentAreaId\.worship\)\.length, 30/g,
    'topicsForArea(DevelopmentAreaId.worship).length, 33',
  ],
  [
    /topicsForArea\(DevelopmentAreaId\.character\)\.length, 40/g,
    'topicsForArea(DevelopmentAreaId.character).length, 41',
  ],
  [
    /topicsForArea\(DevelopmentAreaId\.lifeResponsibility\)\.length,\s*\n\s*60,/g,
    'topicsForArea(DevelopmentAreaId.lifeResponsibility).length,\n        61,',
  ],
  // topic_study_test has expect(topics.length, 40) for character
];

const testFiles = [
  'test/topics_structure_8b_test.dart',
  'test/topics_tajik_localization_8c_test.dart',
  'test/topics_uzbek_localization_8d_test.dart',
  'test/topics_english_localization_8e_test.dart',
  'test/topic_study_test.dart',
];

for (const rel of testFiles) {
  const p = path.join(root, rel);
  let t = fs.readFileSync(p, 'utf8');
  const before = t;
  for (const [re, to] of replacements) t = t.replace(re, to);
  // topic_study character length
  t = t.replace(
    /final topics = catalog\.topicsForArea\(DevelopmentAreaId\.character\);\s*\n\s*expect\(topics\.length, 40\);/,
    'final topics = catalog.topicsForArea(DevelopmentAreaId.character);\n      expect(topics.length, 41);',
  );
  if (t !== before) {
    fs.writeFileSync(p, t);
    console.log('updated tests', rel);
  } else {
    console.log('no test changes?', rel);
  }
}

console.log('done');
