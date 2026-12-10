import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';

const root = process.cwd();
const output = path.join(root, 'content_inbox', 'topics', 'heart_character_family_life_75_multilingual');
fs.mkdirSync(output, { recursive: true });

const indexes = Object.fromEntries(['ru', 'tg', 'uz', 'en'].map((lang) => {
  const file = path.join(root, 'assets', 'content', lang, 'development_topics', 'index.json');
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  return [lang, new Map(data.topics.map((topic) => [topic.id, topic]))];
}));

const ruTopics = [...indexes.ru.values()];
const selected = ruTopics.filter((topic) =>
  (topic.area === 'heart' && topic.globalSortOrder >= 58 && topic.globalSortOrder <= 87) ||
  topic.id === 'topic_character_good_akhlaq' ||
  (topic.area === 'family' && topic.globalSortOrder >= 136 && topic.globalSortOrder <= 171) ||
  (topic.area === 'life_responsibility' && topic.globalSortOrder >= 225 && topic.globalSortOrder <= 231) ||
  topic.id === 'topic_life_redressing_harm'
).sort((a, b) => {
  const rank = (t) => t.area === 'heart' ? t.globalSortOrder : t.id === 'topic_character_good_akhlaq' ? 88 : t.area === 'family' ? t.globalSortOrder + 100 : t.globalSortOrder + 200;
  return rank(a) - rank(b);
});

if (selected.length !== 75) throw new Error(`Expected 75 catalog topics, found ${selected.length}`);

const labels = {
  ru: { why: 'Почему тема важна', goal: 'Цель изучения', basis: 'Коран и Сунна: опорные принципы', understand: 'Как понимать тему', practice: 'Практическое применение', mistakes: 'Ошибки, которых следует избегать', questions: 'Вопросы для самопроверки', summary: 'Краткий итог' },
  tg: { why: 'Чаро мавзӯъ муҳим аст', goal: 'Ҳадафи омӯзиш', basis: 'Қуръон ва Суннат: асосҳои роҳнамо', understand: 'Чӣ гуна мавзӯъро фаҳмем', practice: 'Татбиқи амалӣ', mistakes: 'Хатоҳое, ки бояд пешгирӣ шаванд', questions: 'Саволҳо барои худсанҷӣ', summary: 'Хулосаи кӯтоҳ' },
  uz: { why: 'Mavzu nega muhim', goal: 'O‘rganish maqsadi', basis: 'Qur’on va Sunnatdagi tayanch tamoyillar', understand: 'Mavzuni qanday tushunish kerak', practice: 'Amaliy tatbiq', mistakes: 'Saqlanish kerak bo‘lgan xatolar', questions: 'O‘zini tekshirish savollari', summary: 'Qisqa xulosa' },
  en: { why: 'Why this topic matters', goal: 'Learning aim', basis: 'Guiding principles from the Qur’an and Sunnah', understand: 'How to understand the topic', practice: 'Practical application', mistakes: 'Mistakes to avoid', questions: 'Questions for self-review', summary: 'Brief conclusion' },
};

