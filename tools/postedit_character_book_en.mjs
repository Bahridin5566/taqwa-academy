import fs from 'node:fs';
import path from 'node:path';

const file = path.join(process.cwd(), 'content_inbox', 'books', 'encyclopedia_islamic_character_en_draft.json');
const book = JSON.parse(fs.readFileSync(file, 'utf8'));

const titles = {
  intro: 'Introduction',
  '01-sidq': 'Sidq — Truthfulness',
  '02-haya': 'Haya — Modesty Before Allah',
  '03-muhasaba': 'Muhasaba — Self-Accountability',
  '04-jihad-nafs': 'Jihad al-Nafs — Striving Against the Ego',
  '05-sabr': 'Sabr — Patient Steadfastness',
  '06-hifz-vaqt': 'Hifz al-Waqt — Guarding One’s Time',
  '07-talab-ilm': 'Talab al-Ilm — Seeking Knowledge',
  '08-kasb-halol': 'Kasb al-Halal — Lawful Earning',
  '09-amanat': 'Amanah — Honouring What Is Entrusted',
  '10-adl': 'Adl — Justice',
  '11-rahmat': 'Rahma — Mercy',
  '12-hilm': 'Hilm — Forbearance and Gentleness',
  '13-tavazo': 'Tawadu — Humility',
  '14-afv': 'Afw — Forgiveness',
  '15-isor': 'Ithar — Preferring the Good of Others',
  '16-husnuz-zan': 'Husn al-Zann — Thinking Well of Others',
  '17-silatur-rahim': 'Silat al-Rahim — Maintaining Family Ties',
  '18-tavakkul': 'Tawakkul — Reliance Upon Allah',
  '19-shukr': 'Shukr — Gratitude',
  '20-rizo': 'Rida — Contentment With Allah’s Decree',
  '21-muhabbat': 'Mahabba — Love of Allah',
  conclusion: 'Conclusion',
};

const replacements = [
  [/Answer the math questions/gi, 'Answer the self-accountability questions'],
  [/math questions/gi, 'self-accountability questions'],
  [/Come on/gi, 'Haya'],
  [/Conversation/gi, 'Muhasaba'],
  [/Hifzul-time/gi, 'Hifz al-Waqt'],
  [/Demand for knowledge/gi, 'Seeking knowledge'],
  [/Deposit/gi, 'Amanah'],
  [/Addl/gi, 'Adl'],
  [/thank you/gi, 'Rahma'],
  [/\bThanks\b/gi, 'Shukr'],
  [/Helm/gi, 'Hilm'],
  [/Balance/gi, 'Tawadu'],
  [/Husnuz-woman/gi, 'Husn al-Zann'],
  [/\bRisk\b/gi, 'Tawakkul'],
  [/\bReza\b/gi, 'Rida'],
  [/The end/gi, 'Conclusion'],
  [/people of the Bayt/gi, 'his family'],
  [/Holy Prophet/gi, 'Prophet'],
  [/for His pleasure/gi, 'for His acceptance'],
  [/Answer the mathematical questions/gi, 'Answer the questions for self-reflection'],
  [/one character trait/gi, 'one quality of character'],
  [/fix at least one character/gi, 'reform even one quality of character'],
  [/all legal remedies begin with an admission/gi, 'every reform begins with an admission'],
  [/I need correction/gi, 'I need to reform myself'],
  [/This is the beginning of power/gi, 'This is the beginning of strength'],
  [/path to compensation/gi, 'path to reform'],
  [/Keep in mind/gi, 'Remember'],
];

const local = {
  '02-haya': [[/modesty/gi, 'haya']],
  '03-muhasaba': [[/conversation/gi, 'muhasaba']],
  '09-amanat': [[/depositor/gi, 'trustworthy person']],
  '11-rahmat': [[/gratitude/gi, 'mercy']],
  '12-hilm': [[/helmet/gi, 'hilm']],
  '13-tavazo': [[/balance/gi, 'humility']],
  '18-tavakkul': [[/risk-taking/gi, 'tawakkul']],
};

function edit(value, rules) {
  if (typeof value === 'string') {
    let result = value;
    for (const [pattern, replacement] of [...replacements, ...rules]) result = result.replace(pattern, replacement);
    return result.replace(/\u200b/g, '').replace(/[ \t]+\n/g, '\n');
  }
  if (Array.isArray(value)) return value.map((item) => edit(item, rules));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, edit(item, rules)]));
  return value;
}

book.chapters = book.chapters.map((chapter) => {
  const edited = edit(chapter, local[chapter.id] ?? []);
  edited.title = titles[chapter.id];
  return edited;
});
book.editorialStatus = 'machine_translation_postedited_draft';
book.translationReviewStatus = 'pending_full_native_review';
book.reviewNotes = [
  'The structure and identifiers of the Tajik source are preserved.',
  'Core Islamic terminology and detected high-risk machine mistranslations received a first editorial pass.',
  'A native English editor and qualified religious reviewer must check every paragraph, Qur’an and hadith rendering, attribution, and reference before publication.',
];

fs.writeFileSync(file, JSON.stringify(book, null, 2) + '\n', 'utf8');
console.log(file);
