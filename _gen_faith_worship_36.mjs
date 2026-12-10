import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const INBOX = path.join(ROOT, 'content_inbox', 'topics', 'faith_worship_36_multilingual');
const LANGS = ['ru', 'tg', 'uz', 'en'];
const TODAY = '2026-08-21';

/** Inbox file → catalog topic id (INDEX.md aliases remapped). */
const TOPICS = [
  {
    id: 'topic_faith_tawakkul_causes',
    file: 'faith_tawakkul_causes',
    src: '01_tawakkul_and_means.txt',
  },
  {
    id: 'topic_faith_religious_doubts',
    file: 'faith_religious_doubts',
    src: '02_religious_doubts.txt',
  },
  {
    id: 'topic_faith_intrusive_thoughts',
    file: 'faith_intrusive_thoughts',
    src: '03_intrusive_thoughts.txt',
  },
  {
    id: 'topic_faith_speaking_without_knowledge',
    file: 'faith_speaking_without_knowledge',
    src: '04_speaking_without_knowledge.txt',
  },
  {
    id: 'topic_faith_love_fear_hope',
    file: 'faith_love_fear_hope',
    src: '05_love_fear_hope.txt',
  },
  {
    id: 'topic_worship_following_sunnah',
    file: 'worship_following_sunnah',
    src: '06_following_sunnah.txt',
  },
  {
    id: 'topic_worship_intention',
    file: 'worship_intention',
    src: '07_intention.txt',
  },
  {
    id: 'topic_worship_small_deeds',
    file: 'worship_small_deeds',
    src: '08_consistency_small_deeds.txt',
  },
  {
    id: 'topic_worship_obligatory_optional',
    file: 'worship_obligatory_optional',
    src: '09_obligatory_optional_balance.txt',
  },
  {
    id: 'topic_worship_transforms',
    file: 'worship_transforms',
    src: '10_worship_transforms.txt',
  },
  {
    id: 'topic_worship_acceptance_reasons',
    file: 'worship_acceptance_reasons',
    src: '11_acceptance_of_deeds.txt',
  },
  {
    id: 'topic_worship_reduced_reward',
    file: 'worship_reduced_reward',
    src: '12_reward_reducers.txt',
  },
  {
    id: 'topic_worship_spiritual_laziness',
    file: 'worship_spiritual_laziness',
    src: '13_spiritual_laziness.txt',
  },
  {
    id: 'topic_worship_salah_importance',
    file: 'worship_salah_importance',
    src: '14_salah_significance.txt',
  },
  {
    id: 'topic_worship_salah_preparation',
    file: 'worship_salah_preparation',
    src: '15_salah_preparation.txt',
  },
  {
    id: 'topic_worship_five_daily',
    file: 'worship_five_daily',
    src: '16_five_daily_prayers.txt',
  },
  {
    id: 'topic_worship_salah_on_time',
    file: 'worship_salah_on_time',
    src: '17_salah_on_time.txt',
  },
  {
    id: 'topic_worship_khushu',
    file: 'worship_khushu',
    src: '18_khushu_in_salah.txt',
  },
  {
    id: 'topic_worship_mosque',
    file: 'worship_mosque',
    src: '19_mosque_prayer.txt',
  },
  {
    id: 'topic_worship_jumuah',
    file: 'worship_jumuah',
    src: '20_friday_prayer.txt',
  },
  {
    id: 'topic_worship_witr_night',
    file: 'worship_witr_night',
    src: '21_witr_night_prayers.txt',
  },
  {
    id: 'topic_worship_missed_prayers',
    file: 'worship_missed_prayers',
    src: '22_missed_prayers.txt',
  },
  {
    id: 'topic_worship_salah_mistakes',
    file: 'worship_salah_mistakes',
    src: '23_salah_mistakes.txt',
  },
  {
    id: 'topic_worship_fasting',
    file: 'worship_fasting',
    src: '24_fasting_meaning.txt',
  },
  {
    id: 'topic_worship_zakat',
    file: 'worship_zakat',
    src: '25_zakat_purification.txt',
  },
  {
    id: 'topic_worship_sadaqah',
    file: 'worship_sadaqah',
    src: '26_hidden_charity.txt',
  },
  {
    id: 'topic_worship_quran_reading',
    file: 'worship_quran_reading',
    src: '27_quran_recitation.txt',
  },
  {
    id: 'topic_worship_dhikr',
    file: 'worship_dhikr',
    src: '28_daily_dhikr.txt',
  },
  {
    id: 'topic_worship_dua',
    file: 'worship_dua',
    src: '29_dua_acceptance.txt',
  },
  {
    id: 'topic_worship_tawbah',
    file: 'worship_tawbah',
    src: '30_repentance_worship.txt',
  },
  {
    id: 'topic_worship_hajj',
    file: 'worship_hajj',
    src: '31_hajj_meanings.txt',
  },
  {
    id: 'topic_worship_udhiyah',
    file: 'worship_udhiyah',
    src: '32_qurbani_meaning.txt',
  },
  {
    id: 'topic_worship_istikhara',
    file: 'worship_istikhara',
    src: '33_istikhara.txt',
  },
  {
    id: 'topic_worship_fajr',
    file: 'worship_fajr',
    src: '34_fajr_prayer.txt',
  },
  {
    id: 'topic_worship_morning_evening_adhkar',
    file: 'worship_morning_evening_adhkar',
    src: '35_morning_evening_adhkar.txt',
  },
  {
    id: 'topic_worship_dua_before_sleep',
    file: 'worship_dua_before_sleep',
    src: '36_bedtime_duas.txt',
  },
];