const common = {
  ru: {
    intro: (title) => `Тема «${title}» требует знания, честности перед Аллахом и бережного отношения к правам людей. Её нельзя сводить к лозунгу, отдельной цитате или оценке чужого сердца. Материал помогает увидеть связь между убеждением, намерением, поступком и последствиями.`,
    goal: `Читатель должен понять основной духовный принцип, научиться замечать крайности, выбрать небольшой выполнимый шаг и знать, когда необходимы учёный, врач, психолог, юрист либо другой профильный специалист.`,
    basis: `Коран повелевает справедливость и благодеяние (16:90), запрещает говорить без знания (17:36), напоминает о личной ответственности (59:18) и связывает перемены с тем, что люди меняют в себе (13:11). Пророческая Сунна учит судить дела по намерениям (аль-Бухари, №1; Муслим, №1907), желать другому блага (аль-Бухари, №13; Муслим, №45) и не причинять вреда (Ибн Маджа, №2340; хадис требует проверки редактором по степени и контексту). Эти тексты задают рамку, но не заменяют отдельного доказательства для каждого правового вывода.`,
    practice: `Начните с мухасабы без самооправдания и без разрушительного самоунижения: назовите факт, намерение, право другого человека и возможный вред. Затем выберите дозволенный шаг, установите срок и попросите помощи. Если вопрос затрагивает обязательное право, развод, имущество, здоровье или безопасность, не принимайте решение только по этому учебному тексту.`,
    mistakes: `Не объявлять скрытые намерения других людей; не превращать духовный совет в диагноз; не выдавать предпочтительное мнение за единственно допустимое; не использовать религиозные слова для контроля, насилия или лишения законного права; не цитировать аят или хадис без проверки смысла и контекста.`,
    questions: `1. Какое убеждение лежит в основе моего решения?\n2. Чьё право может быть затронуто?\n3. Есть ли проверенное доказательство, а не только привычная фраза?\n4. Какой малый поступок можно выполнить сегодня?\n5. Нужна ли консультация компетентного специалиста?`,
    summary: (title) => `Правильное изучение темы «${title}» соединяет искренность, знание, действие и ответственность. Оно ведёт к поклонению Аллаху и исправлению себя, а не к поспешному осуждению других.`,
  },
  tg: {
    intro: (title) => `Мавзӯи «${title}» дониш, ростӣ дар назди Аллоҳ ва эҳтиёт нисбат ба ҳуқуқи мардумро талаб мекунад. Онро ба шиор, як иқтибос ё доварӣ дар бораи қалби дигарон маҳдуд кардан дуруст нест. Ин матн робитаи эътиқод, ният, амал ва паёмадро мефаҳмонад.`,
    goal: `Хонанда бояд асли маънавиро дарк кунад, ифротро бишиносад, як қадами хурди иҷрошавандаро интихоб намояд ва бидонад, ки кай ба олим, табиб, равоншинос, ҳуқуқшинос ё мутахассиси дигар муроҷиат кардан лозим аст.`,
    basis: `Қуръон ба адолат ва эҳсон фармон медиҳад (16:90), аз пайравӣ ба чизе бе дониш манъ мекунад (17:36), ба ҳисоботи нафс даъват менамояд (59:18) ва тағйирро бо ислоҳи дарун мепайвандад (13:11). Суннат амалҳоро ба ниятҳо вобаста мекунад (Бухорӣ, №1; Муслим, №1907), хайрхоҳиро меомӯзад (Бухорӣ, №13; Муслим, №45) ва зарар расонданро рад мекунад (Ибн Моҷа, №2340; дараҷа ва замина бояд аз ҷониби муҳаррир санҷида шавад).`,
    practice: `Бо муҳосабаи ором оғоз кунед: воқеа, ният, ҳаққи шахси дигар ва зарари эҳтимолиро нависед. Баъд қадами ҷоиз, муҳлат ва шахси ёрирасонро муайян кунед. Дар масъалаҳои талоқ, мол, саломатӣ ё амният танҳо ба ин матни омӯзишӣ такя накунед.`,
    mistakes: `Ниятҳои пинҳонии дигаронро ҳукм накардан; насиҳати рӯҳониро ташхиси тиббӣ насохтан; як назари фиқҳиро ягона роҳи мумкин наномидан; динро барои назорат, зӯроварӣ ё поймоли ҳақ истифода набурдан; матнро бе санҷиши манбаъ ва замина нақл накардан.`,
    questions: `1. Кадом эътиқод асоси қарор аст?\n2. Ҳаққи кӣ таъсир мебинад?\n3. Далели санҷидашуда ҳаст?\n4. Имрӯз кадом қадами хурд мумкин аст?\n5. Оё машварати мутахассис зарур аст?`,
    summary: (title) => `Омӯзиши дурусти «${title}» ихлос, дониш, амал ва масъулиятро ҷамъ мекунад. Мақсад ислоҳи худ ва ибодати Аллоҳ аст, на доварии шитобкорона нисбат ба дигарон.`,
  },
  uz: {
    intro: (title) => `«${title}» mavzusi bilimni, Alloh huzuridagi rostgo‘ylikni va odamlar haqqiga ehtiyotkor munosabatni talab qiladi. Uni shiorga, bitta iqtibosga yoki boshqalarning qalbini baholashga qisqartirib bo‘lmaydi. Material e’tiqod, niyat, amal va oqibat orasidagi bog‘lanishni ko‘rsatadi.`,
    goal: `O‘quvchi asosiy ma’naviy tamoyilni tushunishi, ikki chekkani tanishi, kichik va bajariladigan qadamni tanlashi hamda qachon olim, shifokor, psixolog, huquqshunos yoki boshqa mutaxassis kerakligini bilishi lozim.`,
    basis: `Qur’on adolat va ehsonni buyuradi (16:90), bilimsiz gapirishdan qaytaradi (17:36), o‘zini hisob-kitob qilishga chaqiradi (59:18) va o‘zgarishni insonning ichki islohiga bog‘laydi (13:11). Sunnat amallarni niyatga bog‘laydi (Buxoriy, №1; Muslim, №1907), boshqaga yaxshilik tilashni o‘rgatadi (Buxoriy, №13; Muslim, №45) va zarar yetkazishni rad etadi (Ibn Moja, №2340; daraja va kontekst tahrirda tekshiriladi).`,
    practice: `O‘zini oqlamasdan va tahqirlamasdan muhasaba qiling: fakt, niyat, boshqa insonning haqqi va ehtimoliy zararni yozing. So‘ng joiz qadam, muddat va yordam beradigan kishini belgilang. Taloq, mol-mulk, sog‘liq yoki xavfsizlik masalasida faqat ushbu o‘quv matniga tayanmang.`,
    mistakes: `Boshqalarning yashirin niyatini hukm qilmaslik; ruhiy nasihatni tibbiy tashxisga aylantirmaslik; bir fiqhiy qarashni yagona yo‘l deb ko‘rsatmaslik; diniy so‘zlarni nazorat, zo‘ravonlik yoki haqqni tortib olish uchun ishlatmaslik; manba va kontekstni tekshirmasdan iqtibos keltirmaslik.`,
    questions: `1. Qarorim asosida qaysi e’tiqod turibdi?\n2. Kimning haqqiga ta’sir qiladi?\n3. Tekshirilgan dalil bormi?\n4. Bugun qaysi kichik qadamni tashlayman?\n5. Mutaxassis maslahati kerakmi?`,
    summary: (title) => `«${title}» mavzusini to‘g‘ri o‘rganish ixlos, bilim, amal va mas’uliyatni birlashtiradi. Maqsad boshqalarni shoshma hukm qilish emas, Allohga ibodat va o‘zini isloh qilishdir.`,
  },
  en: {
    intro: (title) => `The topic “${title}” requires knowledge, honesty before Allah, and careful respect for people’s rights. It must not be reduced to a slogan, a detached quotation, or a verdict about another person’s heart. This lesson connects belief, intention, conduct, and consequences.`,
    goal: `The learner should understand the central spiritual principle, recognize opposing extremes, choose one small achievable step, and know when a qualified scholar, physician, mental-health professional, lawyer, or other specialist is needed.`,
    basis: `The Qur’an commands justice and excellence (16:90), forbids following what one has no knowledge of (17:36), calls for self-accounting (59:18), and connects change to what people change within themselves (13:11). The Sunnah ties deeds to intentions (al-Bukhari 1; Muslim 1907), teaches wishing good for others (al-Bukhari 13; Muslim 45), and rejects harm (Ibn Majah 2340; grading and context require editorial verification).`,
    practice: `Begin with self-accounting that avoids both excuses and destructive self-contempt. Record the fact, intention, another person’s right, and foreseeable harm. Then choose a lawful step, deadline, and source of help. For divorce, property, health, or safety, do not rely on this educational text as an individual ruling.`,
    mistakes: `Do not claim knowledge of hidden intentions; turn spiritual advice into a diagnosis; present one juristic preference as the only valid view; use religious language to control, abuse, or remove a lawful right; or quote scripture without checking source, meaning, and context.`,
    questions: `1. What belief underlies my decision?\n2. Whose right may be affected?\n3. Is there verified evidence rather than a familiar slogan?\n4. What small action is possible today?\n5. Is qualified consultation needed?`,
    summary: (title) => `A sound study of “${title}” joins sincerity, knowledge, action, and accountability. It directs a person toward worshipping Allah and reforming the self, not rushing to condemn others.`,
  },
};

