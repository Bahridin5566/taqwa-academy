import fs from 'node:fs';
import path from 'node:path';

const file = path.join(process.cwd(), 'content_inbox', 'books', 'encyclopedia_islamic_character_uz_draft.json');
const book = JSON.parse(fs.readFileSync(file, 'utf8'));

const titles = {
  intro: 'Kirish',
  '01-sidq': 'Sidq — rostgo‘ylik',
  '02-haya': 'Hayo — Alloh oldidagi uyat',
  '03-muhasaba': 'Muhosaba — o‘zini hisob-kitob qilish',
  '04-jihad-nafs': 'Jihod an-nafs — nafs bilan kurash',
  '05-sabr': 'Sabr — bardavomlik',
  '06-hifz-vaqt': 'Hifz ul-vaqt — vaqtni asrash',
  '07-talab-ilm': 'Talab ul-ilm — ilm izlash',
  '08-kasb-halol': 'Kasb ul-halol — halol daromad',
  '09-amanat': 'Amonat — ishonib topshirilgan narsa',
  '10-adl': 'Adl — adolat',
  '11-rahmat': 'Rahmat — mehr-shafqat',
  '12-hilm': 'Hilm — vazminlik va muloyimlik',
  '13-tavazo': 'Tavozu’ — kamtarlik',
  '14-afv': 'Afv — kechirimlilik',
  '15-isor': 'Isor — boshqani o‘zidan ustun qo‘yish',
  '16-husnuz-zan': 'Husn uz-zann — yaxshi gumon',
  '17-silatur-rahim': 'Silai rahm — qarindoshlik rishtalarini saqlash',
  '18-tavakkul': 'Tavakkul — Allohga suyanish',
  '19-shukr': 'Shukr — ne’matga minnatdorlik',
  '20-rizo': 'Rizo — taqdirdan rozi bo‘lish',
  '21-muhabbat': 'Muhabbat — Allohni sevish',
  conclusion: 'Xulosa',
};

const replacements = [
  [/Matematik savollarga javob bering/gi, 'Muhosaba savollariga javob bering'],
  [/matematik savollar/gi, 'muhosaba savollari'],
  [/Qo'ysangchi; qani endi/gi, 'Hayo'],
  [/Qo‘ysangchi; qani endi/gi, 'Hayo'],
  [/Suhbat/gi, 'Muhosaba'],
  [/Hifzul vaqti/gi, 'Hifz ul-vaqt'],
  [/Bilimga talab/gi, 'Talab ul-ilm'],
  [/Depozit/gi, 'Amonat'],
  [/Addl/gi, 'Adl'],
  [/Rulda/gi, 'Hilm'],
  [/Balans/gi, 'Tavozu’'],
  [/Husnuz-ayol/gi, 'Husn uz-zann'],
  [/Xavf/gi, 'Tavakkul'],
  [/Iso\b/gi, 'Isor'],
  [/Yakun/gi, 'Xulosa'],
  [/axloqiy xarakter/gi, 'axloqiy sifat'],
  [/bitta belgini tuzat/gi, 'bitta xulqini tuzat'],
  [/tuzatishga muhtojman/gi, 'o‘zimni isloh qilishga muhtojman'],
  [/barcha huquqiy vositalar/gi, 'har qanday isloh'],
];

const local = {
  '02-haya': [[/kamtarlik/gi, 'hayo']],
  '03-muhasaba': [[/suhbat/gi, 'muhosaba']],
  '09-amanat': [[/omonat/gi, 'amonat']],
  '11-rahmat': [[/rahmat aytish/gi, 'mehr-shafqat ko‘rsatish']],
  '12-hilm': [[/rul/gi, 'hilm']],
  '13-tavazo': [[/muvozanat/gi, 'tavozu’']],
  '18-tavakkul': [[/tavakkalchilik/gi, 'tavakkul']],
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
  'Tajik source structure and identifiers are preserved.',
  'Core Islamic terminology and detected high-risk machine mistranslations received a first editorial pass.',
  'A native Uzbek editor and qualified religious reviewer must check every paragraph, Qur’an and hadith rendering, attribution, and reference before publication.',
];

fs.writeFileSync(file, JSON.stringify(book, null, 2) + '\n', 'utf8');
console.log(file);
