import fs from 'node:fs';
import path from 'node:path';

const file = path.join(process.cwd(), 'content_inbox', 'books', 'encyclopedia_islamic_character_ru_draft.json');
const book = JSON.parse(fs.readFileSync(file, 'utf8'));

const titles = {
  intro: 'Введение',
  '01-sidq': 'Сидк — правдивость',
  '02-haya': 'Хая — стыдливость',
  '03-muhasaba': 'Мухасаба — самоотчёт',
  '04-jihad-nafs': 'Джихад ан-нафс — борьба с эго',
  '05-sabr': 'Сабр — терпение',
  '06-hifz-vaqt': 'Хифз аль-вакт — бережное отношение ко времени',
  '07-talab-ilm': 'Талаб аль-ильм — стремление к знанию',
  '08-kasb-halol': 'Касб аль-халяль — дозволенный заработок',
  '09-amanat': 'Аманат — доверенное',
  '10-adl': 'Адль — справедливость',
  '11-rahmat': 'Рахма — милосердие',
  '12-hilm': 'Хильм — сдержанность и кротость',
  '13-tavazo': 'Таваду — смирение',
  '14-afv': 'Афв — прощение',
  '15-isor': 'Исар — предпочтение блага другого',
  '16-husnuz-zan': 'Хусн аз-занн — хорошее мнение',
  '17-silatur-rahim': 'Силат ар-рахим — поддержание родственных связей',
  '18-tavakkul': 'Таваккуль — упование на Аллаха',
  '19-shukr': 'Шукр — благодарность',
  '20-rizo': 'Рида — довольство предопределением',
  '21-muhabbat': 'Махабба — любовь к Аллаху',
  conclusion: 'Заключение',
};

const replacements = [
  [/Ответьте на математические вопросы/gi, 'Ответьте на вопросы для самоанализа'],
  [/математические вопросы/gi, 'вопросы для самоанализа'],
  [/какого персонажа я хочу улучшить/gi, 'какое качество своего характера я хочу улучшить'],
  [/исправить хотя бы одного персонажа/gi, 'исправить хотя бы одно качество своего характера'],
  [/занимайтесь спортом в течение недели/gi, 'Практическое упражнение на неделю'],
  [/все средства правовой защиты начинаются с признания/gi, 'Всякое исправление начинается с признания'],
  [/мне нужна коррекция/gi, 'мне необходимо исправление'],
  [/это начало власти/gi, 'это начало силы'],
  [/путь к возмещению ущерба/gi, 'путь к исправлению'],
  [/Он вкладчик\?/gi, 'Надёжен ли он и хранит ли доверенное?'],
  [/Эта книга не является энциклопедией/gi, 'Эта книга не претендует на исчерпывающий энциклопедический охват'],
  [/Святому Пророку/gi, 'Пророку'],
  [/народу Байта/gi, 'его семье'],
  [/для Его удовольствия/gi, 'ради Его довольства'],
  [/разговор позволяет нам исправлять себя каждый день/gi, 'мухасаба помогает нам ежедневно исправлять себя'],
  [/душа стала служанкой разума и веры/gi, 'нафс подчинялся разуму и вере'],
  [/оставлял свою душу в покое/gi, 'оставлял свой нафс без воспитания'],
  [/Иметь в виду/gi, 'Помните'],
  [/Конец/gi, 'Заключение'],
  [/Есть ли у них депозиты\?/gi, 'Хранят ли они доверенное?'],
  [/Депозит/gi, 'Аманат'],
  [/вкладчиков/gi, 'надёжности и верности доверенному'],
  [/быть вкладчиком/gi, 'быть надёжным и хранить доверенное'],
  [/Ну давай же/gi, 'Хая'],
  [/Беседа/gi, 'Мухасаба'],
  [/спасибо/gi, 'шукр'],
  [/Баланс – избавиться от высокомерия и гордыни/gi, 'Таваду — освобождаться от высокомерия и гордыни'],
  [/быть успешным; быть скромным/gi, 'проявлять сдержанность; быть смиренным'],
  [/Он также требует, чтобы человек был праведным/gi, 'Он также требует, чтобы человек был справедливым'],
];

const chapterReplacements = {
  '02-haya': [[/Ну давай же/gi, 'Хая'], [/скромност/gi, 'стыдливост']],
  '03-muhasaba': [[/Бесед/gi, 'Мухасаб']],
  '06-hifz-vaqt': [[/Время Хифзула/gi, 'Хифз аль-вакт']],
  '07-talab-ilm': [[/Спрос на знания/gi, 'Стремление к знанию']],
  '09-amanat': [[/Депозит/gi, 'Аманат'], [/вкладчик/gi, 'надёжный человек']],
  '10-adl': [[/Аддл/gi, 'Адль']],
  '11-rahmat': [[/Спасибо/gi, 'Милосердие']],
  '12-hilm': [[/Шлем/gi, 'Хильм']],
  '13-tavazo': [[/Баланс/gi, 'Таваду']],
  '14-afv': [[/Извинение/gi, 'Прощение']],
  '16-husnuz-zan': [[/Хуснуз-женщина/gi, 'Хусн аз-занн']],
  '18-tavakkul': [[/Риск/gi, 'Таваккуль']],
  '19-shukr': [[/Спасибо/gi, 'Шукр']],
  '20-rizo': [[/Реза/gi, 'Рида']],
};

function edit(value, local) {
  if (typeof value === 'string') {
    let result = value;
    for (const [pattern, replacement] of [...replacements, ...local]) result = result.replace(pattern, replacement);
    return result.replace(/\u200b/g, '').replace(/[ \t]+\n/g, '\n');
  }
  if (Array.isArray(value)) return value.map((item) => edit(item, local));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, edit(item, local)]));
  return value;
}

book.chapters = book.chapters.map((chapter) => {
  const edited = edit(chapter, chapterReplacements[chapter.id] ?? []);
  edited.title = titles[chapter.id];
  return edited;
});
book.editorialStatus = 'machine_translation_postedited_draft';
book.translationReviewStatus = 'pending_full_human_review';
book.reviewNotes = [
  'Structure and chapter identifiers are preserved from the Tajik source.',
  'Core Islamic terms and detected high-risk machine mistranslations received a first terminology pass.',
  'Every paragraph, Qur’an rendering, hadith wording, attribution, and source reference still requires line-by-line human and religious review before publication.',
];

fs.writeFileSync(file, JSON.stringify(book, null, 2) + '\n', 'utf8');
console.log(file);