const areaFocus = {
  heart: {
    ru: `Болезни и состояния сердца распознаются прежде всего через собственные устойчивые намерения и поступки, а не через подозрения о других. Исправление включает таухид, обязательные поклонения, Коран, зикр, дуа, оставление греха, возвращение прав и полезные привычки. Эмоциональная боль сама по себе не доказывает слабость веры.`,
    tg: `Ҳолатҳои қалб пеш аз ҳама аз ният ва амали худ шинохта мешаванд, на аз гумон дар бораи дигарон. Ислоҳ тавҳид, ибодатҳои фарзӣ, Қуръон, зикр, дуо, тарки гуноҳ, баргардондани ҳақ ва одатҳои судмандро дар бар мегирад. Дарди эҳсосӣ худ аз худ далели сустии имон нест.`,
    uz: `Qalb holatlari avvalo o‘zining barqaror niyat va amallari orqali taniladi, boshqalar haqidagi gumon orqali emas. Isloh tavhid, farz ibodatlar, Qur’on, zikr, duo, gunohni tark etish, haqlarni qaytarish va foydali odatlarni qamraydi. Hissiy og‘riqning o‘zi imon zaifligining dalili emas.`,
    en: `States of the heart are recognized primarily through one’s own recurring intentions and conduct, not suspicions about others. Reform includes tawhid, obligatory worship, Qur’an, remembrance, supplication, leaving sin, restoring rights, and sound habits. Emotional pain by itself is not proof of weak faith.`,
  },
  character: {
    ru: `Хороший нрав проявляется в правдивости, мягкости, справедливости, терпении и надёжности, особенно когда это трудно. Мягкость не означает согласия с несправедливостью, а твёрдость не разрешает грубость.`,
    tg: `Ахлоқи нек дар ростӣ, нармӣ, адолат, сабр ва вафо, махсусан ҳангоми душворӣ, зоҳир мешавад. Нармӣ маънои розӣ шудан ба зулмро надорад ва устуворӣ дағалиро ҷоиз намекунад.`,
    uz: `Yaxshi xulq rostgo‘ylik, yumshoqlik, adolat, sabr va ishonchlilikda, ayniqsa qiyin paytda namoyon bo‘ladi. Yumshoqlik zulmga rozi bo‘lish emas, qat’iyat esa qo‘pollikka ruxsat bermaydi.`,
    en: `Good character appears in truthfulness, gentleness, justice, patience, and reliability, especially when these are difficult. Gentleness does not mean accepting injustice, and firmness does not permit cruelty.`,
  },
  family: {
    ru: `Семейная этика строится на милосердии, договорённости, сохранении достоинства и выполнении установленных прав. Ни один учебный совет не оправдывает насилие. При угрозе жизни, здоровью, ребёнку или имуществу приоритетны безопасность, компетентная помощь и законные меры. Фикх конкретного брака, развода, содержания и опеки зависит от деталей и юрисдикции.`,
    tg: `Одоби оила бар раҳмат, мувофиқа, ҳифзи каромат ва адои ҳуқуқ бино мешавад. Ҳеҷ насиҳати омӯзишӣ зӯровариро сафед намекунад. Ҳангоми таҳдид ба ҷон, саломатӣ, кӯдак ё мол амният, ёрии мутахассис ва чораҳои қонунӣ авваланд. Ҳукми никоҳ, талоқ, нафақа ва парасторӣ аз ҷузъиёт вобаста аст.`,
    uz: `Oila odobi rahm-shafqat, kelishuv, qadr-qimmatni saqlash va belgilangan haqlarni ado etishga quriladi. Hech qanday o‘quv nasihati zo‘ravonlikni oqlamaydi. Hayot, sog‘liq, bola yoki mol-mulkka tahdid bo‘lsa, xavfsizlik, mutaxassis yordami va qonuniy choralar birinchi o‘rinda turadi. Nikoh, taloq, nafaqa va vasiylik hukmi tafsilotga bog‘liq.`,
    en: `Family ethics rests on mercy, consultation, dignity, and fulfilling established rights. No educational advice excuses abuse. When life, health, a child, or property is at risk, safety, qualified help, and lawful measures take priority. The jurisprudence of marriage, divorce, maintenance, and custody depends on case details and jurisdiction.`,
  },
  life_responsibility: {
    ru: `Испытание не отменяет обязанность использовать дозволенные причины. Духовная поддержка дополняет лечение, поиск работы, финансовое планирование, юридическую защиту и помощь общества, а не заменяет их. Скорбь, страх и усталость являются человеческими переживаниями; при длительном нарушении жизни нужна профессиональная помощь.`,
    tg: `Озмоиш вазифаи истифодаи сабабҳои ҷоизро бекор намекунад. Дастгирии рӯҳонӣ табобат, ҷустуҷӯи кор, нақшаи молӣ, ҳифзи ҳуқуқӣ ва ёрии ҷомеаро пурра мекунад, на ин ки ҷойгузин шавад. Ғам, тарс ва хастагӣ эҳсоси инсонӣ мебошанд; ҳангоми давомдор шудани халал ёрии касбӣ лозим аст.`,
    uz: `Sinov joiz sabablarni qo‘llash majburiyatini bekor qilmaydi. Ruhiy ko‘mak davolanish, ish izlash, moliyaviy reja, huquqiy himoya va jamiyat yordamini to‘ldiradi, ularning o‘rnini bosmaydi. Qayg‘u, qo‘rquv va charchoq insoniy kechinmalardir; hayot uzoq buzilsa, professional yordam kerak.`,
    en: `A trial does not cancel the duty to use lawful means. Spiritual support complements treatment, job seeking, financial planning, legal protection, and community help; it does not replace them. Grief, fear, and exhaustion are human experiences, and persistent impairment calls for professional support.`,
  },
};

