import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const outDir = path.join(root, 'content_inbox', 'topics', 'faith_17_editorial_review');
fs.mkdirSync(outDir, { recursive: true });

const topics = [
  ['belief_in_allah.json', 'Вера в Аллаха'],
  ['angels.json', 'Вера в ангелов'],
  ['faith_books.json', 'Вера в Писания Аллаха'],
  ['faith_last_day.json', 'Вера в Последний день'],
  ['faith_qadar.json', 'Вера в предопределение'],
  ['faith_prophets.json', 'Вера в пророков и посланников'],
  ['faith_in_trials.json', 'Вера во время испытаний'],
  ['faith_fortune_telling.json', 'Гадание, колдовство и обращение к предсказателям'],
  ['faith_dua.json', 'Дуа как проявление веры'],
  ['tawhid_meaning.json', 'Единобожие и его значение'],
  ['faith_quran_strengthens.json', 'Как Коран укрепляет веру'],
  ['faith_strengthening.json', 'Как укреплять иман'],
  ['faith_strength_weakness.json', 'Почему иман усиливается и ослабевает'],
  ['beautiful_names.json', 'Прекрасные имена и качества Аллаха'],
  ['faith_live_heart_signs.json', 'Признаки живого сердца и крепкой веры'],
  ['faith_signs_contemplation.json', 'Размышление над знамениями Аллаха'],
  ['faith_superstitions.json', 'Суеверия и ложные приметы'],
];

const supplements = {
  'belief_in_allah.json': ['Сводить веру в Аллаха только к признанию существования Творца, не связывая её с поклонением Ему одному.', 'Рассуждать о сущности Аллаха без знания и переносить на Него свойства творений.'],
  'angels.json': ['Принимать художественные образы и народные рассказы об ангелах за достоверное религиозное знание.', 'Обращаться к ангелам с мольбой или приписывать им самостоятельную власть.'],
  'faith_books.json': ['Не различать Коран, смысловой перевод и человеческий комментарий к нему.', 'Считать, что дошедшие версии прежних Писаний могут отменять руководство последнего Откровения.'],
  'faith_last_day.json': ['Назначать даты Конца света или строить уверенные прогнозы на непроверенных сообщениях.', 'Увлекаться признаками Последнего дня, забывая о покаянии, намазе и возвращении прав людям.'],
  'faith_qadar.json': ['Оправдывать предопределением собственный грех, несправедливость или отказ исправлять причинённый вред.', 'Отказываться от лечения, труда, совета и иных дозволенных причин под видом упования.'],
  'faith_prophets.json': ['Возвышать пророка или праведника до обращения к нему с поклонением.', 'Сознательно отвергать одного из достоверно названных посланников, заявляя о вере в остальных.'],
  'faith_in_trials.json': ['Объявлять каждую трудность наказанием Аллаха и уверенно судить о скрытой причине чужого испытания.', 'Отказываться от лечения, защиты своих прав или безопасной помощи, ошибочно называя это терпением.'],
  'faith_fortune_telling.json': ['Читать гороскопы и предсказания ради развлечения, хотя сердце постепенно начинает учитывать их в решениях.', 'Обвинять конкретного человека в колдовстве без доказательств и причинять ему вред.', 'Платить обещающему открыть сокровенное только потому, что отдельные общие слова оказались похожи на правду.', 'Считать любое заболевание, конфликт или неудачу несомненным следствием колдовства.', 'Заменять дозволенную рукъю непонятными символами, тайными обрядами и неизвестными формулами.', 'Самостоятельно выносить решение о неверии конкретного человека без знания условий и препятствий.'],
  'faith_dua.json': ['Считать отсутствие немедленного желаемого результата доказательством того, что дуа не принято.', 'Просить о запретном, несправедливости или разрыве родственных связей.'],
  'tawhid_meaning.json': ['Ограничивать таухид признанием Аллаха Творцом, не посвящая поклонение только Ему.', 'Поспешно выносить решения о вере конкретных людей без знания, полномочий и проверки обстоятельств.'],
  'faith_quran_strengthens.json': ['Ограничиваться красивым чтением, сознательно не стараясь понимать руководство и исправлять поступки.', 'Использовать аяты как магические формулы, приписывая буквам и предметам свойства без доказательства.'],
  'faith_strengthening.json': ['Гнаться только за сильными эмоциями и считать спокойное постоянство признаком отсутствия веры.', 'Увеличивать дополнительное, одновременно оставляя обязательное или нарушая права семьи и людей.'],
  'faith_strength_weakness.json': ['Впадать в отчаяние из-за периода слабости вместо покаяния и постепенного возвращения к обязанностям.', 'Считать усиление имана личной заслугой и смотреть свысока на того, кто борется со слабостью.'],
  'beautiful_names.json': ['Называть Аллаха именем, которое не установлено Кораном и достоверной Сунной.', 'Уподоблять качества Аллаха качествам творений или отрицать их из-за такого ложного уподобления.'],
  'faith_live_heart_signs.json': ['Использовать признаки живого сердца для оценки и унижения других, а не для собственной мухасабы.', 'Считать краткую эмоциональность несомненным доказательством крепкой веры независимо от послушания и прав людей.'],
  'faith_signs_contemplation.json': ['Превращать размышление о творении в догадки о сокровенном, для которых нет откровения.', 'Оставлять обязательные дела под предлогом долгого созерцания и духовных размышлений.'],
  'faith_superstitions.json': ['Переименовывать суеверие в народную традицию, хотя ему приписывается влияние на удачу и несчастье.', 'Отказываться от дозволенного решения из-за числа, дня, сна, встречи или иного предполагаемого знака.', 'Передавать детям пугающие приметы как достоверные правила жизни.', 'Считать случайное совпадение доказательством скрытой причинной связи.', 'Высмеивать человека, попавшего в зависимость от страхов, вместо спокойного обучения и помощи.', 'Заменять истихару, совет и анализ причин поиском благоприятного знака.'],
};