const DEFAULT_SOURCES = [
  {
    type: 'quran',
    title: "Qur'an",
    reference: 'Sources are stated alongside the relevant passages',
    verificationStatus: 'pending',
  },
  {
    type: 'hadith',
    title: 'Authentic Sunnah',
    reference: 'Sources are stated alongside the relevant passages',
    verificationStatus: 'pending',
  },
  {
    type: 'commentary',
    title: 'Scholars of Ahl al-Sunnah',
    reference: 'Sources are stated alongside the relevant passages',
    verificationStatus: 'pending',
  },
];

const HEADERS = {
  intro: [
    /^(введение|вступление|почему (эта тема важна|тема важна|это важно|это важно\?|важно изучать)|зачем изучать)/i,
    /^(муқаддима|чаро ин (мавз[уӯ]ъ )?муҳим|чаро омӯз)/i,
    /^(kirish|mavzu nega muhim|nima uchun bu (mavzu )?muhim|nega bu mavzuni|nima uchun bu mavzuni)/i,
    /^(introduction|why (is )?this (topic )?(important|matters)|why (study|it is important to study)|why this matters)/i,
  ],
  definition: [
    /^(что такое|что означает|смысл темы|какие споры|кто относится)/i,
    /(чист|чистанд|чӣ маъно|маънои мавзӯъ|маъно дорад)\??$/i,
    /nima\?$/i,
    /^(mavzuning ma.?nosi|nima degani|what (is|are|does)|the meaning of)/i,
  ],
  danger: [
    /^почему .*опасн/i,
    /^чаро .*хатарнок/i,
    /xavfli\?$/i,
    /^why (are|is) .*danger/i,
  ],
  main: [
    /^(основная мысль|главная мысль|андешаи асосӣ|asosiy g.?oya|asosiy fikr|main idea|the main idea|core idea)$/i,
  ],
  quran: [
    /^что .*коран/i,
    /қуръон чӣ/i,
    /^қуръон$/i,
    /^коран$/i,
    /qur.?on nima/i,
    /^qur.?on$/i,
    /^(the )?qur.?an$/i,
    /^what (does )?the qur.?an/i,
  ],
  hadith: [
    /^что .*(сунна|посланник)/i,
    /^(суннат|сунна|суннати саҳеҳ|паёмбари аллоҳ)$/i,
    /паёмбари аллоҳ ﷺ? чӣ фармуд/i,
    /^(sunnat|sahih sunnat|ishonchli sunnat)$/i,
    /(sunnat.*nima dey|rasululloh.*nima degan)/i,
    /^(the )?sunnah$/i,
    /^what (does the authentic sunnah|did the messenger|the authentic sunnah)/i,
  ],
  companions: [
    /^как .*сподвижник/i,
    /^как понимали это сахаб/i,
    /^подход посланника/i,
    /^(саҳобаг|равиши (расули|паёмбар)|намуна аз саҳоба|саҳобагон)/i,
    /(sahobalar|yondashuvi|buni sahobalar)/i,
    /^(how\b.*companions|the approach of the messenger)/i,
  ],
  scholars: [
    /^(объяснение учёных|объяснение ученых)/i,
    /^как .*(объясн|учёны|учены)/i,
    /^проверенное объяснение/i,
    /^(уламо|донишмандон|тавзеҳи санҷидашуда|шарҳи уламо|олимон чӣ гуна)/i,
    /уламо .*шарҳ/i,
    /^(ulamolar|islom ulamolari|ulamolarning|olimlar qanday)/i,
    /^(how\b.*scholars|verified scholarly|scholarly (note|explanation))/i,
  ],
  simple: [
    /^простое объяснение$/i,
    /^шарҳи (сода|оддӣ|одӣ|одӣ ва амалӣ)$/i,
    /^тавзеҳи сода$/i,
    /^(sodda tushuntirish|oddiy tushuntirish)$/i,
    /^(a )?simple explanation$/i,
    /^plain explanation$/i,
  ],
  examples: [
    /^(жизненные примеры|примеры из жизни|семейные примеры)$/i,
    /^(мисолҳо аз зиндагӣ|мисолҳо аз ҳаёт|намунаҳои (ҳаётӣ|оилавӣ|воқеии зиндагӣ|амалӣ)|намунаҳо аз зиндагӣ)$/i,
    /^(hayotiy misol|oilaviy misol)/i,
    /^(real-life examples|examples from everyday life|family examples|realistic family examples|practical (family )?examples|life examples)$/i,
  ],
  mistakes: [
    /^(частые ошибки|распространённые ошибки)/i,
    /ошибки$/i,
    /^хато(гиҳо|ҳо|ҳои)?\s*маъмул/i,
    /^хатогиҳои маъмул/i,
    /^(keng tarqalgan xatolar|tarqalgan xatolar|ko.?p uchraydigan xatolar)/i,
    /^common mistakes/i,
  ],
  reflect: [
    /^(проверьте себя|проверь себя|вопросы для самопроверки|самопроверка)$/i,
    /^(худ(ро бисанҷ|санҷӣ)|худсанҷӣ|саволҳо барои худсанҷӣ|худро (бисанҷед|санҷед))$/i,
    /^o.?zini tekshirish/i,
    /^o.?z-o.?zini tekshirish/i,
    /^o.?zingizni (tekshir|sinab)/i,
    /^(examine yourself|self-reflection|self-check|self-examination|questions for self-reflection|check yourself|reflect on yourself)$/i,
  ],
  practice: [
    /^(практика недели|практика на |практический порядок)/i,
    /амал.*ҳафта/i,
    /^(амалиёти ҳафта|амали ҳафта|bir haftalik amal|bir haftalik amaliy|haftalik amaliyot|hafta amaliyoti)/i,
    /^(practice for the week|one week of practice|one-week practice|weekly practice|practical (order|steps))$/i,
  ],
  special: [
    /^если человек уже обращался/i,
    /^агар инсон пештар назди пешгӯ/i,
    /^agar inson ilgari bashoratchiga/i,
    /^if someone has previously consulted/i,
  ],
  summary: [
    /^(итог|заключение|краткий итог)$/i,
    /^(хулоса|хулосаи кӯтоҳ)$/i,
    /^(xulosa|qisqacha xulosa)$/i,
    /^(summary|conclusion|brief (summary|conclusion))$/i,
  ],
};

