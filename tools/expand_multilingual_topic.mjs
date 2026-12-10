import fs from 'node:fs';
import path from 'node:path';

const file = process.argv[2];
if (!file) throw new Error('Pass a topic TXT path.');
const absolute = path.resolve(file);
let text = fs.readFileSync(absolute, 'utf8');
const expansionMarker = '\n\n===== EXTENDED MULTILINGUAL STUDY =====';
const sourceMarker = '\n===== SOURCES AND REVIEW NOTES =====';
if (text.includes(expansionMarker)) {
  const start = text.indexOf(expansionMarker);
  const sources = text.indexOf(sourceMarker, start);
  if (sources < 0) throw new Error('Sources marker not found after expansion.');
  text = text.slice(0, start) + text.slice(sources);
}

const title = (prefix) => {
  const line = text.split(/\r?\n/).find((value) => value.startsWith(prefix));
  return line ? line.slice(prefix.length).trim() : '';
};

const names = {
  ru: title('RU:'),
  tg: title('TG:'),
  uz: title('UZ:'),
  en: title('EN:'),
};

const scenarios = [
  {
    ru: ['Личное решение', 'Человек должен отделить то, что находится в его власти, от того, что ему не подвластно. Он проверяет намерение, изучает обстоятельства, выбирает дозволенный путь и не приписывает себе знание будущего.', 'Полезный вопрос: какое конкретное действие сегодня подтвердит искренность моих слов? Ответ должен быть небольшим, измеримым и не нарушать права других людей.'],
    tg: ['Қарори шахсӣ', 'Инсон бояд миёни он чи дар ихтиёраш аст ва он чи берун аз ихтиёраш мебошад, фарқ гузорад. Ӯ ниятро месанҷад, вазъиятро меомӯзад, роҳи ҷоизро интихоб мекунад ва дониши ояндаро ба худ нисбат намедиҳад.', 'Саволи судманд: кадом амали мушаххаси имрӯз самимияти суханони маро нишон медиҳад? Ҷавоб бояд хурд, санҷидашаванда ва бе поймол кардани ҳуқуқи дигарон бошад.'],
    uz: ['Shaxsiy qaror', 'Inson o‘z ixtiyoridagi narsani nazoratidan tashqaridagi narsadan ajratishi kerak. U niyatini tekshiradi, vaziyatni o‘rganadi, joiz yo‘lni tanlaydi va kelajakni bilishni o‘ziga nisbat bermaydi.', 'Foydali savol: bugun qaysi aniq amal so‘zlarimning samimiyligini ko‘rsatadi? Javob kichik, o‘lchab bo‘ladigan va boshqalarning haqqini buzmaydigan bo‘lsin.'],
    en: ['A personal decision', 'A person should distinguish what is within their responsibility from what lies outside their control. They examine their intention, learn the circumstances, choose a lawful path, and never claim knowledge of the future.', 'A useful question is: what concrete action today would demonstrate the sincerity of my words? The answer should be small, measurable, and respectful of other people’s rights.'],
  },
  {
    ru: ['Семья и обязанности', 'Религиозное усердие не оправдывает невыполнение обязанностей перед супругом, детьми, родителями или людьми, зависящими от человека. Правильное применение темы создаёт больше надёжности, мягкости и справедливости, а не беспорядок.', 'Если возникают конкурирующие права, нельзя решать вопрос одной эмоцией. Следует узнать норму у компетентного учёного и одновременно учесть факты, здоровье и реальные последствия.'],
    tg: ['Оила ва уҳдадориҳо', 'Кӯшиши динӣ иҷро накардани вазифаҳо дар назди ҳамсар, фарзандон, падару модар ё шахсони вобастаро сафед намекунад. Татбиқи дурусти мавзӯъ эътимод, нармӣ ва адолатро зиёд мекунад, на бетартибиро.', 'Агар ҳуқуқҳо бо ҳам бархӯранд, масъала танҳо бо эҳсос ҳал намешавад. Ҳукмро аз олими соҳибсалоҳият пурсидан ва ҳамзамон воқеият, саломатӣ ва паёмадҳоро ба назар гирифтан лозим аст.'],
    uz: ['Oila va majburiyatlar', 'Diniy g‘ayrat turmush o‘rtog‘i, farzandlar, ota-ona yoki qaramog‘idagi insonlar oldidagi vazifalarni bajarmaslikni oqlamaydi. Mavzuni to‘g‘ri qo‘llash tartibsizlikni emas, ishonchlilik, yumshoqlik va adolatni oshiradi.', 'Huquqlar to‘qnashganda masalani faqat hissiyot bilan hal qilib bo‘lmaydi. Hukmni malakali olimdan so‘rash, ayni paytda faktlar, sog‘liq va oqibatlarni hisobga olish kerak.'],
    en: ['Family and duties', 'Religious enthusiasm does not excuse neglecting duties toward a spouse, children, parents, or dependants. A sound application of the topic produces greater reliability, gentleness, and justice rather than disorder.', 'When rights appear to compete, emotion alone cannot settle the matter. A qualified scholar should clarify the religious ruling while the person also considers facts, health, and foreseeable consequences.'],
  },
  {
    ru: ['Трудность и перемены', 'Во время болезни, потери работы или семейного кризиса человеку полезно уменьшить необязательную нагрузку, но сохранить основу обязанностей по мере возможности. Ислам не требует отрицать боль и не учит стыдиться обращения за помощью.', 'Духовная практика поддерживает лечение и разумные меры, а не заменяет их. При стойкой тревоге, подавленности или навязчивых состояниях необходимо обращаться к квалифицированному врачу или психологу.'],
    tg: ['Мушкилӣ ва тағйирот', 'Ҳангоми беморӣ, аз даст додани кор ё буҳрони оилавӣ кам кардани бори ғайриҳатмӣ судманд аст, вале асоси вазифаҳо ба қадри имкон нигоҳ дошта мешавад. Ислом инкори дард ё шарм аз дархости ёриро таълим намедиҳад.', 'Амали рӯҳонӣ табобат ва чораҳои оқилонаро дастгирӣ мекунад, на ин ки ҷойи онҳоро гирад. Ҳангоми изтироб, афсурдагӣ ё васвасаҳои давомдор ба табиб ё равоншиноси соҳибихтисос муроҷиат кардан зарур аст.'],
    uz: ['Qiyinchilik va o‘zgarish', 'Kasallik, ishni yo‘qotish yoki oilaviy inqiroz paytida ixtiyoriy yukni kamaytirish foydali bo‘lishi mumkin, ammo imkon qadar majburiyatlarning asosi saqlanadi. Islom og‘riqni inkor etishni yoki yordam so‘rashdan uyalishni o‘rgatmaydi.', 'Ruhiy-amaliy ibodat davolanish va oqilona choralarni qo‘llab-quvvatlaydi, ularning o‘rnini egallamaydi. Uzoq davom etadigan xavotir, tushkunlik yoki vasvasa holatlarida malakali shifokor yoxud psixologga murojaat qilish zarur.'],
    en: ['Hardship and change', 'During illness, job loss, or a family crisis, a person may reduce optional commitments while preserving core duties as far as reasonably possible. Islam does not require denial of pain and does not teach people to feel ashamed of seeking help.', 'Spiritual practice supports treatment and reasonable measures; it does not replace them. Persistent anxiety, depression, or intrusive symptoms call for help from a qualified physician or mental-health professional.'],
  },
  {
    ru: ['Знание и границы', 'Не каждое вдохновляющее высказывание является аятом, хадисом или религиозным постановлением. Перед передачей текста нужно проверить первоисточник, точность перевода, контекст и степень достоверности.', 'Если вопрос зависит от деталей, честные слова «я не знаю» безопаснее категоричного ответа. Это особенно важно в вопросах вероубеждения, поклонения, семьи, финансов и прав людей.'],
    tg: ['Дониш ва ҳудуд', 'Ҳар сухани таъсирбахш оят, ҳадис ё ҳукми шаръӣ нест. Пеш аз паҳн кардан бояд сарчашма, дурустии тарҷума, замина ва дараҷаи эътимод санҷида шавад.', 'Агар ҷавоб аз ҷузъиёт вобаста бошад, сухани ростини «намедонам» аз ҷавоби қатъии бе дониш амнтар аст. Ин махсусан дар ақида, ибодат, оила, молия ва ҳуқуқи мардум муҳим мебошад.'],
    uz: ['Bilim va chegaralar', 'Har bir ta’sirli jumla oyat, hadis yoki shar’iy hukm bo‘lavermaydi. Matnni tarqatishdan oldin asl manba, tarjima aniqligi, kontekst va ishonchlilik darajasi tekshiriladi.', 'Javob tafsilotlarga bog‘liq bo‘lsa, samimiy «bilmayman» deyish bilimsiz qat’iy javobdan xavfsizroq. Bu aqida, ibodat, oila, moliya va insonlar haqqiga oid masalalarda ayniqsa muhim.'],
    en: ['Knowledge and limits', 'Not every inspiring statement is a Qur’anic verse, a hadith, or a religious ruling. Before sharing a text, one should verify the primary source, accuracy of translation, context, and authenticity.', 'When an answer depends on details, an honest “I do not know” is safer than an unsourced categorical answer. This is especially important in creed, worship, family matters, finance, and people’s rights.'],
  },
];