const extraPractice = {
  'faith_fortune_telling.json': ['Удалите один источник гороскопов или предсказаний, к которому вы обращались.', 'Запишите тревожащий вопрос и разделите его на дозволенные действия и неизвестный исход.', 'Проверьте одного человека, называющего себя целителем: нет ли тайных формул, амулетов и заявлений о сокровенном.', 'Если вы кого-то обвинили без доказательства, прекратите распространение обвинения и спросите учёного, как исправить вред.', 'При устойчивой тревоге обратитесь одновременно к надёжному религиозному наставнику и профильному специалисту.'],
  'faith_superstitions.json': ['Запишите три приметы, которые встречаются в семье или окружении, и не передавайте их дальше как истину.', 'Одно решение примите на основе дозволенных причин, совета и дуа, не ожидая знака.', 'Спокойно объясните ребёнку или близкому разницу между реальной причиной и суеверием.', 'Откажитесь от одного ритуала, которому приписывали удачу без доказательства.', 'Если страхи стали навязчивыми и мешают жизни, обратитесь к квалифицированному специалисту.'],
};

const translationCacheFile = path.join(root, 'content_inbox', 'topics', '.faith_17_editorial_supplement_translation_cache.json');
const translationCache = fs.existsSync(translationCacheFile) ? JSON.parse(fs.readFileSync(translationCacheFile, 'utf8')) : {};
async function translateRu(text, lang) {
  if (lang === 'ru') return text;
  const key = `${lang}\n${text}`;
  if (translationCache[key]) return translationCache[key];
  const url = new URL('https://translate.googleapis.com/translate_a/single');
  url.searchParams.set('client', 'gtx'); url.searchParams.set('sl', 'ru'); url.searchParams.set('tl', lang); url.searchParams.set('dt', 't'); url.searchParams.set('q', text);
  const response = await fetch(url, { headers: { 'User-Agent': 'Taqwa-Academy-editorial/1.0' } });
  if (!response.ok) throw new Error(`Translation HTTP ${response.status}`);
  const data = await response.json();
  translationCache[key] = data[0].map((part) => part[0]).join('');
  return translationCache[key];
}

const extraHeadings = {
  ru: ['Дополнительные частые ошибки', 'Дополнительная практика недели'],
  tg: ['Хатоҳои иловагии маъмул', 'Таҷрибаи иловагӣ барои ҳафта'],
  uz: ['Qo‘shimcha keng tarqalgan xatolar', 'Qo‘shimcha haftalik amaliyot'],
  en: ['Additional common mistakes', 'Additional practice for this week'],
};