const HEADER_ORDER = [
  'intro',
  'quran',
  'hadith',
  'companions',
  'scholars',
  'simple',
  'examples',
  'mistakes',
  'reflect',
  'practice',
  'special',
  'summary',
  'definition',
  'danger',
  'main',
];

const OBJECTIVES = [
  /^после изучения/i,
  /^пас аз омӯхтани ин мавзӯъ/i,
  /o.rganganingizdan so.ng/i,
  /^after studying this topic/i,
];

const BULLET_RE = /^[✘❌✔•\-–]\s*/;

function normalizeUzApostrophes(text) {
  return text.replace(/(?<=[ogGO])'/g, '\u2018');
}

function parseHeaderTitles(raw) {
  const titles = {};
  for (const lang of LANGS) {
    const re = new RegExp(`^${lang.toUpperCase()}:\\s*(.+)$`, 'im');
    const m = raw.match(re);
    if (!m) throw new Error(`Missing ${lang.toUpperCase()}: title line`);
    titles[lang] = m[1].trim();
  }
  return titles;
}

function isGenericSection(p) {
  const t = p.trim();
  if (t.length < 8 || t.length > 90) return false;
  if (/[.!]$/.test(t)) return false;
  if (/[:;»)]$/.test(t)) return false;
  if (/^[«"(✔✘❌•\-–\d]/.test(t)) return false;
  if (
    /^(оё|агар|вақте|когда|если|whether|do i|am i|have i|can i|is it|does|did|what if|получаю ли|не нарушаю|не скрываю|готов ли|стараюсь ли|обращаюсь ли|прошу ли)\b/i.test(
      t,
    )
  )
    return false;
  if (!/^[A-ZА-ЯЁҲҚҒӮЎІЇЄĞÖÜŞÇIʻʼ']/.test(t)) return false;
  if ((t.match(/,/g) || []).length >= 2) return false;
  return true;
}

function detectHeader(p) {
  const t = p.trim();
  if (t.length > 100) return null;
  if (/[.!]$/.test(t)) return null;
  if (/[:;»)]$/.test(t)) return null;
  for (const kind of HEADER_ORDER) {
    for (const re of HEADERS[kind]) {
      if (re.test(t)) return kind;
    }
  }
  if (isGenericSection(t)) return 'section';
  return null;
}

function isObjectives(p) {
  return OBJECTIVES.some((re) => re.test(p.trim()));
}

function isQuote(p) {
  return /^[«"„“]/.test(p.trim());
}

function isRef(p) {
  const t = p.trim();
  if (!/\d/.test(t) && !/^\(.*\)$/.test(t)) return false;
  if (/^\(.*\)$/.test(t)) return true;
  if (
    /(сахеҳ|саҳеҳ|сахих|саҳиҳ|bukhari|бухор|buxor|муслим|muslim|tirmiz|тирмиз|термиз|abu\s*d|абу\s*д|довуд|дауд|dovud|ибни?\s*моҷа|ibn\s*m|аҳмад|ahmad|муснад|musnad|ҳадис|hadis|hadith|№|no\.)/i.test(
      t,
    )
  )
    return true;
  if (/(сура|сураи|surah|surasi)/i.test(t)) return true;
  if (/(аят|оят|-oyat|-оят)/i.test(t)) return true;
  return false;
}

/** Compact faith_worship_36 lines often embed «quote» and (ref) in one paragraph. */
function looksLikeEmbeddedEvidence(p) {
  const t = p.trim();
  if (isQuote(t)) return true;
  if (/[«"„“].+[»"”]/.test(t) && /\([^)]*\d[^)]*\)/.test(t)) return true;
  if (/\([^)]*\d\s*:\s*\d[^)]*\)/.test(t)) return true;
  if (/\([^)]*(№|no\.?)\s*\d/i.test(t)) return true;
  return false;
}

