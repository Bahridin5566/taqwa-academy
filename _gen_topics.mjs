import fs from 'node:fs';
import path from 'node:path';

const ROOT = process.cwd();
const INBOX = path.join(ROOT, 'content_inbox', 'topics');

const TOPICS = [
  {
    id: 'topic_life_environment',
    file: 'life_environment',
    src: 'Забота об окружающей среде.txt',
    titles: {
      ru: 'Забота об окружающей среде',
      tg: 'Ғамхорӣ ба муҳити зист',
      uz: 'Atrof-muhitga g‘amxo‘rlik',
      en: 'Caring for the Environment',
    },
  },
  {
    id: 'topic_life_disagreement_adab',
    file: 'life_disagreement_adab',
    src: 'Исламский этикет разногласий.txt',
    titles: {
      ru: 'Исламский этикет разногласий',
      tg: 'Одоби исломии ихтилоф',
      uz: 'Islomiy ixtilof odobi',
      en: 'Islamic Etiquette of Disagreement',
    },
  },
  {
    id: 'topic_life_hard_decisions',
    file: 'life_hard_decisions',
    src: 'Как принимать трудные решения.txt',
    titles: {
      ru: 'Как принимать трудные решения',
      tg: 'Чӣ гуна қарорҳои душвор қабул кунем',
      uz: 'Qiyin qarorlarni qanday qabul qilish kerak',
      en: 'Making Difficult Decisions',
    },
  },
  {
    id: 'topic_life_public_responsibility',
    file: 'life_public_responsibility',
    src: 'Общественная ответственность.txt',
    titles: {
      ru: 'Общественная ответственность',
      tg: 'Масъулияти ҷамъиятӣ',
      uz: 'Jamiyat oldidagi mas‘uliyat',
      en: 'Social Responsibility',
    },
  },
  {
    id: 'topic_life_online_words',
    file: 'life_online_words',
    src: 'Ответственность за слова в интернете.txt',
    titles: {
      ru: 'Ответственность за слова в интернете',
      tg: 'Масъулият барои сухан дар интернет',
      uz: 'Internetdagi so‘zlar uchun mas‘uliyat',
      en: 'Responsibility for Words on the Internet',
    },
  },
  {
    id: 'topic_life_societal_benefit',
    file: 'life_societal_benefit',
    src: 'Полезность обществу.txt',
    titles: {
      ru: 'Полезность обществу',
      tg: 'Судманд будан барои ҷомеа',
      uz: 'Jamiyatga foydali bo‘lish',
      en: 'Being Beneficial to Society',
    },
  },
  {
    id: 'topic_life_helping_hardship',
    file: 'life_helping_hardship',
    src: 'Помощь человеку в трудности.txt',
    titles: {
      ru: 'Помощь человеку в трудности',
      tg: 'Кӯмак ба шахси дар мушкилӣ қарордошта',
      uz: 'Qiyinchilikdagi insonga yordam berish',
      en: 'Helping Someone in Difficulty',
    },
  },
  {
    id: 'topic_life_unverified_info',
    file: 'life_unverified_info',
    src: 'Распространение непроверенной информации.txt',
    titles: {
      ru: 'Распространение непроверенной информации',
      tg: 'Паҳн кардани маълумоти санҷиданашуда',
      uz: 'Tekshirilmagan ma‘lumotni tarqatish',
      en: 'Spreading Unverified Information',
    },
  },
  {
    id: 'topic_life_law_compliance',
    file: 'life_law_compliance',
    src: 'Соблюдение закона.txt',
    titles: {
      ru: 'Соблюдение закона',
      tg: 'Риояи қонун',
      uz: 'Qonunga rioya qilish',
      en: 'Obeying the Law',
    },
  },
  {
    id: 'topic_life_public_cleanliness',
    file: 'life_public_cleanliness',
    src: 'Чистота общественных мест.txt',
    titles: {
      ru: 'Чистота общественных мест',
      tg: 'Покизагии ҷойҳои ҷамъиятӣ',
      uz: 'Jamoat joylarining tozaligi',
      en: 'Cleanliness of Public Places',
    },
  },
  {
    id: 'topic_life_non_muslim_justice',
    file: 'life_non_muslim_justice',
    src: 'Справедливость к немусульманам.txt',
    titles: {
      ru: 'Справедливость к немусульманам',
      tg: 'Адолат нисбат ба ғайримусулмонон',
      uz: 'Musulmon bo‘lmaganlarga nisbatan adolat',
      en: 'Justice Toward Non-Muslims',
    },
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

const LANGS = ['ru', 'tg', 'uz', 'en'];

const HEADERS = {
  intro: [
    /^(введение|вступление|почему (эта тема важна|это важно|это важно\?|важно изучать)|зачем изучать)/i,
    /^(муқаддима|чаро ин (мавз[уӯ]ъ )?муҳим|чаро омӯз)/i,
    /^(kirish|nima uchun bu (mavzu )?muhim|nega bu mavzuni|nima uchun bu mavzuni)/i,
    /^(introduction|why (is )?this (topic )?(important|matters)|why (study|it is important to study))/i,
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
    /^(основная мысль|главная мысль|андешаи асосӣ|asosiy g.?oya|main idea|the main idea)$/i,
  ],
  quran: [
    /^что .*коран/i,
    /қуръон чӣ/i,
    /^қуръон/i,
    /qur.?on nima/i,
    /^what (does )?the qur.?an/i,
  ],
  hadith: [
    /^что .*(сунна|посланник)/i,
    /^(суннат|суннати саҳеҳ|паёмбари аллоҳ)/i,
    /паёмбари аллоҳ ﷺ? чӣ фармуд/i,
    /(sunnat.*nima dey|sahih sunnat|ishonchli sunnat|rasululloh.*nima degan)/i,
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
    /^как .*(объясн|учёны|учены)/i,
    /^проверенное объяснение/i,
    /^(уламо|донишмандон|тавзеҳи санҷидашуда|шарҳи уламо|олимон чӣ гуна)/i,
    /уламо .*шарҳ/i,
    /^(ulamolar|islom ulamolari|ulamolarning|olimlar qanday)/i,
    /^(how\b.*scholars|verified scholarly)/i,
  ],
  simple: [
    /^простое объяснение$/i,
    /^шарҳи (сода|оддӣ|одӣ|одӣ ва амалӣ)$/i,
    /^тавзеҳи сода$/i,
    /^(sodda tushuntirish|oddiy tushuntirish)$/i,
    /^(a )?simple explanation$/i,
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
    /^o.?zingizni tekshir/i,
    /^(examine yourself|self-reflection|self-check|self-examination|questions for self-reflection|check yourself)$/i,
  ],
  practice: [
    /^(практика недели|практика на )/i,
    /амал.*ҳафта/i,
    /^(амалиёти ҳафта|bir haftalik amal|bir haftalik amaliy|haftalik amaliyot)/i,
    /^(practice for the week|one week of practice|one-week practice|weekly practice)$/i,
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
  // Prefer title-like lines: few commas, not long clauses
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

function splitLangs(raw) {
  const lines = raw.replace(/\r\n/g, '\n').split('\n');
  const buckets = { ru: [], tg: [], uz: [], en: [] };
  let cur = null;
  const marker = /^=====\s*(RU|TG|UZ|EN)\b/i;
  for (const line of lines) {
    const m = line.match(marker);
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
  return p.replace(/^[✘✔❌•\-–]\s*/, '').trim();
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

  // Keep preamble paragraphs (before first section header) as introduction.
  // Skip a leading title line that merely repeats the topic name.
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
    preambleFrom = 1; // drop bare title line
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
        items.push(paragraphs[i]);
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
        // Some drafts repeat end sections in part 1 and part 2 — keep only the first.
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
        const hasMark = arr.some((q) => /^[✔✘❌•]/.test(q));
        let leadText = null;
        const items = [];
        arr.forEach((q, idx) => {
          const marked = /^[✔✘❌•]/.test(q);
          if (idx === 0 && !marked && /[:.]$/.test(q)) {
            leadText = q;
          } else if (hasMark) {
            if (marked) items.push(stripMarker(q));
            else if (items.length) items[items.length - 1] += ' ' + q;
            else items.push(stripMarker(q));
          } else {
            items.push(q);
          }
        });
        push(blockType, {
          title: p,
          ...(leadText ? { text: leadText } : {}),
          items,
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
        const hasBullets = paras.some((q) => /^[✔✘❌•]/.test(q));
        if (hasBullets) {
          const items = [];
          let lead = null;
          for (const q of paras) {
            if (/^[✔✘❌•]/.test(q)) items.push(stripMarker(q));
            else if (items.length === 0 && lead === null) lead = q;
            else items.push(q);
          }
          push('summary', { title: p, ...(lead ? { text: lead } : {}), items });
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
        const hasMark = arr.some((q) => /^[✘❌✔•]/.test(q));
        if (hasMark) {
          let cur = null;
          for (const q of arr) {
            if (/^[✘❌✔•]/.test(q))
              cur = push('commonMistake', { text: stripMarker(q) });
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
      if (isRef(p)) {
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
      } else if (isQuote(p)) {
        const text = pendingLeadin ? pendingLeadin + '\n' + p : p;
        pendingLeadin = null;
        lastEvidence = push(evType, { text });
        lastEvidence._closed = false;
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

const filterArg = process.argv[2] || null;
const selected = filterArg
  ? TOPICS.filter((t) => t.file === filterArg || t.id === filterArg)
  : TOPICS;
if (selected.length === 0) {
  console.error('No topic matched filter:', filterArg);
  process.exit(1);
}

for (const topic of selected) {
  const raw = fs.readFileSync(path.join(INBOX, topic.src), 'utf8');
  const buckets = splitLangs(raw);
  for (const lang of LANGS) {
    const paragraphs = toParagraphs(buckets[lang]);
    if (paragraphs.length === 0)
      throw new Error(`No content for ${topic.id} ${lang}`);
    const prefix = topic.file;
    const blocks = buildBlocks(prefix, paragraphs);
    const firstIntro = blocks.find((b) => b.type === 'introduction');
    const firstMain = blocks.find((b) => b.type === 'mainText');
    const subtitle = (firstIntro || firstMain)?.text || '';
    const doc = {
      lessonId: topic.id,
      title: topic.titles[lang],
      subtitle,
      metadata: {
        authoringStatus: 'reviewed',
        contentReviewStatus: 'reviewed',
        religiousReviewStatus: 'pending',
        translationStatus: 'reviewed',
        sourceVerificationStatus: 'pending',
        version: '1.0.0',
        lastUpdated: '2026-07-23',
      },
      sources: topic.sources || DEFAULT_SOURCES,
      blocks,
    };
    const outDir = path.join(ROOT, 'assets', 'content', lang, 'development_topics');
    fs.mkdirSync(outDir, { recursive: true });
    const outFile = path.join(outDir, `${topic.file}.json`);
    fs.writeFileSync(outFile, JSON.stringify(doc, null, 2) + '\n', 'utf8');
    const counts = {};
    for (const b of blocks) {
      delete b._closed;
      counts[b.type] = (counts[b.type] || 0) + 1;
    }
    console.log(
      `${topic.file} ${lang}: ${blocks.length} blocks`,
      JSON.stringify(counts),
    );
  }
}
console.log('done');