async function renderSupplement(filename, lang) {
  const mistakes = await Promise.all((supplements[filename] ?? []).map((x) => translateRu(x, lang)));
  const practice = await Promise.all((extraPractice[filename] ?? []).map((x) => translateRu(x, lang)));
  const parts = [`${extraHeadings[lang][0]}\n\n${mistakes.map((x) => `❌ ${x}`).join('\n\n')}`];
  if (practice.length) parts.push(`${extraHeadings[lang][1]}\n\n${practice.map((x) => `✔ ${x}`).join('\n\n')}`);
  return parts.join('\n\n');
}

const langInfo = {
  ru: { part1: '===== RU — ЧАСТЬ 1 =====', part2: '===== RU — ЧАСТЬ 2 =====' },
  tg: { part1: '===== TG — ҚИСМИ 1 =====', part2: '===== TG — ҚИСМИ 2 =====' },
  uz: { part1: '===== UZ — 1-QISM =====', part2: '===== UZ — 2-QISM =====' },
  en: { part1: '===== EN — PART 1 =====', part2: '===== EN — PART 2 =====' },
};

const clean = (value) => String(value ?? '').replace(/\r\n/g, '\n').trim();
const blockText = (block) => {
  const parts = [];
  if (block.title) parts.push(clean(block.title));
  if (block.text) parts.push(clean(block.text));
  if (Array.isArray(block.items)) {
    const numbered = block.type === 'questions';
    parts.push(block.items.map((item, i) => {
      const value = clean(item);
      if (numbered) return `${i + 1}. ${value.replace(/^\d+\.\s*/, '')}`;
      return /^[✔❌]/u.test(value) ? value : `✔ ${value}`;
    }).join('\n\n'));
  }
  const rendered = parts.filter(Boolean).join('\n\n');
  return block.type === 'commonMistake' && !rendered.startsWith('❌') ? `❌ ${rendered}` : rendered;
};

const priority = (type) => ({
  introduction: 1, lessonObjective: 2, quranEvidence: 3, hadithEvidence: 4,
  commonMistake: 5, questions: 6, practice: 7, summary: 8, importantNote: 9,
  mainText: 10, quote: 11, list: 12, section: 13,
}[type] ?? 20);

function chooseSharedIds(docs) {
  const ru = docs.ru;
  const maps = Object.fromEntries(Object.entries(docs).map(([lang, doc]) => [lang, new Map(doc.blocks.map((b) => [b.id, b]))]));
  const shared = ru.blocks.filter((b) => Object.values(maps).every((m) => m.has(b.id)));
  const mustTypes = new Set(['introduction', 'lessonObjective', 'quranEvidence', 'hadithEvidence', 'commonMistake', 'questions', 'practice', 'summary', 'importantNote']);
  const selected = new Set(shared.filter((b) => mustTypes.has(b.type)).map((b) => b.id));
  const quran = shared.filter((b) => b.type === 'quranEvidence').slice(0, 4);
  const hadith = shared.filter((b) => b.type === 'hadithEvidence').slice(0, 3);
  for (const b of [...quran, ...hadith]) selected.add(b.id);
  const candidates = shared.filter((b) => !selected.has(b.id) && !['section'].includes(b.type));
  candidates.sort((a, b) => priority(a.type) - priority(b.type) || ru.blocks.indexOf(a) - ru.blocks.indexOf(b));
  const lengthFor = (ids, lang) => [...ids].reduce((n, id) => n + blockText(maps[lang].get(id)).length + 2, 0);
  for (const b of candidates) {
    if (Math.min(...Object.keys(docs).map((lang) => lengthFor(selected, lang))) >= 8850) break;
    selected.add(b.id);
  }
  // Keep the original order and include a section heading whenever a selected block follows it.
  const ordered = [];
  for (let i = 0; i < shared.length; i += 1) {
    const b = shared[i];
    if (selected.has(b.id)) ordered.push(b.id);
    if (b.type === 'section') {
      const nextSelected = shared.slice(i + 1).find((x) => x.type !== 'section' && selected.has(x.id));
      const nextSection = shared.slice(i + 1).find((x) => x.type === 'section');
      if (nextSelected && (!nextSection || shared.indexOf(nextSelected) < shared.indexOf(nextSection))) ordered.push(b.id);
    }
  }
  return [...new Set(ordered)];
}