function classifyEvidenceKind(p) {
  const t = p.trim();
  const hasHadithCue =
    /ﷺ/.test(t) ||
    /(сахеҳ|саҳеҳ|сахих|муслим|muslim|бухар|bukhari|buxor|тирмиз|tirmidh|tirmiz|термиз|абу\s*д[ао]вуд|ибн\s*мадж|ibn\s*maj|аҳмад|ahmad|муснад|musnad|хадис|hadith|hadis|№\s*\d|no\.\s*\d)/i.test(
      t,
    );
  if (hasHadithCue) return 'hadith';
  if (looksLikeEmbeddedEvidence(t) || /\d\s*:\s*\d/.test(t)) {
    if (/(сура|surah|qur|қур|коран|аят|оят)/i.test(t) || /\d\s*:\s*\d/.test(t)) {
      return 'quran';
    }
  }
  return null;
}

function buildFlatBlocks(prefix, paragraphs) {
  const blocks = [];
  let n = 0;
  const id = () => `${prefix}_${++n}`;
  const push = (type, extra) => {
    const b = { id: id(), type, ...extra };
    blocks.push(b);
    return b;
  };

  let paras = paragraphs.slice();
  if (
    paras.length &&
    paras[0].length <= 90 &&
    !/[.!?]$/.test(paras[0]) &&
    !OBJECTIVES.some((re) => re.test(paras[0]))
  ) {
    const known = HEADER_ORDER.some((kind) =>
      HEADERS[kind].some((re) => re.test(paras[0].trim())),
    );
    if (!known) paras = paras.slice(1);
  }

  let sawIntro = false;
  let lastMain = null;
  for (const p of paras) {
    if (isObjectives(p)) continue;
    if (detectHeader(p)) {
      push('section', { title: p });
      continue;
    }
    // Always keep the first body paragraph as introduction for readable lesson flow.
    if (!sawIntro) {
      push('introduction', { text: p });
      sawIntro = true;
      continue;
    }
    const kind = classifyEvidenceKind(p);
    if (kind === 'quran') {
      lastMain = null;
      push('quranEvidence', { text: p });
      continue;
    }
    if (kind === 'hadith') {
      lastMain = null;
      push('hadithEvidence', { text: p });
      continue;
    }
    if (BULLET_RE.test(p) || /^\d+[.)]\s/.test(p)) {
      lastMain = null;
      push('mainText', { text: stripMarker(p).replace(/^\d+[.)]\s*/, '') });
      continue;
    }
    lastMain = push('mainText', { text: p });
  }

  // Promote a short closing paragraph to summary when there is no structured summary.
  if (lastMain && lastMain.text.length <= 420 && blocks.filter((b) => b.type === 'mainText').length >= 2) {
    const text = lastMain.text;
    lastMain.type = 'summary';
    lastMain.title = 'Summary';
    lastMain.items = [text];
  }

  if (blocks.length === 0 && paras.length) {
    push('introduction', { text: paras.join('\n\n') });
  }
  return blocks;
}

