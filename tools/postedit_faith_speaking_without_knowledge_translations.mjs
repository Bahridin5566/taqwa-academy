import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const filename = 'faith_speaking_without_knowledge.json';
const rules = {
  tg: [
    [/Куръон/gu, 'Қуръон'],
    [/чи мегуяд/gu, 'чӣ мегӯяд'],
    [/Чунон ки олимон шарх доданд/gu, 'Олимон чӣ гуна шарҳ додаанд'],
    [/Хатогиҳои умумӣ/gu, 'Хатоҳои маъмул'],
    [/Хатогии аллакай маъмулро чӣ гуна ислоҳ кардан мумкин аст/gu, 'Хатои паҳншударо чӣ гуна ислоҳ кунем'],
    [/Амалияи ҳафта/gu, 'Амалиёти ҳафта'],
    [/Хулосаи мухтасар/gu, 'Хулосаи кӯтоҳ'],
    [/олими соҳибихтисос/gu, 'олими динии соҳибихтисос'],
  ],
  uz: [
    [/Asosiy fikr; asosiy g'oya/gu, 'Asosiy g‘oya'],
    [/Qur'on/gu, 'Qur’on'],
    [/O'zingizni sinab ko'ring/gu, 'O‘zingizni tekshirib ko‘ring'],
    [/Haftaning amaliyoti/gu, 'Haftalik amaliyot'],
    [/malakali olim/gu, 'malakali diniy olim'],
  ],
  en: [
    [/\bKoran\b/gu, 'Qur’an'],
    [/As scientists explained/gu, 'How the scholars explained it'],
    [/qualified scientist/gu, 'qualified religious scholar'],
    [/competent scientist/gu, 'competent religious scholar'],
    [/religious scientist/gu, 'religious scholar'],
    [/Test yourself/gu, 'Examine yourself'],
    [/Practice of the week/gu, 'Practice for this week'],
    [/Brief summary/gu, 'Brief conclusion'],
    [/How to fix an already common error/gu, 'How to correct an error already shared'],
    [/How did the first generations understand the responsibility for knowledge\?/gu, 'How the first generations approached knowledge'],
  ],
};

function edit(value, replacements) {
  if (typeof value === 'string') {
    let result = value;
    for (const [pattern, replacement] of replacements) result = result.replace(pattern, replacement);
    return result;
  }
  if (Array.isArray(value)) return value.map((item) => edit(item, replacements));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, edit(item, replacements)]));
  return value;
}

for (const language of Object.keys(rules)) {
  const file = path.join(root, 'assets', 'content', language, 'development_topics', filename);
  const topic = edit(JSON.parse(fs.readFileSync(file, 'utf8')), rules[language]);
  topic.metadata.translationStatus = 'pending_full_native_review';
  topic.metadata.religiousReviewStatus = 'pending';
  topic.metadata.publicationStatus = 'not_connected';
  fs.writeFileSync(file, JSON.stringify(topic, null, 2) + '\n', 'utf8');
  console.log(`${language}: ${[...fs.readFileSync(file, 'utf8')].length}`);
}