function renderLanguage(doc, ids, info, maxCharacters = 9900) {
  const map = new Map(doc.blocks.map((b) => [b.id, b]));
  const blocks = ids.map((id) => map.get(id)).filter(Boolean);
  const removable = new Set(['mainText', 'quote', 'list', 'introduction']);
  const make = (active) => {
    const splitCandidate = active.findIndex((b) => ['commonMistake', 'questions', 'practice'].includes(b.type));
    const split = splitCandidate > 0 ? splitCandidate : Math.ceil(active.length / 2);
    const render = (items) => items.map(blockText).filter(Boolean).join('\n\n');
    return `${info.part1}\n\n${clean(doc.title)}\n\n${render(active.slice(0, split))}\n\n${info.part2}\n\n${render(active.slice(split))}`;
  };
  while ([...make(blocks)].length > maxCharacters) {
    const index = blocks.findLastIndex((b) => removable.has(b.type));
    if (index < 0) break;
    blocks.splice(index, 1);
  }
  return make(blocks);
}

function safeName(index, title) {
  return `${String(index).padStart(2, '0')}_${title.replace(/[<>:"/\\|?*]/g, '_')}.txt`;
}

const results = [];
for (let i = 0; i < topics.length; i += 1) {
  const [filename, expectedRuTitle] = topics[i];
  const docs = {};
  for (const lang of Object.keys(langInfo)) {
    const file = path.join(root, 'assets', 'content', lang, 'development_topics', filename);
    if (!fs.existsSync(file)) throw new Error(`Missing ${file}`);
    docs[lang] = JSON.parse(fs.readFileSync(file, 'utf8'));
  }
  const ids = chooseSharedIds(docs);
  const header = [
    `ТЕМА — ${expectedRuTitle}`,
    `id: ${docs.ru.lessonId}`,
    'area: faith',
    'status: multilingual_editorial_draft',
    'religiousReviewStatus: pending',
    'translationReviewStatus: pending',
    'publicationStatus: not_connected',
    '',
    `RU: ${docs.ru.title}`,
    `TG: ${docs.tg.title}`,
    `UZ: ${docs.uz.title}`,
    `EN: ${docs.en.title}`,
  ].join('\n');
  const bodies = [];
  for (const [lang, info] of Object.entries(langInfo)) {
    const supplement = await renderSupplement(filename, lang);
    const bodyLimit = Math.max(8500, 10350 - [...supplement].length);
    bodies.push(`${renderLanguage(docs[lang], ids, info, bodyLimit)}\n\n${supplement}`);
  }
  const sources = docs.ru.sources ?? [];
  const footer = [
    '===== SOURCES AND REVIEW NOTES =====',
    '',
    ...sources.map((s) => `- ${clean(s.title || s.type)}: ${clean(s.reference)}. Verification status: pending.`),
    '',
    'Required specialist review: religious; Russian, Tajik, Uzbek and English language review.',
    'Editorial note: материал собран в отдельный файл и не подключён к приложению; формулировки переводов и ссылки подлежат построчной проверке.',
    'religiousReviewStatus: pending',
    'translationReviewStatus: pending',
    'publicationStatus: not_connected',
  ].join('\n');
  const text = `${header}\n\n${bodies.join('\n\n')}\n\n${footer}\n`
    .replace(/\s*\(\[(?:Quran\.com|Sunnah)\]\[\d+\]\)/g, '')
    .replace(/^\[\d+\]:\s*https?:\/\/\S+\s*$/gm, '')
    .replace(/\bKoran\b/g, 'Qur’an')
    .replace(/Аллох/g, 'Аллоҳ');
  const out = path.join(outDir, safeName(i + 1, expectedRuTitle));
  fs.writeFileSync(out, text, 'utf8');
  results.push({ file: path.basename(out), characters: [...text].length, languageCharacters: Object.fromEntries(Object.entries(langInfo).map(([lang, info]) => [lang, [...renderLanguage(docs[lang], ids, info)].length])), blocks: ids.length });
}

console.log(JSON.stringify({ outDir, results }, null, 2));
fs.writeFileSync(translationCacheFile, JSON.stringify(translationCache, null, 2), 'utf8');