function needsFlatFallback(blocks, paragraphs) {
  const typed = blocks.filter((b) =>
    ['quranEvidence', 'hadithEvidence', 'commonMistake', 'questions', 'practice', 'summary', 'section'].includes(
      b.type,
    ),
  );
  if (typed.length >= 3) return false;
  if (paragraphs.length <= 2) return false;
  return blocks.length < 8 || typed.length < 2;
}

function splitLangs(raw) {
  const lines = raw.replace(/\r\n/g, '\n').split('\n');
  const buckets = { ru: [], tg: [], uz: [], en: [] };
  let cur = null;
  const langMarker = /^=====\s*(RU|TG|UZ|EN)\b/i;
  const stopMarker = /^=====\s*(EXTENDED|SOURCES)\b/i;
  for (const line of lines) {
    if (stopMarker.test(line)) {
      cur = null;
      continue;
    }
    const m = line.match(langMarker);
    if (m) {
      cur = m[1].toLowerCase();
      continue;
    }
    if (cur) buckets[cur].push(line);
  }
  return buckets;
}

function toParagraphs(lines) {
  const out = [];
  for (const raw of lines) {
    const s = raw.replace(/\s+/g, ' ').trim();
    if (!s) continue;
    if (out.length && out[out.length - 1] === s) continue;
    out.push(s);
  }
  return out;
}

