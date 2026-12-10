import fs from 'node:fs';
import path from 'node:path';
const root = process.cwd();
const filename = 'what_is_iman.json';
const sourceReferences = JSON.parse(fs.readFileSync(path.join(root, 'assets', 'content', 'ru', 'development_topics', filename), 'utf8')).sources.map((source) => source.reference);
const rules = {
  tg: [
    [/Куръон/gu, 'Қуръон'], [/чи мегуяд/gu, 'чӣ мегӯяд'],
    [/Он чизе ки Расули Худо \(с\) фармудаанд/gu, 'Расули Аллоҳ ﷺ чӣ фармуданд'],
    [/Чунон ки олимон шарх доданд/gu, 'Олимон чӣ гуна шарҳ додаанд'],
    [/Шоха ва мевахои имон/gu, 'Шохаҳо ва меваҳои имон'],
    [/Чӣ тавр имонро ба таври мунтазам мустаҳкам кардан мумкин аст/gu, 'Имонро чӣ гуна пайваста мустаҳкам кунем'],
    [/Хатогиҳои иловагӣ/gu, 'Хатоҳои иловагии маъмул'],
    [/Озмоиши пешрафтаи худ/gu, 'Худсанҷии муфассал'],
    [/Амалияи васеъшудаи ҳафта/gu, 'Амалиёти муфассали ҳафта'],
    [/бахои холисона/gu, 'баҳодиҳии ростқавлона'],
    [/Хатогиҳои умумӣ/gu, 'Хатоҳои маъмул'], [/Худро санҷед/gu, 'Худро бисанҷед'],
    [/Амалияи ҳафта/gu, 'Амалиёти ҳафта'], [/Хулосаи мухтасар/gu, 'Хулосаи кӯтоҳ'],
  ],
  uz: [
    [/Asosiy fikr; asosiy g'oya/gu, 'Asosiy g‘oya'], [/Qur'on/gu, 'Qur’on'],
    [/Olimlar tushuntirganidek/gu, 'Olimlar qanday tushuntirganlar'],
    [/Qo'shimcha keng tarqalgan xatolar/gu, 'Qo‘shimcha ko‘p uchraydigan xatolar'],
    [/Kengaytirilgan o'z-o'zini tekshirish/gu, 'Batafsil o‘zini tekshirish'],
    [/Haftaning kengaytirilgan amaliyoti/gu, 'Batafsil haftalik amaliyot'],
    [/Umumiy xatolar/gu, 'Ko‘p uchraydigan xatolar'],
    [/O'zingizni sinab ko'ring/gu, 'O‘zingizni tekshirib ko‘ring'], [/Haftaning amaliyoti/gu, 'Haftalik amaliyot'],
  ],
  en: [
    [/\bKoran\b/gu, 'Qur’an'], [/As scientists explained/gu, 'How the scholars explained it'],
    [/Advanced Self Test/gu, 'Detailed self-review'], [/Extended Practice of the Week/gu, 'Detailed practice for the week'],
    [/Test yourself/gu, 'Examine yourself'], [/Practice of the week/gu, 'Practice for this week'], [/Brief summary/gu, 'Brief conclusion'],
    [/qualified scientist/gu, 'qualified religious scholar'],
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
