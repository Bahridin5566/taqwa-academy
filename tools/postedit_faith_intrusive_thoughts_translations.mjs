import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const filename = 'faith_intrusive_thoughts.json';
const sourceReferences = JSON.parse(fs.readFileSync(path.join(root, 'assets', 'content', 'ru', 'development_topics', filename), 'utf8')).sources.map((source) => source.reference);
const rules = {
  tg: [
    [/Куръон/gu, 'Қуръон'],
    [/чи мегуяд/gu, 'чӣ мегӯяд'],
    [/Чунон ки олимон шарх доданд/gu, 'Олимон чӣ гуна шарҳ додаанд'],
    [/Давраи васвоси чӣ гуна кор мекунад/gu, 'Давраи васваса чӣ гуна амал мекунад'],
    [/Принсипҳои бехатарии вокуниши ҳаррӯза/gu, 'Усулҳои бехатари вокуниши ҳаррӯза'],
    [/Чӣ гуна бояд ба наздикон кӯмак расонад/gu, 'Чӣ гуна ба шахси наздик кумак кунем'],
    [/Хатогиҳои умумӣ/gu, 'Хатоҳои маъмул'],
    [/Худро санҷед/gu, 'Худро бисанҷед'],
    [/Амалияи ҳафта/gu, 'Амалиёти ҳафта'],
    [/Вақте ки ба шумо ёрии таъҷилӣ лозим аст/gu, 'Кай ёрии таъҷилӣ зарур аст'],
    [/Хулосаи мухтасар/gu, 'Хулосаи кӯтоҳ'],
    [/\bOCD\b/gu, 'ОКР'],
  ],
  uz: [
    [/Asosiy fikr; asosiy g'oya/gu, 'Asosiy g‘oya'],
    [/Qur'on/gu, 'Qur’on'],
    [/Olimlar tushuntirganidek/gu, 'Olimlar qanday tushuntirganlar'],
    [/Obsesyon tsikli qanday ishlaydi/gu, 'Obsessiya va majburiy ritual sikli qanday ishlaydi'],
    [/obsesyon/giu, 'obsessiya'],
    [/Har kuni javob berishning xavfsiz tamoyillari/gu, 'Kundalik munosabatning xavfsiz tamoyillari'],
    [/Umumiy xatolar/gu, 'Ko‘p uchraydigan xatolar'],
    [/O'zingizni sinab ko'ring/gu, 'O‘zingizni tekshirib ko‘ring'],
    [/Haftaning amaliyoti/gu, 'Haftalik amaliyot'],
    [/Shoshilinch yordam kerak bo'lganda/gu, 'Qachon shoshilinch yordam kerak'],
  ],
  en: [
    [/\bKoran\b/gu, 'Qur’an'],
    [/As scientists explained/gu, 'How the scholars explained it'],
    [/qualified scientist/gu, 'qualified religious scholar'],
    [/competent scientist/gu, 'competent religious scholar'],
    [/How the obsession cycle works/gu, 'How the intrusive-thought cycle works'],
    [/Test yourself/gu, 'Examine yourself'],
    [/Practice of the week/gu, 'Practice for this week'],
    [/When you need urgent help/gu, 'When urgent help is needed'],
    [/Brief summary/gu, 'Brief conclusion'],
  ],
};
function edit(value, replacements) {
  if (typeof value === 'string') { let result = value; for (const [pattern, replacement] of replacements) result = result.replace(pattern, replacement); return result; }
  if (Array.isArray(value)) return value.map((item) => edit(item, replacements));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, edit(item, replacements)]));
  return value;
}
for (const [language, replacements] of Object.entries(rules)) {
  const file = path.join(root, 'assets', 'content', language, 'development_topics', filename);
  const topic = edit(JSON.parse(fs.readFileSync(file, 'utf8')), replacements);
  topic.sources = topic.sources.map((source, index) => ({ ...source, reference: sourceReferences[index] }));
  topic.metadata.translationStatus = 'pending_full_native_review';
  topic.metadata.religiousReviewStatus = 'pending';
  topic.metadata.publicationStatus = 'not_connected';
  fs.writeFileSync(file, JSON.stringify(topic, null, 2) + '\n', 'utf8');
  console.log(`${language}: ${[...fs.readFileSync(file, 'utf8')].length}`);
}