function stripMarker(p) {
  return p.replace(BULLET_RE, '').trim();
}

function buildBlocks(prefix, paragraphs) {
  const blocks = [];
  let n = 0;
  const id = () => `${prefix}_${++n}`;
  const push = (type, extra) => {
    const b = { id: id(), type, ...extra };
    blocks.push(b);
    return b;
  };

  // Drop bare topic title (often classified as a generic section).
  if (
    paragraphs.length &&
    paragraphs[0].length <= 90 &&
    !/[.!?]$/.test(paragraphs[0]) &&
    !OBJECTIVES.some((re) => re.test(paragraphs[0]))
  ) {
    const known = HEADER_ORDER.some((kind) =>
      HEADERS[kind].some((re) => re.test(paragraphs[0].trim())),
    );
    if (!known) paragraphs = paragraphs.slice(1);
  }

  let start = 0;
  while (
    start < paragraphs.length &&
    !detectHeader(paragraphs[start]) &&
    !isObjectives(paragraphs[start])
  ) {
    start++;
  }
  let preambleFrom = 0;
  if (
    start > 0 &&
    paragraphs[0].length <= 80 &&
    !/[.!?]$/.test(paragraphs[0]) &&
    !detectHeader(paragraphs[0])
  ) {
    preambleFrom = 1;
  }
  for (let j = preambleFrom; j < start; j++) {
    push('introduction', { text: paragraphs[j] });
  }

  let i = start;
  let curKind = start > preambleFrom ? 'intro' : null;
  let pendingLeadin = null;
  let lastEvidence = null;

  const flushLeadin = () => {
    if (pendingLeadin) {
      push('mainText', { text: pendingLeadin });
      pendingLeadin = null;
    }
  };

  while (i < paragraphs.length) {
    const p = paragraphs[i];

    if (isObjectives(p)) {
      flushLeadin();
      const items = [];
      i++;
      while (
        i < paragraphs.length &&
        !detectHeader(paragraphs[i]) &&
        !isObjectives(paragraphs[i])
      ) {
        items.push(stripMarker(paragraphs[i]));
        i++;
      }
      push('lessonObjective', { title: p, items });
      continue;
    }

    const kind = detectHeader(p);
    if (kind) {
      flushLeadin();
      lastEvidence = null;
      curKind = kind;

      if (kind === 'reflect' || kind === 'practice') {
        const blockType = kind === 'reflect' ? 'questions' : 'practice';
        const already = blocks.some((b) => b.type === blockType);
        push('section', { title: p });
        i++;
        const arr = [];
        while (
          i < paragraphs.length &&
          !detectHeader(paragraphs[i]) &&
          !isObjectives(paragraphs[i])
        ) {
          arr.push(paragraphs[i]);
          i++;
        }
        if (already) {
          for (const q of arr) push('mainText', { text: q });
          curKind = null;
          continue;
        }
        const hasMark = arr.some((q) => BULLET_RE.test(q) || /^\d+[.)]\s/.test(q));
        let leadText = null;
        const items = [];
        arr.forEach((q, idx) => {
          const marked = BULLET_RE.test(q) || /^\d+[.)]\s/.test(q);
          if (idx === 0 && !marked && /[:.]$/.test(q)) {
            leadText = q;
          } else if (hasMark) {
            if (marked) items.push(stripMarker(q).replace(/^\d+[.)]\s*/, ''));
            else if (items.length) items[items.length - 1] += ' ' + q;
            else items.push(stripMarker(q));
          } else {
            items.push(q);
          }
        });
        const finalItems =
          items.length > 0 ? items : leadText ? [leadText] : arr.map(stripMarker);
        push(blockType, {
          title: p,
          ...(leadText && items.length > 0 ? { text: leadText } : {}),
          items: finalItems,
        });
        curKind = null;
        continue;
      }

      if (kind === 'summary') {
        push('section', { title: p });
        i++;
        const paras = [];
        while (
          i < paragraphs.length &&
          !detectHeader(paragraphs[i]) &&
          !isObjectives(paragraphs[i])
        ) {
          paras.push(paragraphs[i]);
          i++;
        }
        const hasBullets = paras.some((q) => BULLET_RE.test(q));
        if (hasBullets) {
          const items = [];
          let lead = null;
          for (const q of paras) {
            if (BULLET_RE.test(q)) items.push(stripMarker(q));
            else if (items.length === 0 && lead === null) lead = q;
            else items.push(q);
          }
          push('summary', { title: p, ...(lead ? { text: lead } : {}), items });
        } else if (paras.length === 1) {
          push('summary', { title: p, text: paras[0], items: [paras[0]] });
        } else {
          for (const q of paras) push('mainText', { text: q });
        }
        curKind = null;
        continue;
      }

      if (kind === 'mistakes') {
        push('section', { title: p });
        i++;
        const arr = [];
        while (
          i < paragraphs.length &&
          !detectHeader(paragraphs[i]) &&
          !isObjectives(paragraphs[i])
        ) {
          arr.push(paragraphs[i]);
          i++;
        }
        const hasMark = arr.some((q) => BULLET_RE.test(q));
        if (hasMark) {
          let cur = null;
          for (const q of arr) {
            if (BULLET_RE.test(q)) cur = push('commonMistake', { text: stripMarker(q) });
            else if (cur) cur.text = cur.text + '\n' + q;
            else cur = push('commonMistake', { text: q });
          }
        } else {
          for (const q of arr) push('mainText', { text: q });
        }
        curKind = null;
        continue;
      }

      push('section', { title: p });
      i++;
      continue;
    }

    if (curKind === 'quran' || curKind === 'hadith') {
      const evType = curKind === 'quran' ? 'quranEvidence' : 'hadithEvidence';
      const open = lastEvidence && !lastEvidence._closed;
      if (looksLikeEmbeddedEvidence(p)) {
        flushLeadin();
        lastEvidence = push(evType, {
          text: pendingLeadin ? pendingLeadin + '\n' + p : p,
        });
        pendingLeadin = null;
        lastEvidence._closed = true;
      } else if (isRef(p)) {
        if (lastEvidence) {
          lastEvidence.text = lastEvidence.text + '\n' + p;
          lastEvidence.type = evType;
          lastEvidence._closed = true;
        } else if (pendingLeadin) {
          lastEvidence = push(evType, { text: pendingLeadin + '\n' + p });
          pendingLeadin = null;
          lastEvidence._closed = true;
        } else {
          lastEvidence = push(evType, { text: p });
          lastEvidence._closed = true;
        }
      } else if (open && (isQuote(p) || /:$/.test(p) || p.length < 80)) {
        lastEvidence.text = lastEvidence.text + '\n' + p;
      } else if (/:$/.test(p) && p.length < 200) {
        flushLeadin();
        pendingLeadin = p;
      } else {
        flushLeadin();
        push('mainText', { text: p });
        lastEvidence = null;
      }
      i++;
      continue;
    }

    if (curKind === 'examples') {
      const t = p.trim();
      if (t.length <= 60 && !/[.!?:;)]$/.test(t) && !isQuote(t)) {
        push('subtitle', { text: t });
      } else {
        push('mainText', { text: p });
      }
      i++;
      continue;
    }

    const bodyType = curKind === 'intro' ? 'introduction' : 'mainText';
    push(bodyType, { text: p });
    i++;
  }

  flushLeadin();
  return blocks;
}