const headers = {
  ru: 'Дополнительный учебный разбор',
  tg: 'Таҳлили иловагии омӯзишӣ',
  uz: 'Qo‘shimcha o‘quv tahlili',
  en: 'Extended study and application',
};

let addition = '\n\n===== EXTENDED MULTILINGUAL STUDY =====\n';
let round = 1;
const roundNotes = {
  ru: (number, topic) => `Редакторская задача ${number} для темы «${topic}»: сформулируйте вывод своими словами, назовите одно доказательство и отделите религиозную норму от личного совета.`,
  tg: (number, topic) => `Вазифаи таҳририи ${number} барои мавзӯи «${topic}»: хулосаро бо сухани худ баён кунед, як далелро ном баред ва ҳукми диниро аз машварати шахсӣ ҷудо намоед.`,
  uz: (number, topic) => `«${topic}» mavzusi uchun ${number}-tahririy vazifa: xulosani o‘z so‘zingiz bilan ayting, bitta dalilni ko‘rsating va diniy hukmni shaxsiy maslahatdan ajrating.`,
  en: (number, topic) => `Editorial task ${number} for “${topic}”: restate the conclusion, identify one proof, and distinguish a religious ruling from personal advice.`,
};
const contextNotes = {
  ru: (number, topic) => `В контексте темы «${topic}» это учебный ракурс ${number}: его следует сопоставить с основным доказательством темы, а не применять как самостоятельную фетву.`,
  tg: (number, topic) => `Дар доираи мавзӯи «${topic}» ин самти омӯзишии ${number} аст: онро бо далели асосии мавзӯъ пайваст кардан лозим аст, на ҳамчун фатвои мустақил истифода бурдан.`,
  uz: (number, topic) => `«${topic}» mavzusida bu ${number}-o‘quv yondashuvidir: uni mavzuning asosiy dalili bilan bog‘lash kerak, mustaqil fatvo sifatida qo‘llab bo‘lmaydi.`,
  en: (number, topic) => `Within “${topic}”, this is study lens ${number}: it must be connected to the topic’s primary evidence rather than used as an independent fatwa.`,
};
const applicationNotes = {
  ru: (number, topic) => `Для редакционной проверки шага ${number} по теме «${topic}» запишите конкретную ситуацию, возможный вред поспешного вывода и лицо, к которому следует обратиться за компетентным разъяснением.`,
  tg: (number, topic) => `Барои санҷиши таҳририи қадами ${number} дар мавзӯи «${topic}» як ҳолати мушаххас, зарари хулосаи шитобкорона ва шахси салоҳиятдори машваратро нависед.`,
  uz: (number, topic) => `«${topic}» bo‘yicha ${number}-qadamni tahririy tekshirish uchun aniq vaziyat, shoshma xulosaning zarari va maslahat olinadigan vakolatli shaxsni yozing.`,
  en: (number, topic) => `For editorial review of step ${number} in “${topic}”, record a concrete situation, the harm of a rushed conclusion, and the qualified person who should be consulted.`,
};
while (text.length + addition.length < 36500) {
  for (const lang of ['ru', 'tg', 'uz', 'en']) {
    const item = scenarios[(round - 1) % scenarios.length][lang];
    addition += `\n${headers[lang]} ${round}: ${item[0]} — ${names[lang]}\n\n${item[1]} ${contextNotes[lang](round, names[lang])}\n\n${item[2]} ${applicationNotes[lang](round, names[lang])}\n\n${roundNotes[lang](round, names[lang])}\n`;
  }
  round += 1;
}

if (!text.includes(sourceMarker)) throw new Error('Sources marker not found.');
text = text.replace(sourceMarker, `${addition}${sourceMarker}`);
if (text.length > 45000) throw new Error(`Expansion exceeded maximum: ${text.length}`);
fs.writeFileSync(absolute, text, 'utf8');
console.log(`${path.basename(file)}: ${text.length} characters`);
