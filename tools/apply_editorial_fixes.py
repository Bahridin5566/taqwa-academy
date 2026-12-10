#!/usr/bin/env python3
"""Apply editorial fixes: 13 empty IDs, new physical cards, and collection updates."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

RABBIGHFIR_LI_CATALOG_TITLES = {
    "ru": "«Господь мой, прости и помилуй»",
    "tg": "«Эй Парвардигори ман, биёмурз ва раҳм кун»",
    "uz": "«Robbim, mag‘firat qil va rahm et»",
    "en": "“My Lord, forgive and have mercy”",
}

STRAIGHTEN_ROWS = {
    "arabic": "سَوُّوا صُفُوفَكُمْ، فَإِنَّ تَسْوِيَةَ الصُّفُوفِ مِنْ تَمَامِ الصَّلَاةِ",
    "transliteration": "Sawwū ṣufūfakum, fa-inna taswiyataṣ-ṣufūfi min tamāmiṣ-ṣalāh.",
    "translation": {
        "ru": "Выравнивайте ваши ряды, ведь выравнивание рядов относится к полноте намаза.",
        "tg": "Сафҳои худро рост кунед, зеро рост кардани сафҳо аз комилии намоз аст.",
        "uz": "Saflaringizni tekislang, chunki saflarni tekislash namozning mukammalligidan hisoblanadi.",
        "en": "Straighten your rows, for straightening the rows is part of the completeness of the prayer.",
    },
    "source": {
        "ru": "Сахих Муслим, хадис о выравнивании рядов",
        "tg": "Саҳиҳи Муслим, ҳадис дар бораи мутобиқ кардани сафҳо",
        "uz": "Sahih Muslim, saf tortish haqidagi hadis",
        "en": "Sahih Muslim, hadith on straightening the rows",
    },
    "notes": {
        "ru": "Наставление перед коллективным намазом, а не отдельная мольба.",
        "tg": "Дастур пеш аз намози ҷамоат, на дуои алоҳида.",
        "uz": "Jamoat namozidan oldingi yo‘riqnoma, alohida duo emas.",
        "en": "Instruction before congregational prayer, not a separate supplication.",
    },
}

FOR_PARENTS_NOTES = {
    "ru": "Контекстный вход к коранической дуа о милости к родителям (17:24).",
    "tg": "Воридшавии контекстӣ ба дуои қуръонӣ дар бораи раҳм ба волидайн (17:24).",
    "uz": "Ota-onaga rahm haqidagi Qur’on duosiga (17:24) kontekstli kirish.",
    "en": "A contextual entry to the Quranic supplication for mercy to parents (17:24).",
}

FOR_CHILDREN_NOTES = {
    "ru": "Подборка дуа о защите детей и благочестии потомства. Они не гарантируют рождение детей или их исправление.",
    "tg": "Маҷмӯаи дуо дар бораи ҳифзи кӯдакон ва солеҳии насли. Онҳо таваллуд ё ислоҳи фарзандро кафолат намедиҳанд.",
    "uz": "Bolalarni himoya qilish va zurriyot solihligi haqidagi duolar to‘plami. Ular farzand tug‘ilishini yoki tuzatilishini kafolatlamaydi.",
    "en": "A collection of supplications for children’s protection and righteous offspring. They do not guarantee birth or reform of children.",
}

FOR_SPOUSE_NOTES = {
    "ru": "Арабский текст в связанной карточке использует женскую форму и изначально относится к браку с женой. Для мужа может применяться другая формулировка; универсальная формула для обоих супругов отдельно не установлена.",
    "tg": "Матни арабии карточкаи марбут жонро истифода мекунад ва асосан ба никоҳ бо зан дахол дорад. Барои шавҳар формулаи дигар мумкин аст; формулаи умумӣ барои ҳар ду ҳамсар алоҳида муқаррар нашудааст.",
    "uz": "Bog‘liq kartochkadagi arab matn ayol shaklida va aslida xotin bilan nikohga taalluqlidir. Erkak uchun boshqa ibora bo‘lishi mumkin; ikkala juft uchun alohida umumiy formula belgilanmagan.",
    "en": "The Arabic text in the linked card uses the feminine form and originally refers to marriage with a wife. A different wording may apply for a husband; no universal formula for both spouses is separately established.",
}

NEWBORN_INSTRUCTION = {
    "ru": "При рождении ребёнка разрешено просить Аллаха о его благословении, праведности, здоровье и защите. Не следует утверждать, что существует одна обязательная формула поздравления.",
    "tg": "Ҳангоми таваллуди кӯдак аз Аллоҳ баракат, солеҳӣ, саломатӣ ва ҳифзи ӯро талаб кардан ҷоиз аст. Набояд як ибораи муайянро дуои ҳатмӣ шуморид.",
    "uz": "Bola tug‘ilganda Allohdan unga baraka, solihlik, salomatlik va himoya so‘rash joiz. Bitta iborani majburiy duo deb ko‘rsatmaslik kerak.",
    "en": "Upon the birth of a child, it is permissible to ask Allah to bless, guide, protect and grant health to the child. No single wording should be presented as obligatory.",
}
NEWBORN_SOURCE = {
    "ru": "Общее дозволенное дуа; не фиксированная достоверная формула",
    "tg": "Дуои умумии ҷоиз; формулаи собит ва саҳеҳ нест",
    "uz": "Umumiy joiz duo; qat’iy sahih formula emas",
    "en": "General permissible supplication; not a fixed authentic formula",
}

FOR_FAMILY_NOTES = {
    "ru": "Контекстный вход к коранической дуа о семье и праведном примере (25:74).",
    "tg": "Воридшавии контекстӣ ба дуои қуръонӣ дар бораи оила ва намунаи парҳезгорӣ (25:74).",
    "uz": "Oila va taqvodorlar uchun namuna haqidagi Qur’on duosiga (25:74) kontekstli kirish.",
    "en": "A contextual entry to the Quranic supplication on family and righteous example (25:74).",
}

FOR_RELATIVES_NOTES = {
    "ru": "Подборка содержит общие коранические дуа за родителей и верующих. Отдельной обязательной формулы только за родственников не установлено.",
    "tg": "Маҷмӯа дуоҳои умумии қуръониро барои волидайн ва муъминон дар бар мегирад. Формулаи ҳатмии алоҳида танҳо барои хешовандон муқаррар нашудааст.",
    "uz": "To‘plam ota-onalar va mo‘minlar uchun umumiy Qur’on duolarini o‘z ichiga oladi. Faqat qarindoshlar uchun alohida majburiy formula belgilanmagan.",
    "en": "The collection contains general Quranic supplications for parents and believers. No separate obligatory formula exists only for relatives.",
}

BEFORE_WORK = {
    "arabic": "بِسْمِ اللَّهِ",
    "transliteration": "Bismillah.",
    "translation": {
        "ru": "Перед началом работы произнесите «Бисмиллях», исправьте намерение, стремитесь к дозволенному заработку, выполняйте договоры и не причиняйте людям вреда.",
        "tg": "Пеш аз оғоз кардани кор «Бисмиллоҳ» бигӯед, ниятро дуруст намоед, ризқи ҳалол талаб кунед, ба аҳдҳо вафо намоед ва ба мардум зарар нарасонед.",
        "uz": "Ishni boshlashdan oldin «Bismillah» deng, niyatni to‘g‘rilang, halol rizq izlang, ahdlarga rioya qiling va odamlarga zarar yetkazmang.",
        "en": "Before beginning work, say “Bismillah,” correct your intention, seek lawful earnings, honour agreements and avoid harming people.",
    },
    "source": {
        "ru": "Общее исламское наставление; специальная достоверная формула не установлена",
        "tg": "Дастури умумии исломӣ; формулаи махсуси саҳеҳ муқаррар нашудааст",
        "uz": "Umumiy islomiy yo‘riqnoma; alohida sahih formula belgilanmagan",
        "en": "General Islamic guidance; no specific authentic formula is established",
    },
}

BEFORE_EXAM_NOTES = {
    "ru": "В достоверных источниках не установлена отдельная дуа, предназначенная исключительно для экзамена. Здесь приведены общие коранические дуа об облегчении дела, ясности речи и увеличении знания.",
    "tg": "Дар манбаъҳои саҳеҳ дуои алоҳида танҳо барои имтиҳон муқаррар нашудааст. Ин ҷо дуоҳои умумии қуръонӣ дар бораи осонии кор, равшании гуфтор ва зиёд шудани дониш оварда шудаанд.",
    "uz": "Sahih manbalarda faqat imtihon uchun alohida duo belgilanmagan. Bu yerda ishni yengillashtirish, nutq ravshanligi va ilmni ko‘paytirish haqidagi umumiy Qur’on duolari keltirilgan.",
    "en": "No separate supplication exclusively for exams is established in authentic sources. Here are general Quranic supplications for ease in affairs, clarity of speech and increased knowledge.",
}

USEFUL_KNOWLEDGE_NOTES = {
    "ru": "Контекстный вход к хадисной дуа о полезном знании, благом уделе и принятом деянии.",
    "tg": "Воридшавии контекстӣ ба дуои ҳадисӣ дар бораи дониши судманд, ризқи нек ва амали қабулшуда.",
    "uz": "Foydali ilm, yaxshi rizq va qabul qilinadigan amal haqidagi hadis duosiga kontekstli kirish.",
    "en": "A contextual entry to the hadith supplication for beneficial knowledge, good provision and accepted deeds.",
}

HALAL_RIZQ_WORK_NOTES = {
    "ru": "Контекстный вход к установленной дуа о дозволенном уделе и милости Аллаха.",
    "tg": "Воридшавии контекстӣ ба дуои собитшуда дар бораи ризқи ҳалол ва раҳмати Аллоҳ.",
    "uz": "Halol rizq va Alloh rahmati haqidagi sobit duoga kontekstli kirish.",
    "en": "A contextual entry to the established supplication for lawful provision and Allah’s grace.",
}

RABBANA_GHFIR_LANA = {
    "arabic": (
        "رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا، "
        "وَثَبِّتْ أَقْدَامَنَا، وَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ"
    ),
    "transliteration": (
        "Rabbana-ghfir lana dhunubana wa israfana fi amrina, "
        "wa thabbit aqdamana, wansurna ‘alal-qawmil-kafirin."
    ),
    "translation": {
        "ru": "Господь наш, прости нам наши грехи и излишества в наших делах, укрепи наши стопы и помоги нам против неверующего народа.",
        "tg": "Эй Парвардигори мо, гуноҳони моро ва зиёдаравиамонро дар корҳоямон биёмурз, қадамҳоямонро устувор гардон ва моро бар қавми кофирон ёрӣ деҳ.",
        "uz": "Robbimiz, gunohlarimizni va ishlarimizdagi haddan oshishlarimizni mag‘firat qil, qadamlarimizni sobit qil va kofir qavmga qarshi bizga yordam ber.",
        "en": "Our Lord, forgive us our sins and our excesses in our affairs, make our feet firm and grant us victory over the disbelieving people.",
    },
    "source": {
        "ru": "Коран, сура «Али ‘Имран», 3:147",
        "tg": "Қуръон, сураи «Оли Имрон», 3:147",
        "uz": "Qur’on, «Ali Imron» surasi, 3:147",
        "en": "Qur’an, Surah Ali ‘Imran, 3:147",
    },
    "notes": {
        "ru": "Полный коранический аят без сокращения и без добавления слов.",
        "tg": "Ояти пурраи қуръонӣ бе мухтасар кардан ва бе иловаи калимот.",
        "uz": "Qisqartirilmagan va qo‘shimcha so‘zsiz to‘liq Qur’on oyati.",
        "en": "The full Quranic verse without shortening or adding words.",
    },
}

DUA_ISA_NOTES = {
    "ru": "Подборка коранических дуа Исы عليه السلام из двух отдельных аятов. Аяты не объединяются в один текст.",
    "tg": "Маҷмӯаи дуоҳои қуръонии Исо عليه السلام аз ду ояти алоҳида. Оятҳо якҷо намешаванд.",
    "uz": "Iso عليه السلامning ikki alohida oyatidan Qur’on duolari to‘plami. Oyatlar birlashtirilmaydi.",
    "en": "A collection of Quranic supplications of Isa عليه السلام from two separate verses. The verses are not merged.",
}

OPENING_TAKBIR = {
    "arabic": "اللَّهُ أَكْبَرُ",
    "transliteration": "Allahu akbar.",
    "translation": {
        "ru": "Аллах Велик.",
        "tg": "Аллоҳ бузургтар аст.",
        "uz": "Alloh buyukdir.",
        "en": "Allah is the Greatest.",
    },
    "source": {
        "ru": "Такбир ат-тахрима при начале намаза; достоверные хадисы о начале молитвы",
        "tg": "Такбири таҳрима ҳангоми оғози намоз; ҳадисҳои саҳеҳ дар бораи оғози намоз",
        "uz": "Namoz boshidagi takbiri tahrim; namoz boshlanishi haqidagi sahih hadislar",
        "en": "The opening takbir of prayer; authentic hadiths on beginning the prayer",
    },
    "notes": {
        "ru": "Такбир произносится при вступлении в намаз. После него человек входит в состояние молитвы.",
        "tg": "Ин такбир ҳангоми ворид шудан ба намоз гуфта мешавад.",
        "uz": "Bu takbir namozga kirishda aytiladi.",
        "en": "This takbir is pronounced when entering the prayer.",
    },
}

BEFORE_WUDU = {
    "arabic": "بِسْمِ اللَّهِ",
    "transliteration": "Bismillah.",
    "translation": {
        "ru": "С именем Аллаха.",
        "tg": "Ба номи Аллоҳ.",
        "uz": "Allohning nomi bilan.",
        "en": "In the name of Allah.",
    },
    "source": {
        "ru": "Абу Дауд и Ибн Маджа; хадис о поминании имени Аллаха перед омовением, в оценке цепочек есть разногласие",
        "tg": "Абу Довуд ва Ибн Маҷа; ҳадис дар бораи ёдоварии номи Аллоҳ пеш аз таҳорат, дар арзёбии силсилаҳо ихтилоф аст",
        "uz": "Abu Dawud va Ibn Majah; tahoratdan oldin Alloh ismini aytish haqidagi hadis, zanjir baholarida ixtilof bor",
        "en": "Abu Dawud and Ibn Majah; hadith on mentioning Allah’s name before ablution, with scholarly disagreement on chains",
    },
    "notes": {
        "ru": "Формула произносится перед омовением. Учёные расходились в оценке отдельных цепочек передачи хадиса.",
        "tg": "Ин ибора пеш аз таҳорат гуфта мешавад. Уlamo дар арзёбии баъзе силсилаҳои ин ҳадис ихтилоф кардаанд.",
        "uz": "Bu ibora tahoratdan oldin aytiladi. Olimlar hadisning ba’zi zanjirlarini baholashda ixtilof qilganlar.",
        "en": "This formula is said before ablution. Scholars differed in evaluating some transmission chains of the hadith.",
    },
}

ISA_TABLE_SPREAD = {
    "arabic": (
        "اللَّهُمَّ رَبَّنَا أَنْزِلْ عَلَيْنَا مَائِدَةً مِنَ السَّمَاءِ "
        "تَكُونُ لَنَا عِيدًا لِأَوَّلِنَا وَآخِرِنَا وَآيَةً مِنْكَ، "
        "وَارْزُقْنَا وَأَنْتَ خَيْرُ الرَّازِقِينَ"
    ),
    "transliteration": (
        "Allahumma Rabbana anzil ‘alayna ma’idatan minas-sama’i takunu lana ‘idan "
        "li-awwalina wa akhirina wa ayatan minka, warzuqna wa anta khayrur-raziqin."
    ),
    "translation": {
        "ru": "О Аллах, Господь наш, ниспошли нам трапезу с неба, которая станет праздником для первых и последних из нас и знамением от Тебя. Надели нас уделом, ведь Ты — Наилучший из дарующих удел.",
        "tg": "Эй Аллоҳ, Парвардигори мо, аз осмон бар мо суфрае фурӯд овар, ки барои аввалин ва охирини мо ид бошад ва аз Ту оят бошад. Мо ба ризқот мушофир аст, зеро Ту беҳтарини ризқдиҳандагонӣ.",
        "uz": "Ey Alloh, Robbimiz, bizga osmondan dasturxondan tushirgin, u avvalgi va oxirgilarimiz uchun bayram bo‘lsin va Sendan mo‘jiza bo‘lsin. Bizni rizq bilan ta'minla, Sen rizq beruvchilarning eng yaxshisisan.",
        "en": "O Allah, our Lord, send down to us a table spread from heaven to be for us a festival for the first and last of us and a sign from You. Provide for us, for You are the best of providers.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Маида», 5:114",
        "tg": "Қуръон, сураи «Ал-Моида», 5:114",
        "uz": "Qur’on, «Al-Maida» surasi, 5:114",
        "en": "Qur’an, Surah al-Ma’idah, 5:114",
    },
}

ISA_SERVANTS_FORGIVENESS = {
    "arabic": "إِنْ تُعَذِّبْهُمْ فَإِنَّهُمْ عِبَادُكَ، وَإِنْ تَغْفِرْ لَهُمْ فَإِنَّكَ أَنْتَ الْعَزِيزُ الْحَكِيمُ",
    "transliteration": (
        "In tu‘adhdhibhum fa-innahum ‘ibaduk, wa in taghfir lahum fa-innaka "
        "Antal-‘Azizul-Hakim."
    ),
    "translation": {
        "ru": "Если Ты накажешь их, то ведь они — Твои рабы. А если Ты простишь их, то, поистине, Ты — Могущественный, Мудрый.",
        "tg": "Агар Ту онҳоро азоб диҳӣ, пас бидуни шубҳа онҳо бандагони Туанд. Ва агар биёмурзӣ, пас бидуни шубҳа Ту — Қудратманд, Ҳikmatли.",
        "uz": "Agar Sen ularni azoblasang, albatta, ular Sening bandalaringdir. Agar mag‘firat qilsang, albatta, Sen — Aziyz, Hakimdir.",
        "en": "If You punish them, they are Your servants. If You forgive them, then indeed You are the Exalted in Might, the Wise.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Маида», 5:118",
        "tg": "Қуръон, сураи «Ал-Моида», 5:118",
        "uz": "Qur’on, «Al-Maida» surasi, 5:118",
        "en": "Qur’an, Surah al-Ma’idah, 5:118",
    },
}

NOAH_HELP = {
    "arabic": "رَبِّ انْصُرْنِي بِمَا كَذَّبُونِ",
    "transliteration": "Rabbir-nasurni bima kaththabun.",
    "translation": {
        "ru": "Господь мой, помоги мне за то, что они сочли меня лжецом.",
        "tg": "Эй Парвардигори ман, ба сабаби он ки маро дурӯғгӯ шумориданд, маро ёрӣ деҳ.",
        "uz": "Robbim, meni yolg‘onchiga chiqarganlari sababli menga yordam ber.",
        "en": "My Lord, support me because they have denied me.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Му’минун», 23:26",
        "tg": "Қуръон, сураи «Ал-Муъминун», 23:26",
        "uz": "Qur’on, «Al-Mu’minun» surasi, 23:26",
        "en": "Qur’an, Surah al-Mu’minun, 23:26",
    },
}

NOAH_BLESSED = {
    "arabic": "رَبِّ أَنْزِلْنِي مُنْزَلًا مُبَارَكًا، وَأَنْتَ خَيْرُ الْمُنْزِلِينَ",
    "transliteration": "Rabbi anzilni munzalan mubarakan, wa anta khayrul-munzilin.",
    "translation": {
        "ru": "Господь мой, высади меня в благословенном месте, ведь Ты — Наилучший из поселивших.",
        "tg": "Эй Парвардигори ман, маро дар ҷойи бобаракат фуруд овар, зеро Ту беҳтарини фурудоварандагонӣ.",
        "uz": "Robbim, meni barakali joyga tushirgin. Sen joylashtiruvchilarning eng yaxshisisan.",
        "en": "My Lord, let me land at a blessed landing place, for You are the best of those who bring to land.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Му’минун», 23:29",
        "tg": "Қуръон, сураи «Ал-Муъминун», 23:29",
        "uz": "Qur’on, «Al-Mu’minun» surasi, 23:29",
        "en": "Qur’an, Surah al-Mu’minun, 23:29",
    },
}

PROPHET_REFUGE = {
    "arabic": (
        "رَبِّ أَعُوذُ بِكَ مِنْ هَمَزَاتِ الشَّيَاطِينِ، "
        "وَأَعُوذُ بِكَ رَبِّ أَنْ يَحْضُرُونِ"
    ),
    "transliteration": (
        "Rabbi a‘udhu bika min hamazatish-shayatin, "
        "wa a‘udhu bika rabbi an yahdurun."
    ),
    "translation": {
        "ru": "Господь мой, прибегаю к Твоей защите от наущений шайтанов и прибегаю к Твоей защите, Господь мой, от того, чтобы они приблизились ко мне.",
        "tg": "Эй Парвардигори ман, аз иғвоҳои шайтонҳо ба ҳифзи Ту паноҳ мебарам ва аз ҳузури онҳо ба ҳифзи Ту, эй Парвардигори ман, паноҳ мебарам.",
        "uz": "Robbim, shaytonlarning vasvasasidan Senga panoh so‘rayman va Robbim, ularning huzurimga kelishidan Senga panoh so‘rayman.",
        "en": "My Lord, I seek refuge in You from the incitements of devils, and I seek refuge in You, my Lord, lest they be present with me.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Му’минун», 23:97–98",
        "tg": "Қуръон, сураи «Ал-Муъминун», 23:97–98",
        "uz": "Qur’on, «Al-Mu’minun» surasi, 23:97–98",
        "en": "Qur’an, Surah al-Mu’minun, 23:97–98",
    },
}

PROPHET_JUDGE = {
    "arabic": "رَبِّ احْكُمْ بِالْحَقِّ، وَرَبُّنَا الرَّحْمَنُ الْمُسْتَعَانُ عَلَى مَا تَصِفُونَ",
    "transliteration": "Rabbih-kum bil-haqq, wa Rabbunar-Rahmanul-musta‘anu ‘ala ma tasifun.",
    "translation": {
        "ru": "Господь мой, рассуди по истине. Наш Господь — Милостивый, к Которому обращаются за помощью против того, что вы приписываете.",
        "tg": "Эй Парвардигори ман, ба ҳақ доварӣ кун. Парвардигори мо Раҳмон аст, ки бар зидди он чи шумо васф мекунед, аз Ӯ ёрӣ хоста мешавад.",
        "uz": "Robbim, haq bilan hukm qil. Bizning Robbimiz Rahmondir. Sizlar ta’riflayotgan narsalarga qarshi Undan yordam so‘raladi.",
        "en": "My Lord, judge with truth. Our Lord is the Most Merciful, whose help is sought against what you describe.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Анбия», 21:112",
        "tg": "Қуръон, сураи «Ал-Aнбиё», 21:112",
        "uz": "Qur’on, «Al-Anbiya» surasi, 21:112",
        "en": "Qur’an, Surah al-Anbiya, 21:112",
    },
}

IQAMAH_STARTED = {
    "translation": {
        "ru": "Когда начинается икамат, следует подготовиться к намазу и повторять слова муэдзина в соответствии с принятым мнением. Не показывать фразу «أَقَامَهَا اللَّهُ وَأَدَامَهَا» как достоверно установленную Сунну.",
        "tg": "Ҳангоми оғоз шудани иқомат барои намоз омода шавед ва мувофиқи назари пazируфташуда калимаҳои муаззинро такрор намоед. Ибораи «أَقَامَهَا اللَّهُ وَأَدَامَهَا»-ро ҳамчун суннати саҳеҳ нишон надиҳед.",
        "uz": "Iqomat boshlanganda namozga tayyorlaning va qabul qilingan qarashga muvofiq muazzinning so‘zlarini takrorlang. «أَقَامَهَا اللَّهُ وَأَدَامَهَا» iborasini sahih Sunnat sifatida ko‘rsatmang.",
        "en": "When the iqamah begins, prepare for prayer and repeat the caller’s words according to the accepted scholarly position. Do not present “أَقَامَهَا اللَّهُ وَأَدَامَهَا” as an authentically established Sunnah.",
    },
    "source": {
        "ru": "Общие хадисы об ответе муэдзину; отдельная достоверная формула после слов «Кад каматис-салях» не установлена",
        "tg": "Ҳадисҳои умумӣ дар бораи посух ба муаззин; формулаи алоҳидаи саҳеҳ пас аз «Қод қоматис-салoh» муқаррар нашудааст",
        "uz": "Muazzinga javob haqidagi umumiy hadislar; «Qad qamatis-saloh» so‘zlaridan keyin alohida sahih formula belgilanmagan",
        "en": "General hadiths on responding to the caller; no separate authentic formula after “Qad qamatis-salah” is established",
    },
}

RABBIGHFIR_LI = {
    "arabic": "رَبِّ اغْفِرْ وَارْحَمْ، وَأَنْتَ خَيْرُ الرَّاحِمِينَ",
    "transliteration": "Rabbigh-fir warham, wa anta khayrur-rahimin.",
    "translation": {
        "ru": "Господь мой, прости и помилуй, ведь Ты — Наилучший из милосердных.",
        "tg": "Эй Парвардигори ман, биёмурз ва раҳм кун, зеро Ту беҳтарини меҳрубононӣ.",
        "uz": "Robbim, mag‘firat qil va rahm et. Sen rahm qiluvchilarning eng yaxshisisan.",
        "en": "My Lord, forgive and have mercy, for You are the best of those who show mercy.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Му’минун», 23:118",
        "tg": "Қуръон, сураи «Ал-Муъминун», 23:118",
        "uz": "Qur’on, «Al-Mu’minun» surasi, 23:118",
        "en": "Qur’an, Surah al-Mu’minun, 23:118",
    },
    "notes": {
        "ru": "Полный коранический аят 23:118 без сокращения до «رَبِّ اغْفِرْ لِي».",
        "tg": "Ояти пурраи қуръонии 23:118 бе мухтасар кардан то «Rabbighfir li».",
        "uz": "23:118 oyatining to‘liq matni «Rabbighfir li»gacha qisqartirilmagan.",
        "en": "The full Quranic verse 23:118, not shortened to “Rabbighfir li”.",
    },
}

RABBI_ZIDNI_ILMA_NOTES = {
    "ru": "Контекстный вход к установленной коранической формуле 20:114 без дублирования физического текста.",
    "tg": "Воридшавии контекстӣ ба формулаи қуръонии собитшудаи 20:114 бе такрори матни физикӣ.",
    "uz": "20:114 sobit Qur’on formulasiga fizik matnni takrorlamasdan kontekstli kirish.",
    "en": "A contextual entry to the established Quranic formula 20:114 without duplicating the physical text.",
}

YUNUS_DUA = {
    "arabic": "لَا إِلَهَ إِلَّا أَنْتَ، سُبْحَانَكَ، إِنِّي كُنْتُ مِنَ الظَّالِمِينَ",
    "transliteration": "La ilaha illa anta, subhanaka, inni kuntu minaz-zalimin.",
    "translation": {
        "ru": "Нет божества, достойного поклонения, кроме Тебя. Пречист Ты! Поистине, я был из числа несправедливых.",
        "tg": "Мавҷуди барҳаққи ибодатшаванда, ғайри Ту нест. Пок аст Ту! Бидуни шубҳа, ман аз золимон будам.",
        "uz": "Sendan boshqa haqiqiy ma’buda yo‘q. Sen poksan! Albatta, men zolimlardan edim.",
        "en": "There is no deity worthy of worship except You. Exalted are You! Indeed, I have been of the wrongdoers.",
    },
    "source": {
        "ru": "Коран, сура «Аль-Анбия», 21:87",
        "tg": "Қуръон, сураи «Ал-Aнбиё», 21:87",
        "uz": "Qur’on, «Al-Anbiya» surasi, 21:87",
        "en": "Qur’an, Surah al-Anbiya, 21:87",
    },
}

DUA_NUH_NOTES = {
    "ru": "Подборка установленных коранических дуа Нуха عليه السلام из трёх отдельных аятов. Аяты не склеиваются.",
    "tg": "Маҷмӯаи дуоҳои қуръонии собитшудаи Нӯҳ عليه السلام аз се ояти алоҳида. Оятҳо якҷо намешаванд.",
    "uz": "Nuh عليه السلامning uch alohida oyatidan sobit Qur’on duolari to‘plami. Oyatlar birlashtirilmaydi.",
    "en": "A collection of established Quranic supplications of Nuh عليه السلام from three separate verses. The verses are not merged.",
}

DUA_MUHAMMAD_NOTES = {
    "ru": "Подборка коранических дуа, которым Аллах обучил Пророка Мухаммада ﷺ, из четырёх отдельных аятов. Не является полным собранием всех его дуа.",
    "tg": "Маҷмӯаи дуоҳои қуръонӣ, ки Аллоҳ ба Паёмбар Муҳаммад ﷺ омӯзонидааст, аз чор ояти алоҳида. Маҷмӯаи пурраи ҳамаи дуоҳои ӯ нест.",
    "uz": "Alloh Muhammad ﷺga o‘rgatgan to‘rt alohida oyatdan Qur’on duolari to‘plami. Uning barcha duolarining to‘liq jamlanmasi emas.",
    "en": "A collection of Quranic supplications taught by Allah to Prophet Muhammad ﷺ from four separate verses. It is not a complete compilation of all his supplications.",
}

OTHER_QURANIC_DUAS_NOTES = {
    "ru": "Тематический список утверждённых коранических дуа из проекта. Не является обязательной последовательностью чтения и не объединяет аяты в один текст.",
    "tg": "Рӯйхати мавзӯии дуоҳои қуръонии тасдиқшудаи лоиҳа. Тартиби ҳатмии хондан нест ва оятҳоро якҷо намекунад.",
    "uz": "Loyihadagi tasdiqlangan Qur’on duolarining mavzuli ro‘yxati. Majburiy o‘qish ketma-ketligi emas va oyatlarni birlashtirmaydi.",
    "en": "A thematic list of approved Quranic supplications from the project. It is not a compulsory reading sequence and does not merge verses into one text.",
}

FROM_SHAYTAN_ANGER_TITLE = {
    "ru": "Защита от шайтана при гневе",
    "tg": "Ҳифз аз шайтон ҳангоми хашам",
    "uz": "G‘azabda shaytondan himoya",
    "en": "Protection from Satan when angry",
}

FROM_SHAYTAN_NOTES = {
    "ru": "Использовать только установленные аяты, дуа и азкары. Не добавлять амулеты, неизвестные формулы и суеверные действия.",
    "tg": "Танҳо оятҳо, дуо ва азкори собитшударо истифода баред. Талisman, формулаҳои номаълум ва амалҳои хурофотиро илова накунед.",
    "uz": "Faqat sobit oyatlar, duolar va azkorlardan foydalaning. Tilsimlar, noma’lum formulalar va khurafot amallarini qo‘shmang.",
    "en": "Use only established verses, supplications and adhkar. Do not add amulets, unknown formulas or superstitious practices.",
}

DAILY_ESSENTIAL_ITEM_IDS = [
    "waking_up",
    "before_wudu",
    "after_wudu",
    "entering_toilet",
    "leaving_toilet",
    "leaving_home",
    "entering_mosque",
    "before_eating",
    "after_eating_provision",
    "sayyidul_istighfar",
    "evening_by_allah",
    "entering_home",
    "before_sleep_dua",
    "sleep_surrender",
]

OTHER_QURANIC_DUAS_ITEM_IDS = [
    "rabbana_atina",
    "rabbana_ghfir_lana",
    "rabbi_zidni_ilma_quran",
    "rabbighfir_li",
    "rabbishrahli_sadri",
    "rabbi_inni_lima_anzalta",
    "rabbana_la_tuzigh",
    "rabbana_hablana",
    "parents_mercy",
    "parents_and_believers_forgiveness",
    "prayer_for_self_and_offspring",
    "ayyub_affliction_mercy",
    "yunus_dua",
]

DUA_NUH_ITEM_IDS = [
    "noah_parents_home_believers",
    "noah_help_against_denial",
    "noah_blessed_landing",
]

DUA_MUHAMMAD_ITEM_IDS = [
    "rabbi_zidni_ilma_quran",
    "truthful_entrance_and_exit",
    "prophet_refuge_from_devils",
    "prophet_judge_with_truth",
]

DUA_ISA_ITEM_IDS = [
    "isa_table_spread",
    "isa_servants_forgiveness",
]

written_files: list[str] = []


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    written_files.append(str(path.relative_to(ROOT)).replace("\\", "/"))


def patch_catalog_titles(locale: str, title_map: dict[str, str]) -> None:
    catalog_path = ITEMS / locale / "duas/catalog.json"
    data = json.loads(catalog_path.read_text(encoding="utf-8"))
    for section in data["sections"]:
        for item in section.get("items", []):
            if item["id"] in title_map:
                item["title"] = title_map[item["id"]]
    write_json(catalog_path, data)


def physical_card(
    card_id: str,
    locale: str,
    arabic: str,
    transliteration: str,
    translation: str,
    source: str,
    notes: str | None = None,
    repeat: int | None = 1,
) -> dict:
    data: dict = {
        "id": card_id,
        "status": "available",
        "source": source,
        "repeat": repeat,
        "entries": [
            {
                "arabic": arabic,
                "transliteration": transliteration,
                "translation": translation,
            }
        ],
    }
    if notes:
        data["notes"] = notes
    return data


def instruction_card(
    card_id: str,
    locale: str,
    translation: str,
    source: str,
    *,
    arabic: str = "",
    transliteration: str = "",
    notes: str | None = None,
    repeat: int = 1,
    related_item_ids: list[str] | None = None,
) -> dict:
    data: dict = {
        "id": card_id,
        "status": "available",
        "source": source,
        "repeat": repeat,
        "entries": [
            {
                "arabic": arabic,
                "transliteration": transliteration,
                "translation": translation,
                "kind": "instruction",
            }
        ],
    }
    if notes:
        data["notes"] = notes
    if related_item_ids:
        data["related_item_ids"] = related_item_ids
    return data


def reference_card(
    card_id: str,
    related_id: str,
    context: str,
    notes: str,
) -> dict:
    return {
        "id": card_id,
        "type": "reference",
        "status": "available",
        "related_dua_id": related_id,
        "context": context,
        "notes": notes,
    }


def collection_card(
    card_id: str,
    item_ids: list[str],
    notes: str,
    item_titles: dict[str, str] | None = None,
) -> dict:
    data: dict = {
        "id": card_id,
        "type": "collection",
        "status": "available",
        "item_ids": item_ids,
        "notes": notes,
    }
    if item_titles:
        data["item_titles"] = item_titles
    return data


def apply_empty_ids(locale: str, items_dir: Path) -> None:
    write_json(
        items_dir / "straighten_rows.json",
        instruction_card(
            "straighten_rows",
            locale,
            STRAIGHTEN_ROWS["translation"][locale],
            STRAIGHTEN_ROWS["source"][locale],
            arabic=STRAIGHTEN_ROWS["arabic"],
            transliteration=STRAIGHTEN_ROWS["transliteration"],
            notes=STRAIGHTEN_ROWS["notes"][locale],
        ),
    )
    write_json(
        items_dir / "for_parents.json",
        reference_card(
            "for_parents",
            "parents_mercy",
            "family",
            FOR_PARENTS_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "for_children.json",
        collection_card(
            "for_children",
            ["children_protection_ibrahim", "prayer_for_self_and_offspring"],
            FOR_CHILDREN_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "for_spouse.json",
        reference_card(
            "for_spouse",
            "spouse_goodness_and_protection",
            "family",
            FOR_SPOUSE_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "newborn.json",
        instruction_card(
            "newborn",
            locale,
            NEWBORN_INSTRUCTION[locale],
            NEWBORN_SOURCE[locale],
            related_item_ids=[
                "children_protection_ibrahim",
                "righteous_offspring_zakariyya",
            ],
        ),
    )
    write_json(
        items_dir / "for_family.json",
        reference_card(
            "for_family",
            "family_comfort_and_leadership",
            "family",
            FOR_FAMILY_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "for_relatives.json",
        collection_card(
            "for_relatives",
            ["parents_mercy", "parents_and_believers_forgiveness"],
            FOR_RELATIVES_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "before_work.json",
        instruction_card(
            "before_work",
            locale,
            BEFORE_WORK["translation"][locale],
            BEFORE_WORK["source"][locale],
            arabic=BEFORE_WORK["arabic"],
            transliteration=BEFORE_WORK["transliteration"],
        ),
    )
    write_json(
        items_dir / "before_exam.json",
        collection_card(
            "before_exam",
            ["rabbishrahli_sadri", "rabbi_zidni_ilma_quran"],
            BEFORE_EXAM_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "useful_knowledge.json",
        reference_card(
            "useful_knowledge",
            "fajr_beneficial_knowledge_provision_deeds",
            "work_study",
            USEFUL_KNOWLEDGE_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "halal_rizq_work.json",
        reference_card(
            "halal_rizq_work",
            "lawful_sufficiency_and_grace",
            "work_study",
            HALAL_RIZQ_WORK_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "rabbana_ghfir_lana.json",
        physical_card(
            "rabbana_ghfir_lana",
            locale,
            RABBANA_GHFIR_LANA["arabic"],
            RABBANA_GHFIR_LANA["transliteration"],
            RABBANA_GHFIR_LANA["translation"][locale],
            RABBANA_GHFIR_LANA["source"][locale],
            RABBANA_GHFIR_LANA["notes"][locale],
        ),
    )
    write_json(
        items_dir / "dua_isa.json",
        collection_card("dua_isa", DUA_ISA_ITEM_IDS, DUA_ISA_NOTES[locale]),
    )


def apply_new_physical_cards(locale: str, items_dir: Path) -> None:
    write_json(
        items_dir / "opening_takbir.json",
        physical_card(
            "opening_takbir",
            locale,
            OPENING_TAKBIR["arabic"],
            OPENING_TAKBIR["transliteration"],
            OPENING_TAKBIR["translation"][locale],
            OPENING_TAKBIR["source"][locale],
            OPENING_TAKBIR["notes"][locale],
        ),
    )
    write_json(
        items_dir / "before_wudu.json",
        physical_card(
            "before_wudu",
            locale,
            BEFORE_WUDU["arabic"],
            BEFORE_WUDU["transliteration"],
            BEFORE_WUDU["translation"][locale],
            BEFORE_WUDU["source"][locale],
            BEFORE_WUDU["notes"][locale],
        ),
    )
    write_json(
        items_dir / "isa_table_spread.json",
        physical_card(
            "isa_table_spread",
            locale,
            ISA_TABLE_SPREAD["arabic"],
            ISA_TABLE_SPREAD["transliteration"],
            ISA_TABLE_SPREAD["translation"][locale],
            ISA_TABLE_SPREAD["source"][locale],
        ),
    )
    write_json(
        items_dir / "isa_servants_forgiveness.json",
        physical_card(
            "isa_servants_forgiveness",
            locale,
            ISA_SERVANTS_FORGIVENESS["arabic"],
            ISA_SERVANTS_FORGIVENESS["transliteration"],
            ISA_SERVANTS_FORGIVENESS["translation"][locale],
            ISA_SERVANTS_FORGIVENESS["source"][locale],
        ),
    )
    write_json(
        items_dir / "noah_help_against_denial.json",
        physical_card(
            "noah_help_against_denial",
            locale,
            NOAH_HELP["arabic"],
            NOAH_HELP["transliteration"],
            NOAH_HELP["translation"][locale],
            NOAH_HELP["source"][locale],
        ),
    )
    write_json(
        items_dir / "noah_blessed_landing.json",
        physical_card(
            "noah_blessed_landing",
            locale,
            NOAH_BLESSED["arabic"],
            NOAH_BLESSED["transliteration"],
            NOAH_BLESSED["translation"][locale],
            NOAH_BLESSED["source"][locale],
        ),
    )
    write_json(
        items_dir / "prophet_refuge_from_devils.json",
        physical_card(
            "prophet_refuge_from_devils",
            locale,
            PROPHET_REFUGE["arabic"],
            PROPHET_REFUGE["transliteration"],
            PROPHET_REFUGE["translation"][locale],
            PROPHET_REFUGE["source"][locale],
        ),
    )
    write_json(
        items_dir / "prophet_judge_with_truth.json",
        physical_card(
            "prophet_judge_with_truth",
            locale,
            PROPHET_JUDGE["arabic"],
            PROPHET_JUDGE["transliteration"],
            PROPHET_JUDGE["translation"][locale],
            PROPHET_JUDGE["source"][locale],
        ),
    )


def apply_updates(locale: str, items_dir: Path) -> None:
    write_json(
        items_dir / "iqamah_started.json",
        instruction_card(
            "iqamah_started",
            locale,
            IQAMAH_STARTED["translation"][locale],
            IQAMAH_STARTED["source"][locale],
        ),
    )
    write_json(
        items_dir / "rabbighfir_li.json",
        physical_card(
            "rabbighfir_li",
            locale,
            RABBIGHFIR_LI["arabic"],
            RABBIGHFIR_LI["transliteration"],
            RABBIGHFIR_LI["translation"][locale],
            RABBIGHFIR_LI["source"][locale],
            RABBIGHFIR_LI["notes"][locale],
        ),
    )
    write_json(
        items_dir / "rabbi_zidni_ilma.json",
        reference_card(
            "rabbi_zidni_ilma",
            "increase_in_knowledge",
            "work_study",
            RABBI_ZIDNI_ILMA_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "yunus_dua.json",
        physical_card(
            "yunus_dua",
            locale,
            YUNUS_DUA["arabic"],
            YUNUS_DUA["transliteration"],
            YUNUS_DUA["translation"][locale],
            YUNUS_DUA["source"][locale],
            repeat=None,
        ),
    )
    write_json(
        items_dir / "dua_nuh.json",
        collection_card("dua_nuh", DUA_NUH_ITEM_IDS, DUA_NUH_NOTES[locale]),
    )
    write_json(
        items_dir / "dua_muhammad.json",
        collection_card(
            "dua_muhammad",
            DUA_MUHAMMAD_ITEM_IDS,
            DUA_MUHAMMAD_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "other_quranic_duas.json",
        collection_card(
            "other_quranic_duas",
            OTHER_QURANIC_DUAS_ITEM_IDS,
            OTHER_QURANIC_DUAS_NOTES[locale],
        ),
    )
    write_json(
        items_dir / "daily_essential_duas.json",
        collection_card("daily_essential_duas", DAILY_ESSENTIAL_ITEM_IDS, ""),
    )
    write_json(
        items_dir / "from_shaytan.json",
        collection_card(
            "from_shaytan",
            [
                "anger_refuge",
                "seeking_refuge_from_self",
                "ayat_al_kursi_after_prayer",
                "sleep_ayat_al_kursi",
                "morning_three_surahs",
                "evening_three_surahs",
                "sleep_three_quls",
                "after_bad_dream",
            ],
            FROM_SHAYTAN_NOTES[locale],
            item_titles={"anger_refuge": FROM_SHAYTAN_ANGER_TITLE[locale]},
        ),
    )


def main() -> None:
    global written_files
    written_files = []

    for locale in LOCALES:
        items_dir = ITEMS / locale / "duas/items"
        apply_empty_ids(locale, items_dir)
        apply_new_physical_cards(locale, items_dir)
        apply_updates(locale, items_dir)
        patch_catalog_titles(locale, {"rabbighfir_li": RABBIGHFIR_LI_CATALOG_TITLES[locale]})

    print(f"Editorial fixes applied: {len(written_files)} files written.")
    for path in written_files:
        print(f"  {path}")


if __name__ == "__main__":
    main()