function updateManifest(topicId, title, lang, contentFile) {
  const manifestPath = path.join(
    ROOT,
    'assets',
    'content',
    lang,
    'development_topics',
    'manifests',
    `${topicId}.json`,
  );
  if (!fs.existsSync(manifestPath)) {
    throw new Error(`Missing manifest: ${manifestPath}`);
  }
  const data = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  data.title = title;
  data.contentFile = contentFile;
  data.authoringStatus = 'reviewed';
  data.contentReviewStatus = 'reviewed';
  data.religiousReviewStatus = 'pending';
  data.translationStatus = 'reviewed';
  data.publicationStatus = 'published';
  data.language = lang;
  fs.writeFileSync(manifestPath, JSON.stringify(data, null, 2) + '\n', 'utf8');
}

function updateIndexTitle(topicId, title, lang) {
  const indexPath = path.join(
    ROOT,
    'assets',
    'content',
    lang,
    'development_topics',
    'index.json',
  );
  const data = JSON.parse(fs.readFileSync(indexPath, 'utf8'));
  const list = data.topics;
  if (!Array.isArray(list)) throw new Error(`index.json has no topics for ${lang}`);
  const hit = list.find((t) => t.id === topicId);
  if (!hit) throw new Error(`Topic ${topicId} missing in ${lang} index`);
  hit.title = title;
  fs.writeFileSync(indexPath, JSON.stringify(data, null, 2) + '\n', 'utf8');
}