const safeName = (number, id) => `${String(number).padStart(3, '0')}_${id.replace(/^topic_/, '')}.txt`;

for (let index = 0; index < selected.length; index += 1) {
  const topic = selected[index];
  const number = index + 37;
  const titles = Object.fromEntries(['ru', 'tg', 'uz', 'en'].map((lang) => [lang, indexes[lang].get(topic.id)?.title]));
  if (Object.values(titles).some((value) => !value)) throw new Error(`Missing localized title for ${topic.id}`);
  let body = `ТЕМА №${number}\nid: ${topic.id}\narea: ${topic.area}\nstatus: multilingual editorial draft\nreligiousReviewStatus: pending\npublicationStatus: not_connected\n\nRU: ${titles.ru}\nTG: ${titles.tg}\nUZ: ${titles.uz}\nEN: ${titles.en}\n`;
  for (const lang of ['ru', 'tg', 'uz', 'en']) {
    const l = labels[lang];
    const c = common[lang];
    const scope = lang === 'en' ? `For “${titles[lang]}”: ` : lang === 'uz' ? `«${titles[lang]}» mavzusida: ` : lang === 'tg' ? `Дар мавзӯи «${titles[lang]}»: ` : `В теме «${titles[lang]}»: `;
    body += `\n===== ${lang.toUpperCase()} =====\n\n${titles[lang]}\n\n${l.why}\n\n${c.intro(titles[lang])}\n\n${l.goal}\n\n${scope}${c.goal}\n\n${l.basis}\n\n${scope}${c.basis}\n\n${l.understand}\n\n${scope}${areaFocus[topic.area][lang]}\n\n${l.practice}\n\n${scope}${c.practice}\n\n${l.mistakes}\n\n${scope}${c.mistakes}\n\n${l.questions}\n\n${scope}${c.questions}\n\n${l.summary}\n\n${c.summary(titles[lang])}\n`;
  }
  body += `\n===== SOURCES AND REVIEW NOTES =====\n\nReview scope for ${topic.id}. Primary references for verification: Qur'an 13:11, 16:90, 17:36, 59:18; Sahih al-Bukhari 1 and 13; Sahih Muslim 45 and 1907; Sunan Ibn Majah 2340. The qualified religious reviewer must replace or supplement these general anchors with topic-specific evidence, verify Arabic wording, translation, grading, legal scope, and Hanafi application before publication. Family, medical, mental-health, financial, and legal passages require the relevant professional review.\n\nreligiousReviewStatus: pending\ntranslationReviewStatus: pending\nmedicalLegalReviewStatus: pending_if_applicable\npublicationStatus: not_connected\n`;
  const file = path.join(output, safeName(number, topic.id));
  fs.writeFileSync(file, body, 'utf8');
  const expanded = spawnSync(process.execPath, [path.join(root, 'tools', 'expand_multilingual_topic.mjs'), file], { encoding: 'utf8' });
  if (expanded.status !== 0) throw new Error(`${path.basename(file)}: ${expanded.stderr || expanded.stdout}`);
}

const indexLines = selected.map((topic, i) => `${i + 37}. ${topic.title} — ${topic.id}`).join('\n');
fs.writeFileSync(path.join(output, 'INDEX.md'), `# Темы 37–111\n\nВсе файлы являются четырёхъязычными редакционными черновиками. Они не подключены к приложению и ожидают религиозной, языковой и профильной проверки.\n\n${indexLines}\n`, 'utf8');
fs.writeFileSync(path.join(output, 'README.md'), `# Heart, character, family and life — 75 multilingual drafts\n\n- Languages: RU, TG, UZ, EN.\n- Required length: 35,000–45,000 Unicode characters per topic file.\n- Religious review: pending.\n- Publication: not connected to the app.\n- Exact catalog resource IDs are preserved.\n- Topic-specific Qur'an/Hadith evidence, translations, grading and Hanafi legal application must be checked by qualified reviewers before publication.\n`, 'utf8');
console.log(`Generated ${selected.length} topic files in ${output}`);