const filterArg = process.argv[2] || null;
const selected = filterArg
  ? TOPICS.filter((t) => t.file === filterArg || t.id === filterArg || t.src === filterArg)
  : TOPICS;
if (selected.length === 0) {
  console.error('No topic matched filter:', filterArg);
  process.exit(1);
}

for (const topic of selected) {
  const raw = fs.readFileSync(path.join(INBOX, topic.src), 'utf8');
  const titles = parseHeaderTitles(raw);
  const buckets = splitLangs(raw);
  for (const lang of LANGS) {
    let paragraphs = toParagraphs(buckets[lang]);
    if (paragraphs.length === 0) {
      throw new Error(`No content for ${topic.id} ${lang}`);
    }
    if (lang === 'uz') {
      paragraphs = paragraphs.map(normalizeUzApostrophes);
    }
    let blocks = buildBlocks(topic.file, paragraphs);
    if (needsFlatFallback(blocks, paragraphs)) {
      blocks = buildFlatBlocks(topic.file, paragraphs);
    }
    for (const b of blocks) delete b._closed;
    if (lang === 'uz') {
      for (const b of blocks) {
        if (typeof b.text === 'string') b.text = normalizeUzApostrophes(b.text);
        if (typeof b.title === 'string') b.title = normalizeUzApostrophes(b.title);
        if (Array.isArray(b.items)) {
          b.items = b.items.map((item) =>
            typeof item === 'string' ? normalizeUzApostrophes(item) : item,
          );
        }
      }
    }
    const firstIntro = blocks.find((b) => b.type === 'introduction');
    const firstMain = blocks.find((b) => b.type === 'mainText');
    const subtitle = (firstIntro || firstMain)?.text || '';
    const doc = {
      lessonId: topic.id,
      title: lang === 'uz' ? normalizeUzApostrophes(titles[lang]) : titles[lang],
      subtitle: lang === 'uz' ? normalizeUzApostrophes(subtitle) : subtitle,
      metadata: {
        authoringStatus: 'reviewed',
        contentReviewStatus: 'reviewed',
        religiousReviewStatus: 'pending',
        translationStatus: 'reviewed',
        sourceVerificationStatus: 'pending',
        version: '1.0.0',
        lastUpdated: TODAY,
      },
      sources: DEFAULT_SOURCES,
      blocks,
    };
    const outDir = path.join(ROOT, 'assets', 'content', lang, 'development_topics');
    fs.mkdirSync(outDir, { recursive: true });
    fs.writeFileSync(
      path.join(outDir, `${topic.file}.json`),
      JSON.stringify(doc, null, 2) + '\n',
      'utf8',
    );
    updateManifest(
      topic.id,
      lang === 'uz' ? normalizeUzApostrophes(titles[lang]) : titles[lang],
      lang,
      topic.file,
    );
    updateIndexTitle(
      topic.id,
      lang === 'uz' ? normalizeUzApostrophes(titles[lang]) : titles[lang],
      lang,
    );
    const counts = {};
    for (const b of blocks) counts[b.type] = (counts[b.type] || 0) + 1;
    console.log(`${topic.file} ${lang}: ${blocks.length} blocks`, JSON.stringify(counts));
  }
}
console.log(`done: ${selected.length} topics published`);
