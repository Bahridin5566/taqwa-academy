"""Hand-crafted Module 2 lesson texts for Taqwa Academy (4 locales)."""

from __future__ import annotations

from typing import Any

REVIEW_TITLES = {
    "ru": "Вопросы для повторения",
    "en": "Review questions",
    "tg": "Саволҳо барои такрор",
    "uz": "Takrorlash savollari",
}

ASSIGNMENT_TITLES = {
    "ru": "Практическое задание",
    "en": "Practical assignment",
    "tg": "Вазифаи амалӣ",
    "uz": "Amaliy topshiriq",
}

SOURCE_BOOK = "Тахарат и намаз (Хузур, 2013)"

LESSON_SOURCES: dict[str, list[dict[str, Any]]] = {
    "validity_conditions_of_prayer": [
        {"type": "quran", "title": "Коран", "reference": "аль-Маида 5:6", "surah": "5", "ayah": "6", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "quran", "title": "Коран", "reference": "ан-Ниса 4:103", "surah": "4", "ayah": "103", "sourceBook": SOURCE_BOOK, "page": 51, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "hadith", "title": "Сахих аль-Бухари", "reference": "О намерениях", "sourceBook": SOURCE_BOOK, "page": 54, "fiqhSchool": "hanafi", "verificationStatus": "needsVerification"},
        {"type": "fiqh", "title": "Шарут ас-салят", "reference": "Восемь внешних условий", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "prayer_times": [
        {"type": "quran", "title": "Коран", "reference": "ан-Ниса 4:103", "surah": "4", "ayah": "103", "sourceBook": SOURCE_BOOK, "page": 51, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "fiqh", "title": "Время пяти намазов", "reference": "Границы времён", "sourceBook": SOURCE_BOOK, "page": 50, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "forbidden_times": [
        {"type": "hadith", "title": "Сахих аль-Бухари; Сахих Муслим", "reference": "Запрет нафиля после фаджра и асра", "sourceBook": SOURCE_BOOK, "page": 101, "fiqhSchool": "hanafi", "verificationStatus": "needsVerification"},
        {"type": "hadith", "title": "Сахих Муслим", "reference": "Запрет при восходе, зените и заходе", "sourceBook": SOURCE_BOOK, "page": 102, "fiqhSchool": "hanafi", "verificationStatus": "needsVerification"},
        {"type": "fiqh", "title": "Запретные времена для нафиля", "reference": "Список периодов", "sourceBook": SOURCE_BOOK, "page": 101, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "body_purity": [
        {"type": "quran", "title": "Коран", "reference": "аль-Маида 5:6", "surah": "5", "ayah": "6", "sourceBook": SOURCE_BOOK, "page": 16, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "quran", "title": "Коран", "reference": "аль-Мулк 87:14-15", "surah": "87", "ayah": "14-15", "sourceBook": SOURCE_BOOK, "page": 15, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "hadith", "title": "Сахих аль-Бухари; Сахих Муслим", "reference": "Описание вуду Пророка", "sourceBook": SOURCE_BOOK, "page": 17, "fiqhSchool": "hanafi", "verificationStatus": "needsVerification"},
        {"type": "fiqh", "title": "Тахарат тела", "reference": "Вуду и гусль", "sourceBook": SOURCE_BOOK, "page": 16, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "clothing_purity": [
        {"type": "quran", "title": "Коран", "reference": "аль-Муддассир 74:4", "surah": "74", "ayah": "4", "sourceBook": SOURCE_BOOK, "page": 53, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "hadith", "title": "Сахих аль-Бухари", "reference": "Кровь хайд на одежде", "sourceBook": SOURCE_BOOK, "page": 53, "fiqhSchool": "hanafi", "verificationStatus": "needsVerification"},
        {"type": "fiqh", "title": "Чистота одежды", "reference": "Шарт намаза №2", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "place_purity": [
        {"type": "fiqh", "title": "Чистота места", "reference": "Шарт намаза №3", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "fiqh", "title": "Танаджус", "reference": "Нечистота на коврике", "sourceBook": SOURCE_BOOK, "page": 71, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "awrah": [
        {"type": "quran", "title": "Коран", "reference": "ан-Ниса 4:31", "surah": "4", "ayah": "31", "sourceBook": SOURCE_BOOK, "page": 53, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "fiqh", "title": "Покрытие аурата", "reference": "Шарт намаза №5", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "qibla": [
        {"type": "quran", "title": "Коран", "reference": "аль-Бакара 2:150", "surah": "2", "ayah": "150", "sourceBook": SOURCE_BOOK, "page": 53, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
        {"type": "fiqh", "title": "Направление к кибле", "reference": "Шарт намаза №7", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
    "intention_niyyah": [
        {"type": "hadith", "title": "Сахих аль-Бухари", "reference": "Дела по намерениям", "sourceBook": SOURCE_BOOK, "page": 54, "fiqhSchool": "hanafi", "verificationStatus": "needsVerification"},
        {"type": "fiqh", "title": "Ният", "reference": "Шарт намаза №8", "sourceBook": SOURCE_BOOK, "page": 52, "fiqhSchool": "hanafi", "verificationStatus": "pending"},
    ],
}

RELIGIOUS_REVIEW_NOTES: dict[str, dict[str, str]] = {
    "validity_conditions_of_prayer": {
        "ru": "Проверить формулировку восьми шарут и отличие от арканов; черновик по ханифитскому учебнику Хузур.",
        "en": "Verify eight shurut wording and distinction from arkan; Hanafi draft from Khuzur manual.",
        "tg": "Ҳашт шарти намоз ва фарқ аз арконро санҷед; қораламаи ҳанафӣ.",
        "uz": "Sakkiz shart va arkonlar farqini tekshiring; Hanafiy qoralama.",
    },
    "prayer_times": {
        "ru": "Уточнить границы зухра (2× тень) и современные методы определения времени.",
        "en": "Clarify Dhuhr end boundary (2× shadow) and modern time calculation.",
        "tg": "Охири зуҳр (2× соя) ва усулҳои муосирро санҷед.",
        "uz": "Zuhr tugashi (2× soya) va zamonaviy usullarni aniqlashtiring.",
    },
    "forbidden_times": {
        "ru": "Разграничить запрет нафиля и допустимость фарда/каза; проверить правило полчаса.",
        "en": "Distinguish nafl prohibition from fard/qada allowance; verify half-hour rule.",
        "tg": "Манъи нафл ва иҷозати фарз/қазоро ҷудо кунед.",
        "uz": "Nafl taqiqi va farz/qazo ruxsatini ajrating.",
    },
    "body_purity": {
        "ru": "Детали вуду и гусля отложены на модули 3–4; проверить перечень портящих вуду.",
        "en": "Wudu/ghusl details deferred to modules 3–4; verify what breaks wudu.",
        "tg": "Тафсилоти вуду/ғусл дар модули 3–4; рӯйхати батилкунандаро санҷед.",
        "uz": "Tahorat/g'usl tafsilotlari 3–4-modulda; nima buzadiganini tekshiring.",
    },
    "clothing_purity": {
        "ru": "Минимальный размер наджасы на одежде не раскрыт в источнике — нужна доп. проверка.",
        "en": "Minimum najasah amount on clothes not in source — needs extra verification.",
        "tg": "Андозаи минималии наҷосат дар китоб нест — санҷиш лозим.",
        "uz": "Kiyimdagi najosat miqdori kitobda yo'q — qo'shimcha tekshiruv kerak.",
    },
    "place_purity": {
        "ru": "Правила очищения твёрдых поверхностей — дополнить из классических ханифитских текстов.",
        "en": "Rules for cleaning solid surfaces need classical Hanafi supplement.",
        "tg": "Тозакунии сатҳи қаттӣ — манбаи иловагӣ лозим.",
        "uz": "Qattiq yuzani tozalash qoidalari qo'shimcha manba talab qiladi.",
    },
    "awrah": {
        "ru": "Сверить границы аурата мужчины (пупок–колено) с Нур ул-Идах.",
        "en": "Cross-check men's awrah (navel to knee) with Nur al-Idah.",
        "tg": "Аврати мард (ном–занӯ) бо Нур ул-Идоҳ мувофиқ кунед.",
        "uz": "Erkak avrati (kindik–tizza) Nur ul-Idah bilan solishtiring.",
    },
    "qibla": {
        "ru": "Допустимое отклонение и намаз в транспорте — вне книги; подать упрощённо.",
        "en": "Permissible deviation and transport prayer beyond book; keep introductory.",
        "tg": "Инклиф ва намоз дар нақлиёт — берун аз китоб; мухтасар.",
        "uz": "Burilish va transportda namoz kitobdan tashqari; soddalashtirilgan.",
    },
    "intention_niyyah": {
        "ru": "Произнесение нията вслух — рекомендация части учёных, не единогласный фард.",
        "en": "Speaking niyyah aloud is recommended by some scholars, not unanimous fard.",
        "tg": "Нияти овозӣ — тавсияи баъзе уламо, на фарзи якдилона.",
        "uz": "Niyatni ovoz chiqarish ba'zi ulamolar tavsiyasi, yagona farz emas.",
    },
}

def _lesson(
    *,
    ru: dict[str, Any],
    en: dict[str, Any],
    tg: dict[str, Any],
    uz: dict[str, Any],
) -> dict[str, dict[str, Any]]:
    return {"ru": ru, "en": en, "tg": tg, "uz": uz}


LESSON_CONTENT: dict[str, dict[str, dict[str, Any]]] = {
    "validity_conditions_of_prayer": _lesson(
        ru={
            "lessonObjective": "Узнать восемь внешних условий (шарут), без которых намаз не считается действительным.",
            "introduction": (
                "После знакомства с самим намазом логично спросить: что должно быть готово до такбира? "
                "В ханафитском фикхе такие требования называют шарут — внешние условия действительности. "
                "Этот урок даёт общую карту подготовки; детали чистоты и омовения раскроются в следующих уроках модуля."
            ),
            "mainText": [
                (
                    "Шарут ас-салят — это восемь условий, которые должны соблюдаться до начала намаза и в течение всей молитвы. "
                    "Если хотя бы одно из них отсутствует, поклонение не засчитывается как установленный намаз, "
                    "даже если человек совершил все движения правильно. Поэтому шарут относят к «внешним» условиям: "
                    "они не являются частью самого ритуала, но без них ритуал не начинается по шариату. "
                    "В этом курсе шарут изучаются до арканов (обязательных частей внутри намаза), "
                    "потому что подготовка всегда предшествует совершению."
                ),
                (
                    "Первое условие — очищение тела от хадис, то есть от большого осквернения, требующего гусля. "
                    "Второе — чистота одежды от посторонней грязи и нечистоты. Третье — чистота места, "
                    "где вы стоите, кладеёте лоб или колени. Четвёртое — наличие вуду, малого омовения. "
                    "Пятое — прикрытие аурата, частей тела, которые нельзя показывать в молитве. "
                    "Шестое — наступление времени данного намаза. Седьмое — обращение к кибле. "
                    "Восьмое — искреннее намерение (ният) совершить именно этот намаз."
                ),
                (
                    "Важно не путать шарут с арканами и ваджибами. Арканы — обязательные действия и слова внутри намаза: "
                    "такбир, стояние, чтение, руку, суджуд и другие элементы, о которых вы подробно узнаете в модуле 9. "
                    "Ваджибы — тоже внутренние обязанности, но при их пропуске намаз можно исправить особым способом. "
                    "Шарут же относятся к подготовке снаружи: если вы начали без вуду или не в своё время, "
                    "намаз недействителен целиком, и саджда саhв здесь не помогает."
                ),
                (
                    "Основа всех условий — тахарат, ритуальная чистота. Без неё невозможно приблизиться к Аллаху "
                    "установленным поклонением. Коран связывает очищение с намазом напрямую: "
                    "верующий очищается, затем совершает молитву. Поэтому модуль «Подготовка к намазу» "
                    "начинается с общей схемы шарут, а затем подробно разбирает время, чистоту тела, одежды, места, "
                    "аурат, киблу и намерение. Такой порядок помогает не перескакивать через фундамент."
                ),
                (
                    "Намаз, совершённый до наступления времени, не считается выполненным фардом этого намаза. "
                    "Если время вышло, молитву нужно восполнить (каза), но полного вознаграждения за своевременное "
                    "совершение уже не будет. Это показывает, насколько шарут «времени» связан с духовной дисциплиной: "
                    "намаз — не когда удобно, а когда Аллах установил. Расписание мечети или приложение "
                    "помогают начинающему не гадать, а опираться на расчёт."
                ),
                (
                    "Ният — последний в списке шарут, но по значению он первый: без намерения в сердце "
                    "внешние действия не становятся поклонением. Человек может стоять в той же позе, "
                    "произносить те же слова, но если он не намеревался совершить конкретный намаз, "
                    "это не салят. Намерение связывает тело, речь и осознанность. "
                    "Об этом подробнее в уроке 15; здесь достаточно помнить, что ният — обязательное условие, а не просто пожелание."
                ),
                (
                    "Для новообращённого полезна простая памятка: перед намазом спросите себя — "
                    "чисто ли тело и одежда, чисто ли место, есть ли вуду, прикрыт ли аурат, "
                    "наступило ли время, верно ли направление, есть ли намерение? "
                    "Если на какой-то пункт ответ «нет», сначала устраните проблему, потом начинайте. "
                    "Такая привычка формируется быстрее, чем кажется, и избавляет от частых сомнений после молитвы."
                ),
                (
                    "Материал этого урока — черновик по широко распространённой ханифитской традиции "
                    "(в том числе по учебнику «Тахарат и намаз»). Он не заменяет наставника и не претендует "
                    "на исчерпывающее изложение всех тонкостей. Если вы следуете другому мазхабу, "
                    "список шарут в целом совпадает, но отдельные детали могут различаться — уточняйте у местных учёных."
                ),
            ],
            "quranEvidence": "О вы, которые уверовали! Когда встаёте на молитву, то мойте лица… (аль-Маида, 5:6).",
            "hadithEvidence": {
                "text": "В хадисе, приводимом в «Сахих аль-Бухари», сказано: «Поистине, дела только по намерениям». Точный текст и степень достоверности следует сверить у учёных.",
                "sourceVerificationRequired": True,
            },
            "fiqhHanafi": (
                "По ханафитскому мазхабу без восьми шарут намаз недействителен. "
                "Их отсутствие не исправляется садждой саhв — нужно устранить условие и повторить молитву."
            ),
            "practice": "Запишите восемь шарут по памяти и отметьте, какие из них вы уже понимаете, а какие требуют отдельного урока.",
            "importantNote": "Черновик для религиозной проверки. Не смешивайте шарут с арканами намаза.",
            "commonMistake": "Начинать намаз без проверки условий и надеяться «исправить потом» садждой забвения.",
            "remember": "Восемь шарут — внешние условия: чистота тела, одежды, места, вуду, аурат, время, кибла, ният.",
            "assignment": {"text": "Составьте личный чек-лист из восьми пунктов и повесьте его там, где готовитесь к намазу."},
            "reviewQuestions": [
                {"id": "validity_conditions_rq1", "type": "single", "question": "Сколько внешних шарут у намаза по этому уроку?", "options": ["8", "5", "12"], "answer": "8"},
                {"id": "validity_conditions_rq2", "type": "true_false", "question": "Шарут относятся к подготовке до и во время намаза, а не к движениям внутри ракаата.", "options": ["Верно", "Неверно"], "answer": "Верно"},
                {"id": "validity_conditions_rq3", "type": "multiple", "question": "Выберите шарут из списка", "options": ["Вуду", "Руку", "Кибла", "Салават"], "answers": ["Вуду", "Кибла"]},
            ],
            "summary": (
                "Действительный намаз требует восьми внешних шарут: чистоты тела, одежды и места, вуду, "
                "покрытия аурата, наступления времени, киблы и нията. Шарут отличаются от арканов внутри молитвы. "
                "Тахарат — основа подготовки."
            ),
        },
        en={
            "lessonObjective": "Learn the eight external conditions (shurut) without which Salah is not valid.",
            "introduction": (
                "After learning what Salah is, the next question is: what must be ready before the opening takbir? "
                "In Hanafi fiqh these requirements are called shurut — external conditions of validity. "
                "This lesson maps preparation; details of purity and ablution unfold in the following lessons of this module."
            ),
            "mainText": [
                (
                    "Shurut as-salat are eight conditions that must be fulfilled before Salah begins and maintained throughout it. "
                    "If even one is missing, the act does not count as the prescribed prayer, "
                    "even when movements look correct. Shurut are therefore 'external': they are not part of the ritual itself, "
                    "yet the ritual cannot validly start without them. This course studies shurut before arkan (obligatory acts inside Salah) "
                    "because preparation always comes before performance."
                ),
                (
                    "First: purification of the body from hadath (major impurity requiring ghusl). "
                    "Second: purity of clothing from filth and najasah. Third: purity of the place where you stand or prostrate. "
                    "Fourth: wudu (minor ablution). Fifth: covering the awrah. Sixth: arrival of the prayer's time. "
                    "Seventh: facing the qiblah. Eighth: sincere intention (niyyah) to perform this specific prayer."
                ),
                (
                    "Do not confuse shurut with arkan and wajibs. Arkan are obligatory acts and words inside Salah: "
                    "takbir, standing, recitation, ruku, sujud, and more (module 9). Wajibs are also internal duties; "
                    "if missed, Salah may be corrected in a special way. Shurut belong to outward preparation: "
                    "starting without wudu or outside the correct time makes the prayer wholly invalid; sajdah sahw does not fix that."
                ),
                (
                    "The foundation of all conditions is taharah, ritual purity. Without it one cannot approach Allah "
                    "through prescribed worship. The Qur'an links purification with prayer directly. "
                    "Hence this module opens with the map of shurut, then examines time, bodily, clothing and place purity, "
                    "awrah, qiblah, and intention in turn. That order keeps beginners from skipping the foundation."
                ),
                (
                    "Salah performed before its time begins does not fulfill that fard. If time passes, qada is required, "
                    "but the full reward of praying on time is lost. This shows how the shurut of 'time' ties worship to discipline: "
                    "Salah is not whenever convenient, but when Allah decreed. Mosque timetables or reliable apps "
                    "help beginners avoid guesswork."
                ),
                (
                    "Niyyah is last on the list yet first in importance: without intention in the heart, "
                    "outward acts are not worship. One may stand in the same posture and repeat the same words, "
                    "but without intending this specific prayer it is not salat. Intention unites body, speech, and awareness. "
                    "Lesson 15 goes deeper; here remember niyyah is a required condition, not a mere wish."
                ),
                (
                    "A simple checklist helps new Muslims: before Salah ask — is the body and clothing clean, "
                    "is the place clean, is there wudu, is awrah covered, has time entered, is direction correct, is there intention? "
                    "If any answer is no, fix it first, then begin. This habit forms quickly and reduces post-prayer doubt."
                ),
                (
                    "This lesson is a draft aligned with widely taught Hanafi positions (including the manual 'Taharat wa Salah'). "
                    "It does not replace a teacher or claim exhaustive detail. Other madhhabs largely share the list of shurut "
                    "while differing in some particulars — consult local scholars when needed."
                ),
            ],
            "quranEvidence": "O you who believe! When you rise for prayer, wash your faces… (al-Ma'idah, 5:6).",
            "hadithEvidence": {
                "text": "A hadith in Sahih al-Bukhari states: 'Actions are only by intentions.' Exact wording and grading should be verified with scholars.",
                "sourceVerificationRequired": True,
            },
            "fiqhHanafi": "In the Hanafi school, Salah without the eight shurut is invalid. Missing shurut is not remedied by sajdah sahw; the condition must be met and the prayer repeated.",
            "practice": "Write the eight shurut from memory and mark which you already understand and which need their own lesson.",
            "importantNote": "Draft pending religious review. Do not mix shurut with arkan of Salah.",
            "commonMistake": "Starting Salah without checking conditions and hoping to 'fix it later' with sajdah sahw.",
            "remember": "Eight shurut: pure body, clothes, place, wudu, awrah covered, correct time, qiblah, niyyah.",
            "assignment": {"text": "Make a personal eight-point checklist and place it where you prepare for Salah."},
            "reviewQuestions": [
                {"id": "validity_conditions_rq1", "type": "single", "question": "How many external shurut does this lesson list?", "options": ["8", "5", "12"], "answer": "8"},
                {"id": "validity_conditions_rq2", "type": "true_false", "question": "Shurut concern preparation before and during Salah, not movements inside a rak'ah.", "options": ["True", "False"], "answer": "True"},
                {"id": "validity_conditions_rq3", "type": "multiple", "question": "Select shurut from the list", "options": ["Wudu", "Ruku", "Qiblah", "Salawat"], "answers": ["Wudu", "Qiblah"]},
            ],
            "summary": "Valid Salah requires eight external shurut: purity of body, clothes, and place, wudu, covering awrah, correct time, qiblah, and niyyah. Shurut differ from arkan inside the prayer. Taharah is the foundation of preparation.",
        },
        tg={
            "lessonObjective": "Ҳашт шарти берунии намозро бидонед, ки бе онҳо намоз эътибор намегирад.",
            "introduction": (
                "Пас аз шиносоӣ бо намоз, саволи навбатӣ ин аст: пеш аз такбир чӣ бояд омода бошад? "
                "Дар фиқҳи ҳанафӣ ин талаботҳо шарут номида мешаванд — шароити берунии эътибор. "
                "Ин дарс харитаи омодагиро медиҳад; тафсилоти покизагӣ дар дарсҳои минбаъдаи модул фашурда мешавад."
            ),
            "mainText": [
                (
                    "Шарут ас-салат ҳашт шарти аст, ки пеш аз оғози намоз ва дар тамоми он бояд мавҷуд бошад. "
                    "Агар ҳатто яке вуҷуд надошта бошад, ибодат ҳамчун намози муайян ҳисоб намешавад, "
                    "ҳатто агар ҳаракатҳо дуруст намоиш дода шаванд. Бинобар ин шарут «берунӣ» мебошанд: "
                    "онҳо қисми худи маросим нестанд, аммо бе онҳо маросим аз рӯи шариат оғоз намешавад. "
                    "Ин курс шарутро пеш аз арконҳо меомӯзонад, зеро омодагӣ ҳамеша пеш аз адо меояд."
                ),
                (
                    "Якум: пок кардани бадан аз ҳадис (наҷосати калон, ки ғусл талаб мекунад). "
                    "Дуюм: покизагии либос аз палидӣ ва наҷосат. Сеюм: покизагии ҷое, ки истода ё саҷда мекунед. "
                    "Чорум: вуду. Панҷум: пӯшидани аврат. Шашум: фаро расидани вақти намоз. "
                    "Ҳафтум: рӯ овардан ба қибла. Ҳаштум: нияти сахеҳ барои ҳамин намоз."
                ),
                (
                    "Шарутро бо аркон ва вожибҳо оштихоб накунед. Арконҳо амалҳо ва калимаҳои вожиби дохили намозанд: "
                    "такбир, қиём, қироат, рукуъ, саҷда ва ғайра (модули 9). Вожибҳо низ дохилӣ мебошанд; "
                    "агар гузошта шаванд, намоз бо роҳи махсус ислоҳ мешавад. Шарут ба омодагии берунӣ тааллуқ доранд: "
                    "оғоз бе вуду ё берун аз вақт намозро комилан ботил мекунад; саждаи саҳв инро ислоҳ намекунад."
                ),
                (
                    "Асоси ҳамаи шартҳо таҳорат аст. Бе он ба Аллоҳ бо ибодати муайян наздик шудан мумкин нест. "
                    "Қуръон покизагиро бо намоз пайванд медиҳад. Бинобар ин модул бо харитаи шарут оғоз мешавад, "
                    "сипас вақт, покизагии бадан, либос, ҷой, аврат, қибла ва ниятро ҷудогона мебарраад. "
                    "Ин тартиб кӯмак мекунад, ки асосро нагузаронед."
                ),
                (
                    "Намозе, ки пеш аз вуруд ба вақти он адо шавад, фарзи ҳамон намоз ҳисоб намешавад. "
                    "Агар вақт гузашт, қазо лозим аст, аммо аҷри пурраи намози ба вақт дода намешавад. "
                    "Ин нишон медиҳад, ки шарти «вақт» бо интизоми рӯҳонӣ пайванд дорад: "
                    "намоз на ҳар вақти мувофиқ, балки вақте, ки Аллоҳ муайян кардааст. "
                    "Ҷадвали масҷид ё барномаи боэътимод ба оғозкунандагон кӯмак мекунад."
                ),
                (
                    "Ният дар рӯйхат охирин аст, аммо аз лиҳози аҳамият аввалин: бе ният дар дил амалҳои берунӣ ибодат намешаванд. "
                    "Одам метавонад дар ҳамон ҳолат бистад ва ҳамон калимаҳоро гӯяд, аммо бе нияти ин намози мушаххас — ин салат нест. "
                    "Ният бадан, забон ва огоҳиро муттаҳид мекунад. Дарси 15 тафсил медиҳад; "
                    "инҷо дар хотир доред, ки ният шарти вожиб аст, на танҳо орзу."
                ),
                (
                    "Барои навомӯзанда рӯйхати сода мефоида: пеш аз намоз аз худ бипурсед — бадан ва либос пок аст, "
                    "ҷой пок аст, вуду ҳаст, аврат пӯшида аст, вақт даромадааст, самт дуруст аст, ният ҳаст? "
                    "Агар ҷавоб «не» бошад, аввал ислоҳ кунед, баъд оғоз кунед. Ин одат зуд шакл мегирад."
                ),
                (
                    "Материал ин дарс қораламаи мавқеъҳои васеъ паҳншудаи ҳанафӣ мебошад (аз ҷумла китоби «Таҳорат ва намоз»). "
                    "Он ҷойгузини устод нест ва пурра нест. Мазҳабҳои дигар рӯйхати шарутро умуман муштерак доранд, "
                    "аммо тафсилот фарқ мекунад — бо уламои маҳалли машварат кунед."
                ),
            ],
            "quranEvidence": "Эй имондорон! Вақте барои намоз мехезед, рӯйҳоро бишӯед… (ал-Моида, 5:6).",
            "hadithEvidence": {
                "text": "Дар ҳадиси «Саҳеҳи Бухорӣ» омадааст: «Амалҳо танҳо бо ниятҳо аст». Матни дақиқ ва дараҷаи саҳеҳиятро бо уламо санҷед.",
                "sourceVerificationRequired": True,
            },
            "fiqhHanafi": "Ба мазҳаби ҳанафӣ намоз бе ҳашт шарут ботил аст. Камомади шарут бо саждаи саҳв ислоҳ намешавад.",
            "practice": "Ҳашт шарутро аз ёд нависед ва қайд кунед, кадомашонро мефаҳмед ва кадомашон дарси алоҳида мехоҳанд.",
            "importantNote": "Қоралама барои санҷиши динӣ. Шарутро бо арконҳои намоз оштихоб накунед.",
            "commonMistake": "Оғози намоз бе санҷиши шартҳо ва умед ба «ислоҳ бо саждаи саҳв».",
            "remember": "Ҳашт шарут: бадан, либос, ҷой, вуду, аврат, вақт, қибла, ният.",
            "assignment": {"text": "Рӯйхати шахсии ҳашт нуктаро тайёр кунед ва дар ҷои омодагии намоз гузоред."},
            "reviewQuestions": [
                {"id": "validity_conditions_rq1", "type": "single", "question": "Чанд шарти берунӣ дар ин дарс?", "options": ["8", "5", "12"], "answer": "8"},
                {"id": "validity_conditions_rq2", "type": "true_false", "question": "Шарут ба омодагӣ пеш ва ҳангоми намоз тааллуқ доранд, на ба ҳаракатҳои дохили ракат.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
                {"id": "validity_conditions_rq3", "type": "multiple", "question": "Шарутро интихоб кунед", "options": ["Вуду", "Рукуъ", "Қибла", "Салавот"], "answers": ["Вуду", "Қибла"]},
            ],
            "summary": "Намози эътибордор ҳашт шарти берунӣ мехоҳад: покизагии бадан, либос, ҷой, вуду, аврат, вақт, қибла ва ният. Шарут аз арконҳои дохилӣ фарқ мекунанд. Таҳорат асоси омодагист.",
        },
        uz={
            "lessonObjective": "Sakkizta tashqi shart (shurut)ni bilish — ularsiz namoz amal qilmaydi.",
            "introduction": (
                "Namoz nima ekanini bilgach, keyingi savol: takbirdan oldin nima tayyor bo'lishi kerak? "
                "Hanafiy fiqhdagi bu talablar shurut deyiladi — amal qilishning tashqi shartlari. "
                "Bu dars tayyorgarlik xaritasini beradi; tozalik tafsilotlari modulning keyingi darslarida ochiladi."
            ),
            "mainText": [
                (
                    "Shurut as-salat sakkizta shartdir: namoz boshlanishidan oldin va butun davomida bajarilishi kerak. "
                    "Bittasi bo'lmasa ham, harakatlar to'g'ri ko'rinsa, bu belgilangan namoz hisoblanmaydi. "
                    "Shuning uchun shurut «tashqi» hisoblanadi: ular marosimning o'zi emas, lekin ularsiz marosim shar'iy jihatdan boshlanmaydi. "
                    "Kurs shurutni arkonlardan oldin o'rgatadi, chunki tayyorgarlik har doim adodan oldin keladi."
                ),
                (
                    "Birinchisi: badanni hadasdan (g'usl talab qiladigan katta najosatdan) tozalash. "
                    "Ikkinchisi: kiyimning ifloslik va najosatdan pokligi. Uchinchisi: turgan yoki sajda qilgan joyning tozaligi. "
                    "To'rtinchisi: tahorat (vudu). Beshinchisi: avratni yopish. Oltinchisi: namoz vaqtining kirishi. "
                    "Yettinchisi: qiblaga yuzlanish. Sakkizinchisi: aynan shu namozni ado etish niyati."
                ),
                (
                    "Shurutni arkon va vojiblar bilan aralashtirmang. Arkonlar namoz ichidagi farz harakat va so'zlar: "
                    "takbir, qiyom, qiroat, ruku, sajda va boshqalar (9-modul). Vojiblar ham ichki; "
                    "qoldirilsa, namoz maxsus usul bilan tuzatiladi. Shurut tashqi tayyorgarlikka tegishli: "
                    "vudusiz yoki vaqtdan tashqarida boshlash namozni butunlay batil qiladi; sajda sahv buni tuzatmaydi."
                ),
                (
                    "Barcha shartlarning asosi tahoratdir. U holda Allohga belgilangan ibodat orqali yaqinlashish mumkin emas. "
                    "Qur'on tozalashni namoz bilan bog'laydi. Shuning uchun modul shurut xaritasi bilan boshlanadi, "
                    "keyin vaqt, tana, kiyim, joy tozaligi, avrat, qibla va niyat alohida o'rganiladi. "
                    "Bu tartib yangi o'quvchining poydevorni o'tkazib yuborishini oldini oladi."
                ),
                (
                    "Vaqt kirishidan oldin o'qilgan namoz o'sha farzni bajarmaydi. Vaqt o'tsa, qazo kerak, "
                    "lekin o'z vaqtida o'qishning to'liq ajri berilmaydi. Bu «vaqt» shartining ruhiy intizom bilan bog'liqligini ko'rsatadi: "
                    "namoz qulay paytda emas, Alloh belgilagan paytda. Masjid jadvali yoki ishonchli ilova boshlovchilarga yordam beradi."
                ),
                (
                    "Niyat ro'yxatda oxirgi, lekin ahamiyat jihatidan birinchi: qalbdagi niyatsiz tashqi amallar ibodat bo'lmaydi. "
                    "Odam bir xil holatda turib bir xil so'zlarni aytishi mumkin, lekin aynan shu namoz niyati bo'lmasa — bu salat emas. "
                    "Niyat tana, til va ongni birlashtiradi. 15-dars chuqurroq; "
                    "bu yerda niyat majburiy shart, shunchaki tilak emasligini yodda tuting."
                ),
                (
                    "Yangi musulmon uchun oddiy ro'yxat foydali: namozdan oldin o'zingizdan so'rang — tana va kiyim toza, "
                    "joy toza, vudu bormi, avrat yopiqmi, vaqt kirdimi, yo'nalish to'g'rimi, niyat bormi? "
                    "Javob «yo'q» bo'lsa, avval tuzating, keyin boshlang. Bu odat tez shakllanadi."
                ),
                (
                    "Bu dars keng tarqalgan hanafiy o'rinlar (jumladan «Tahorat va namoz» darsligi) bo'yicha qoralamadir. "
                    "U ustoz o'rnini bosmaydi va to'liq emas. Boshqa mazhablar shurut ro'yxatini umumiy qabul qiladi, "
                    "lekin tafsilotlar farq qilishi mumkin — mahalliy ulamolar bilan maslahatlashing."
                ),
            ],
            "quranEvidence": "Ey iymon keltirganlar! Namozga turganingizda yuzlaringizni yuving… (al-Moida, 5:6).",
            "hadithEvidence": {
                "text": "Sahih al-Buxoriyda: «Amallar faqat niyatlarga ko'ra» degan hadis keltiriladi. Aniq matn va darajasini ulamolar bilan tekshiring.",
                "sourceVerificationRequired": True,
            },
            "fiqhHanafi": "Hanafiy mazhabda sakkiz shurutsiz namoz batil. Shart yetishmovchiligi sajda sahv bilan tuzatilmaydi.",
            "practice": "Sakkiz shurutni yoddan yozing va qaysilarini tushunayotganingizni belgilang.",
            "importantNote": "Diniy tekshiruv uchun qoralama. Shurutni namoz arkonlari bilan aralashtirmang.",
            "commonMistake": "Shartlarni tekshirmasdan boshlash va keyin sajda sahv bilan «tuzataman» degan umid.",
            "remember": "Sakkiz shurut: tana, kiyim, joy tozaligi, vudu, avrat, vaqt, qibla, niyat.",
            "assignment": {"text": "Shaxsiy sakkiz bandli ro'yxat tuzing va namozga tayyorlanadigan joyga osib qo'ying."},
            "reviewQuestions": [
                {"id": "validity_conditions_rq1", "type": "single", "question": "Bu darsda nechta tashqi shurut sanaladi?", "options": ["8", "5", "12"], "answer": "8"},
                {"id": "validity_conditions_rq2", "type": "true_false", "question": "Shurut namoz oldi va davomidagi tayyorgarlikka tegishli, rakat ichidagi harakatlarga emas.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
                {"id": "validity_conditions_rq3", "type": "multiple", "question": "Ro'yxatdan shurutni tanlang", "options": ["Vudu", "Ruku", "Qibla", "Salovat"], "answers": ["Vudu", "Qibla"]},
            ],
            "summary": "Amal qiladigan namoz sakkiz tashqi shurutni talab qiladi: tana, kiyim, joy tozaligi, vudu, avrat, vaqt, qibla va niyat. Shurut namoz ichidagi arkonlardan farq qiladi. Tahorat tayyorgarlikning asosi.",
        },
    ),
    "prayer_times": _lesson(
        ru={
            "lessonObjective": "Понять, когда начинается и заканчивается время каждого из пяти ежедневных намазов.",
            "introduction": (
                "Пять намазов распределены по суткам не случайно — у каждого есть своё время. "
                "Совершение до наступления времени не засчитывается как выполненный фард. "
                "В этом уроке вы узнаете общие границы времён по ханафитскому фикху; точные минуты даёт расписание или приложение."
            ),
            "mainText": [
                (
                    "Фаджр (утренний намаз) начинается с истинной зари на востоке — когда белая полоска рассвета отделяется от ночной тьмы. "
                    "Время фаджра длится до восхода солнца. Это короткий промежуток, поэтому многие ставят будильник. "
                    "Если человек затянул фаджр и солнце уже взошло, по ханафитскому мазхабу такой намаз портится — "
                    "его нужно повторить после восхода в разрешённое время (каза). Не откладывайте утреннюю молитву без веской причины."
                ),
                (
                    "Зухр начинается, когда солнце отклонилось от зенита и появилась тень предмета, кроме его собственной тени в полдень. "
                    "По основному ханафитскому мнению зухр длится до тех пор, пока тень предмета не станет вдвое длиннее самого предмета. "
                    "Существует и другое мнение — до однократной длины тени; в курсе мы придерживаемся первого, "
                    "но знайте, что в вопросах границ времени учёные иногда различаются. Для практики безопаснее ориентироваться на мечетное расписание."
                ),
                (
                    "Аср начинается после окончания зухра и длится до захода солнца. Магриб — сразу после захода, "
                    "когда диск солнца скрылся за горизонтом, и продолжается до исчезновения красноватой зари на западе. "
                    "Иша начинается после исчезновения этой зари и длится до истинного фаджра следующего дня. "
                    "Так сутки замыкаются кругом поклонения: от рассвета до рассвета пять времён охватывают жизнь мусульманина."
                ),
                (
                    "Коран говорит, что намаз предписан верующим в определённое время. Это не просто рекомендация — "
                    "время является одним из шарут действительности. Человек, который регулярно читает зухр в «своё» время после полудня, "
                    "тренирует послушание не только в духе, но и в распорядке дня. Намаз становится якорем между работой, учёбой и семьёй."
                ),
                (
                    "Если фард пропущен по уважительной или неуважительной причине, его восполняют — совершают каза. "
                    "Каза возможна в другое разрешённое время, но полного вознаграждения за своевременное совершение уже не будет. "
                    "Поэтому лучше планировать день вокруг времён намаза, а не втискивать молитву в остатки ночи без нужды. "
                    "Постепенное привыкание к расписанию — один из главных результатов этого модуля."
                ),
                (
                    "Начинающим не обязательно самостоятельно вычислять тень и зарю с первого дня. "
                    "Достаточно открыть надёжное расписание для своего города, понимая смысл каждого намаза. "
                    "Со временем полезно узнать, что фаджр — это рассвет, а не «за час до работы», "
                    "и что магриб наступает сразу после заката, а не когда стемнело полностью. "
                    "Такое понимание защищает от ошибок, если приложение недоступно."
                ),
                (
                    "В некоторых регионах летом ночь короткая, а зима наоборот растягивает ишу. "
                    "Шариат учитывает реальность смены сезонов — важно не сравнивать себя с мусульманами в других широтах, "
                    "а следовать времени своего места. Путешествие меняет расчёт — об этом в модуле 13; "
                    "пока достаточно знать, что дома вы привязаны к местному календарю намаза."
                ),
                (
                    "Запомните простую связку: каждый из пяти намазов имеет вход и выход во времени. "
                    "Чтение до входа — не фард этого намаза. Пропуск — каза. "
                    "Следующий урок расскажет о временах, когда дополнительные молитвы нежелательны или запрещены — не путайте это с границами фардов."
                ),
            ],
            "quranEvidence": "Поистине, намаз предписан верующим в определённое время (ан-Ниса, 4:103).",
            "fiqhHanafi": "По ханафитскому мазхабу зухр заканчивается, когда тень достигает двойной длины предмета; фаджр — до восхода солнца.",
            "practice": "Откройте расписание намаза на сегодня и подпишите у каждого намаза, когда он начинается и заканчивается.",
            "importantNote": "Черновик. Границы времени уточняйте у местных учёных и проверенного расписания.",
            "commonMistake": "Читать зухр в 11:00 «потому что обед» или магриб только когда небо полностью тёмное.",
            "remember": "У каждого фарда есть своё время; до его наступления намаз не засчитывается.",
            "assignment": {"text": "В течение недели записывайте, в какое время вы читали каждый намаз, и сравните с расписанием."},
            "reviewQuestions": [
                {"id": "prayer_times_rq1", "type": "single", "question": "Фаджр длится до…", "options": ["восхода солнца", "полудня", "захода солнца"], "answer": "восхода солнца"},
                {"id": "prayer_times_rq2", "type": "true_false", "question": "Намаз до наступления времени засчитывается как фард этого намаза.", "options": ["Верно", "Неверно"], "answer": "Неверно"},
                {"id": "prayer_times_rq3", "type": "single", "question": "Пропущенный фард восполняют через", "options": ["каза", "саджда саhв", "нафль"], "answer": "каза"},
            ],
            "summary": "Пять намазов имеют установленные начала и концы. Фаджр — от рассвета до восхода; зухр — после полудня; аср — до заката; магриб — после заката; иша — до следующего фаджра. Время — шарут; пропуск требует каза.",
        },
        en={
            "lessonObjective": "Understand when each of the five daily prayers begins and ends.",
            "introduction": "Each of the five prayers has its appointed time. Performing before that time does not count as fulfilling that fard. This lesson covers general Hanafi boundaries; exact minutes come from a reliable timetable or app.",
            "mainText": [
                "Fajr begins at true dawn in the east and lasts until sunrise. It is a short window, so many set an alarm. If Fajr is delayed until the sun has risen, Hanafi fiqh holds that the prayer is spoiled and must be made up (qada) later. Do not postpone the morning prayer without real need.",
                "Dhuhr begins when the sun passes the zenith and a shadow appears besides the object's noon shadow. The main Hanafi view ends Dhuhr when the shadow equals twice the object's length. Another view ends it at one length; scholars differ on fine boundaries. For practice, a trusted mosque timetable is safest.",
                "Asr begins after Dhuhr ends and lasts until sunset. Maghrib starts at sunset when the sun's disk is gone and continues until the red twilight on the western horizon disappears. Isha begins after that twilight fades and lasts until true dawn of the next day. Thus the day of worship runs from dawn to dawn.",
                "The Qur'an states that prayer is prescribed at fixed times. Time is a shurut of validity, not mere advice. Praying Dhuhr in its proper afternoon slot trains obedience in daily rhythm. Salah becomes an anchor between work, study, and family.",
                "A missed fard is made up as qada in another permitted time, but the full reward of praying on time is lost. Plan the day around prayer times rather than squeezing Salah into late night without need. Growing used to the schedule is a key outcome of this module.",
                "Beginners need not calculate shadows and dawn alone from day one. Opening a reliable local timetable while understanding each prayer's meaning is enough. Learn that Fajr is dawn, not 'an hour before work', and Maghrib follows sunset, not full darkness. That protects you if an app fails.",
                "In some regions summer nights are short and winter stretches Isha. Follow the time of your location, not another latitude. Travel changes calculation (module 13); for now know that at home you follow the local prayer calendar.",
                "Each fard has an entry and exit in time. Prayer before entry does not count as that fard. A miss requires qada. The next lesson covers when voluntary prayers are discouraged — do not confuse that with fard boundaries.",
            ],
            "quranEvidence": "Prayer is prescribed for the believers at fixed times (an-Nisa, 4:103).",
            "fiqhHanafi": "In Hanafi fiqh Dhuhr ends when shadow reaches twice the object's length; Fajr ends at sunrise.",
            "practice": "Open today's prayer timetable and note when each prayer starts and ends.",
            "importantNote": "Draft. Confirm time boundaries with local scholars and verified timetables.",
            "commonMistake": "Praying Dhuhr at 11 a.m. 'for lunch' or Maghrib only when the sky is fully dark.",
            "remember": "Each fard has its time; before it begins the prayer does not count.",
            "assignment": {"text": "For one week record when you prayed each Salah and compare with the timetable."},
            "reviewQuestions": [
                {"id": "prayer_times_rq1", "type": "single", "question": "Fajr lasts until…", "options": ["sunrise", "noon", "sunset"], "answer": "sunrise"},
                {"id": "prayer_times_rq2", "type": "true_false", "question": "Salah before its time counts as that fard.", "options": ["True", "False"], "answer": "False"},
                {"id": "prayer_times_rq3", "type": "single", "question": "A missed fard is made up by", "options": ["qada", "sajdah sahw", "nafl"], "answer": "qada"},
            ],
            "summary": "Five prayers have fixed starts and ends. Fajr from dawn to sunrise; Dhuhr after noon; Asr until sunset; Maghrib after sunset; Isha until next Fajr. Time is a shurut; misses require qada.",
        },
        tg={
            "lessonObjective": "Фаҳмидани оғоз ва анҷоми вақти панҷ намози ҳаррӯза.",
            "introduction": "Панҷ намоз вақти муайян доранд. Ада кардан пеш аз вақт ҳамчун фарзи ҳамон намоз ҳисоб намешавад. Ин дарс ҳудуди умумии ҳанафиро медиҳад; дақиқаҳо аз ҷадвал ё барнома.",
            "mainText": [
                "Фаҷр аз субҳи садиқи ҳақиқӣ оғоз мешавад ва то тулӯи офтоб давом дорад. Ин фосила кӯтоҳ аст. Агар то тулӯи офтоб гузаронда шавад, ба мазҳаби ҳанафӣ намоз ботил мешавад ва қазо лозим аст.",
                "Зуҳр вақте оғоз мешавад, ки офтоб аз зенит канор шуд ва соя пайдо шуд. Ба назари асосии ҳанафӣ то соя ду баробари дарозии ашё нашавад давом дорад. Назари дигар то як баробар аст. Барои амал ҷадвали масҷид бехатар аст.",
                "Аср пас аз анҷоми зуҳр то ғуруби офтоб. Мағриб баъд аз ғуруб то нест шудани шафақи сурх. Ишо пас аз он то субҳи садики навбатӣ. Рӯз аз субҳ то субҳ бо панҷ вақт пӯшида мешавад.",
                "Қуръон намозро дар вақти муайян фарз кардааст. Вақт яке аз шартҳои эътибор аст. Зуҳр дар вақти худ интизомро тарбия мекунад.",
                "Фарзи гузашта бо қазо ҷуброн мешавад, аммо аҷри пурраи вақти худ нест. Рӯзро ба гирдоби вақти намоз нақшабандӣ кунед.",
                "Оғозкунандагон аз рӯзи аввал соя ва субҳро ҳисоб кардан шарт нест. Ҷадвали боэътимод кофӣ аст, аммо маънои ҳар вақтро фаҳмед.",
                "Фаслҳо вақтро тағйир медиҳанд. Ба вақти маҳаллии худ пайравӣ кунед, на минтақаи дигар. Сафар ҳисобро иваз мекунад (модули 13).",
                "Ҳар фарз вуруд ва хуруҷи вақт дорад. Пеш аз вуруд — фарз нест. Гузашта — қазо. Дарси навбатӣ вақтҳои манъи нафлро мефармояд.",
            ],
            "quranEvidence": "Намоз барои мӯъминон дар вақти муайян фарз аст (ан-Нисо, 4:103).",
            "fiqhHanafi": "Ба ҳанафӣ зуҳр то сояи ду баробар; фаҷр то тулӯи офтоб.",
            "practice": "Ҷадвали имрӯзро кушоед ва оғоз ва анҷоми ҳар намозро қайд кунед.",
            "importantNote": "Қоралама. Ҳудудро бо уламо ва ҷадвали санҷидашуда тасдиқ кунед.",
            "commonMistake": "Зуҳр дар 11 пеш аз «наҳор» ё мағриб танҳо вақти торикӣ.",
            "remember": "Ҳар фарз вақти худро дорад; пеш аз он намоз ҳисоб намешавад.",
            "assignment": {"text": "Як ҳафта вақти адои ҳар намозро сабт кунед ва бо ҷадвал мувофиқат диҳед."},
            "reviewQuestions": [
                {"id": "prayer_times_rq1", "type": "single", "question": "Фаҷр то…", "options": ["тулӯи офтоб", "нимрӯз", "ғуруб"], "answer": "тулӯи офтоб"},
                {"id": "prayer_times_rq2", "type": "true_false", "question": "Намоз пеш аз вақт ҳамчун фарз ҳисоб мешавад.", "options": ["Дуруст", "Нодуруст"], "answer": "Нодуруст"},
                {"id": "prayer_times_rq3", "type": "single", "question": "Фарзи гузашта бо… ҷуброн мешавад", "options": ["қазо", "саждаи саҳв", "нафл"], "answer": "қазо"},
            ],
            "summary": "Панҷ намоз оғоз ва анҷоми муайян доранд. Вақт шарти эътибор аст; гузашта бо қазо ҷуброн мешавад.",
        },
        uz={
            "lessonObjective": "Besh kunlik namozlarning boshlanish va tugash vaqtini tushunish.",
            "introduction": "Har besh namozning o'z vaqti bor. Vaqt kirishidan oldin o'qilgan namoz o'sha farz hisoblanmaydi. Bu dars hanafiy chegaralarni beradi; aniq daqiqalar jadval yoki ilovadan olinadi.",
            "mainText": [
                "Fajr haqiqiy tong otganda boshlanadi va quyosh chiqishigacha davom etadi. Bu qisqa vaqt. Agar quyosh chiqishigacha cho'zilsa, hanafiy mazhabda namoz buziladi va qazo kerak.",
                "Zuhr quyosh zenitdan o'tgach, soya paydo bo'lganda boshlanadi. Asosiy hanafiy qarashda soya narsa uzunligining ikki barobariga yetguncha davom etadi. Boshqa qarash bir barobargacha. Amalda masjid jadvali xavfsizroq.",
                "Asr zuhr tugagach quyosh botishigacha. Magrib quyosh botgach g'arbiy qizil shafaq yo'qolguncha. Isha shundan keyin keyingi tonggacha. Kun tongdan tonggacha beshta vaqt bilan qoplanadi.",
                "Qur'on namozni belgilangan vaqtda farz qilgan. Vaqt amal qilish shartlaridan biridir. O'z vaqtida zuhr o'qish kun tartibini tarbiyalaydi.",
                "Qoldirilgan farz qazo bilan to'lanadi, lekin o'z vaqtidagi to'liq ajr yo'q. Kunni namoz vaqtlari atrofida rejalashtiring.",
                "Boshlovchilar birinchi kundan soya va tongni o'zlari hisoblashi shart emas. Ishonchli jadval yetarli, lekin har vaqt ma'nosini tushuning.",
                "Fasllar vaqtni o'zgartiradi. O'z joyingiz vaqtiga amal qiling. Safar hisobni o'zgartiradi (13-modul).",
                "Har farzning vaqtga kirishi va chiqishi bor. Oldin o'qilgan — farz emas. Qoldirilgan — qazo. Keyingi dars nafl taqiqlangan vaqtlarni o'rgatadi.",
            ],
            "quranEvidence": "Albatta, namoz mo'minlarga ma'lum vaqtda farz qilingan (an-Niso, 4:103).",
            "fiqhHanafi": "Hanafiyda zuhr soya ikki barobar bo'lguncha; fajr quyosh chiqishigacha.",
            "practice": "Bugungi namoz jadvalini oching va har namozning boshlanishi va tugashini yozing.",
            "importantNote": "Qoralama. Chegaralarni mahalliy ulamolar va tekshirilgan jadval bilan aniqlang.",
            "commonMistake": "Zuhrni tushlik uchun 11 da yoki magribni to'liq qorong'ulikda o'qish.",
            "remember": "Har farzning o'z vaqti bor; undan oldin namoz hisoblanmaydi.",
            "assignment": {"text": "Bir hafta har namozni qachon o'qiganingizni yozib, jadval bilan solishtiring."},
            "reviewQuestions": [
                {"id": "prayer_times_rq1", "type": "single", "question": "Fajr quyosh … gacha", "options": ["chiqishigacha", "tushgacha", "botishigacha"], "answer": "chiqishigacha"},
                {"id": "prayer_times_rq2", "type": "true_false", "question": "Vaqtidan oldin o'qilgan namoz o'sha farz hisoblanadi.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "Noto'g'ri"},
                {"id": "prayer_times_rq3", "type": "single", "question": "Qoldirilgan farz … bilan to'lanadi", "options": ["qazo", "sajda sahv", "nafl"], "answer": "qazo"},
            ],
            "summary": "Beshta namozning belgilangan boshi va oxiri bor. Vaqt shartdir; qoldirilgan farz qazo bilan to'lanadi.",
        },
    ),
    "forbidden_times": _lesson(
        ru={
            "lessonObjective": "Узнать, когда нельзя совершать дополнительные (нафль) намазы и чем это отличается от фарда.",
            "introduction": (
                "Есть периоды суток, когда шариат ограничивает добровольные молитвы. "
                "Это не значит, что намаз «запрещён» вообще — речь прежде всего о нафле. "
                "Фард и каза имеют свои правила. Урок помогает не путать запретные времена с границами пяти обязательных намазов."
            ),
            "mainText": [
                (
                    "После наступления времени фаджра до полного восхода солнца нельзя совершать нафльные намазы. "
                    "Если человек читал фаджр и во время молитвы взошло солнце, по ханафитскому мазхабу этот намаз портится — "
                    "нужно повторить после восхода. После восхода ещё около получаса также нежелательно читать нафль, "
                    "кроме особых случаев, о которых говорят учёные. Эти правила защищают особый статус утреннего поклонения."
                ),
                (
                    "Когда солнце в зените — в самый полдень — нафль не читают. Аналогично примерно за полчаса до захода, "
                    "когда солнце краснеет, нафль не совершают, кроме асра этого дня (и каза вчерашнего асра, если не был прочитан). "
                    "После асра до захода солнца нафль также не читают. Хадисы предупреждают о намазе при восходе, зените и заходе — "
                    "это время уважения к знакам Аллаха в небе."
                ),
                (
                    "Во время хутбы пятничной намаза, когда имам на минбаре, прихожане не должны заниматься посторонними молитвами. "
                    "Во время икамата — призыва к установленному намазу — тоже не начинают нафль, кроме сунны фаджра, "
                    "если ещё осталось время. Перед и после праздничного намаза в мечети нафль не читают в обычном порядке. "
                    "Эти ситуации показывают, что коллективный порядок иногда ограничивает личную добровольную молитву."
                ),
                (
                    "Важно: запретные времена в основном касаются нафля и добровольных молитв. "
                    "Пропущенный фард (каза) совершают, когда есть возможность, даже если это попадает в период, "
                    "где нафль нежелателен — по общим правилам фикха. Не откладывайте казу годами из-за страха «не того времени». "
                    "Сомневаетесь — спросите учёного с конкретной ситуацией."
                ),
                (
                    "Саджда тилява — земной поклон при чтении аята саджды в Коране — разрешена даже в периоды, "
                    "когда нафль ограничен. Джаназа-намаз при подготовленном теле тоже может совершаться. "
                    "Такие исключения немногочисленны; начинающему достаточно помнить: «дополнительный намаз — не всегда и не везде»."
                ),
                (
                    "Если до конца времени фарда осталось очень мало минут и вы не успеете завершить молитву, "
                    "лучше подождать следующего намаза или намеренно читать казу позже, чем начинать в спешке. "
                    "Сильный позыв к естественной нужде (туалет) тоже откладывает начало — сначала освободитесь, потом молитесь спокойно."
                ),
                (
                    "В пути нафильный намаз в транспорте по ханафитскому мазхабу можно читать в любом направлении; "
                    "фард в дороге — только при необходимости, стараясь определить киблу. Это связывает урок с темой направления. "
                    "Дома же придерживайтесь обычных правил времени."
                ),
                (
                    "Практический вывод: когда хотите прочитать дополнительную молитву, спросите — не после фаджра ли, не после асра ли, "
                    "не полдень ли, не перед закатом ли? Если сомневаетесь, лучше выбрать другое время или ограничиться зикром. "
                    "Так вы уважаете сунну и избегаете спорных моментов на раннем этапе обучения."
                ),
            ],
            "hadithEvidence": {
                "text": "В «Сахих аль-Бухари» и «Сахих Муслим» передаётся запрет намаза после утреннего фаджра до восхода и после асра до захода. Точные формулировки требуют проверки.",
                "sourceVerificationRequired": True,
            },
            "fiqhHanafi": "По ханафитскому мазхабу ограничения в первую очередь касаются нафля; каза фарда имеет особые дозволения.",
            "practice": "Составьте список из пяти ситуаций, когда вы бы хотели нафль, и проверьте, не попадают ли они в запретное время.",
            "importantNote": "Черновик. Не распространяйте запрет нафля на казу без консультации.",
            "commonMistake": "Думать, что «нельзя молиться» после асра вообще, включая пропущенный фард.",
            "remember": "Запретные времена в основном для нафля; фард и каза — отдельные правила.",
            "assignment": {"text": "В течение дня отметьте один период, когда нафль не читают, и кратко объясните почему."},
            "reviewQuestions": [
                {"id": "forbidden_times_rq1", "type": "true_false", "question": "После асра до захода нафль не читают по этому уроку.", "options": ["Верно", "Неверно"], "answer": "Верно"},
                {"id": "forbidden_times_rq2", "type": "single", "question": "Каза пропущенного фарда…", "options": ["имеет особые правила, не как нафль", "всегда запрещена", "равна витру"], "answer": "имеет особые правила, не как нафль"},
            ],
            "summary": "Нафль ограничен после фаджра до восхода, в зенит, перед закатом, после асра и в некоторых ситуациях джамаата. Фард и каза не смешивают с этими запретами без знания. Исключения немногочисленны.",
        },
        en={
            "lessonObjective": "Learn when voluntary (nafl) prayers should not be performed and how this differs from fard.",
            "introduction": "There are parts of the day when the Shari'ah limits voluntary prayer. This mainly concerns nafl, not fard and qada. This lesson helps distinguish forbidden times from the boundaries of the five obligatory prayers.",
            "mainText": [
                "From the start of Fajr time until sunrise nafl is not performed. If someone prays Fajr and the sun rises during it, Hanafi fiqh holds the prayer spoiled and it must be repeated after sunrise. Roughly half an hour after sunrise nafl is also discouraged except in cases scholars mention.",
                "When the sun is at zenith nafl is not read. About half an hour before sunset, when the sun turns red, nafl is avoided except the day's Asr (and qada of yesterday's Asr if missed). After Asr until sunset nafl is not read. Hadiths warn against prayer at sunrise, zenith, and sunset.",
                "During the Friday khutbah when the imam is on the minbar, the congregation should not engage in separate nafl. During iqamah nafl is not started except the Fajr sunnah if time remains. Before and after Eid prayer in the mosque nafl follows special rules. Collective order sometimes limits personal voluntary prayer.",
                "Forbidden times mainly target nafl. Missed fard (qada) should be performed when possible even if it falls in a period where nafl is disliked — according to general fiqh rules. Do not delay qada for years fearing 'wrong time'. Ask a scholar with your case.",
                "Sajdah tilawah when reciting a prostration verse is allowed even when nafl is restricted. Funeral prayer with the body present may also be performed. Exceptions are few; beginners remember: extra prayer is not always and everywhere.",
                "If very little time remains in a fard window and you cannot finish, it may be better to wait or perform qada later than to rush. A strong call of nature also delays start — relieve yourself first, then pray calmly.",
                "While traveling, nafl in transport may be read in any direction in Hanafi teaching; fard on the road only when necessary while trying to find qiblah. At home follow normal time rules.",
                "Practical tip: before nafl ask — is it after Fajr, after Asr, noon, or before sunset? If unsure, choose another time or limit yourself to dhikr. That respects the Sunnah and avoids disputes early on.",
            ],
            "hadithEvidence": {"text": "Sahih al-Bukhari and Sahih Muslim report prohibition of prayer after Fajr until sunrise and after Asr until sunset. Exact wording needs verification.", "sourceVerificationRequired": True},
            "fiqhHanafi": "In Hanafi fiqh restrictions mainly concern nafl; qada of fard has special allowances.",
            "practice": "List five situations where you might pray nafl and check if they fall in forbidden times.",
            "importantNote": "Draft. Do not extend nafl prohibitions to qada without consultation.",
            "commonMistake": "Thinking all prayer is forbidden after Asr, including missed fard.",
            "remember": "Forbidden times mainly affect nafl; fard and qada follow separate rules.",
            "assignment": {"text": "Note one period today when nafl is not read and briefly explain why."},
            "reviewQuestions": [
                {"id": "forbidden_times_rq1", "type": "true_false", "question": "After Asr until sunset nafl is not read in this lesson.", "options": ["True", "False"], "answer": "True"},
                {"id": "forbidden_times_rq2", "type": "single", "question": "Qada of missed fard…", "options": ["has special rules unlike nafl", "is always forbidden", "equals witr"], "answer": "has special rules unlike nafl"},
            ],
            "summary": "Nafl is limited after Fajr until sunrise, at zenith, before sunset, after Asr, and in some jama'ah situations. Do not mix fard/qada with these limits without knowledge.",
        },
        tg={
            "lessonObjective": "Донистани вақтҳое, ки нафл намехонанд, ва фарқ аз фарз.",
            "introduction": "Қисмҳои рӯз вуҷуд доранд, ки шариат намози ихтиёрӣ (нафл)-ро маҳдуд мекунад. Ин асосан ба нафл тааллуқ дорад, на ба фарз ва қазо.",
            "mainText": [
                "Аз вақти фаҷр то тулӯи офтоб нафл намешавад. Агар дар фаҷр офтоб барояд, ба ҳанафӣ намоз ботил мешавад. Пас аз тулӯ тақрибан ним соат низ нафл макруҳ аст.",
                "Дар зенит ва тақрибан ним соат пеш аз ғуруб нафл намешавад, магар асри ҳамон рӯз. Пас аз аср то ғуруб низ нафл нест.",
                "Дар вақти хутбаи ҷумъа ва иқомат нафл оғоз намешавад, магар суннати фаҷр агар вақт бошад. Пеш ва паси намози ид дар масҷид қоидаҳои махсус ҳаст.",
                "Маҳдудиятҳо асосан барои нафл аст. Қазои фарзи гузашта бо қоидаҳои алоҳида адо мешавад. Қазоро солҳо ба таъхир наандозед.",
                "Саждаи тиловат ва намози ҷаноза истисноҳои маълум доранд. Истисноҳо каманд.",
                "Агар вақти фарз хеле кам монда бошад, шитоб кардан хуб нест. Пеш аз намоз бояд аз ҳоҷати табиӣ озод шуд.",
                "Дар сафар нафл дар нақлиёт дар ҳар самт мумкин аст; фарз танҳо дар зарурат. Дар хона қоидаҳои маъмул.",
                "Пеш аз нафл бипурсед: оё пас аз фаҷр, аср, зенит ё пеш аз ғуруб нест? Шубҳа бошад — вақти дигар ё зикр интихоб кунед.",
            ],
            "hadithEvidence": {"text": "Дар Бухорӣ ва Муслим манъи намоз пас аз фаҷр то тулӯ ва пас аз аср то ғуруб омадааст. Матнро санҷед.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Ба ҳанафӣ маҳдудиятҳо барои нафл аст; қазо қоидаи ҷудо дорад.",
            "practice": "Панҷ ҳолати эҳтимолии нафлро нависед ва санҷед, оё дар вақти манъ нест.",
            "importantNote": "Қоралама. Манъи нафлро ба қазо татбиқ накунед бе машварат.",
            "commonMistake": "Пеш аз ғуруб ҳама намоз манъ аст, аз ҷумла қазо — ин нодуруст.",
            "remember": "Вақти манъ асосан барои нафл; фарз ва қазо ҷудоанд.",
            "assignment": {"text": "Як давраи рӯзро, ки нафл намешавад, қайд кунед ва сабабашро гӯед."},
            "reviewQuestions": [
                {"id": "forbidden_times_rq1", "type": "true_false", "question": "Пас аз аср то ғуруб нафл намешавад.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
                {"id": "forbidden_times_rq2", "type": "single", "question": "Қазои фарз…", "options": ["қоидаи алоҳида дорад", "ҳамеша манъ", "монанди витр"], "answer": "қоидаи алоҳида дорад"},
            ],
            "summary": "Нафл пас аз фаҷр, дар зенит, пеш аз ғуруб, пас аз аср ва дар баъзе ҳолатҳои ҷамоат маҳдуд аст. Фарз ва қазоро бо ин оштихоб накунед.",
        },
        uz={
            "lessonObjective": "Nafl qachon o'qilmasligini va farzdan farqini bilish.",
            "introduction": "Kunning ba'zi qismlarida ixtiyoriy (nafl) namoz cheklanadi. Bu asosan naflga tegishli, farz va qazoga emas.",
            "mainText": [
                "Fajr vaqtidan quyosh chiqishigacha nafl o'qilmaydi. Fajrda quyosh chiqsa, hanafiyda namoz buziladi. Chiqishdan keyin taxminan yarim soat ham nafl makruh.",
                "Zenitda va quyosh botishidan oldin yarim soat atrofida nafl o'qilmaydi, o'sha kunning asri bundan mustasno. Asrdan botishgacha ham nafl yo'q.",
                "Juma xutbasi va iqomatda nafl boshlanmaydi, fajr sunnasi vaqti qolgan bo'lsa mustasno. Bayram namozidan oldin va keyin maxsus qoidalar bor.",
                "Cheklovlar asosan nafl uchun. Qoldirilgan farz qazosi alohida qoidalar bilan ado etiladi. Qazoni yillar bilan kechiktirmang.",
                "Tilovat sajdası va janoza namozi istisnolardan. Istisnolar kam.",
                "Farz vaqti juda qisqa qolgan bo'lsa, shoshilish yaxshi emas. Tabiy ehtiyojdan oldin hal qiling.",
                "Safarda nafl transportda har yo'nalishda mumkin; farz faqat zaruratda. Uyda oddiy qoidalar.",
                "Nafl oldin so'rang: fajrdan keyinmi, asrdan keyinmi, zenitmi? Shubha bo'lsa boshqa vaqt yoki zikr tanlang.",
            ],
            "hadithEvidence": {"text": "Buxoriy va Muslimda fajrdan chiqishgacha va asrdan botishgacha namoz taqiqligi keltirilgan. Matnni tekshiring.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Hanafiyda cheklovlar asosan nafl uchun; qazo alohida qoida.",
            "practice": "Besh ta nafl vaziyatini yozing va taqiqlangan vaqtga tushmasligini tekshiring.",
            "importantNote": "Qoralama. Nafl taqiqini qazoga kengaytirmang.",
            "commonMistake": "Botishdan oldin hamma namoz taqiqlangan deb o'ylash, qazo ham.",
            "remember": "Taqiqlangan vaqtlar asosan nafl uchun; farz va qazo alohida.",
            "assignment": {"text": "Bugun nafl o'qilmaydigan bir vaqtni belgilang va sababini yozing."},
            "reviewQuestions": [
                {"id": "forbidden_times_rq1", "type": "true_false", "question": "Asrdan botishgacha nafl o'qilmaydi.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
                {"id": "forbidden_times_rq2", "type": "single", "question": "Farz qazosi…", "options": ["nafl kabi emas, alohida qoida", "har doim taqiqlangan", "vitrgacha"], "answer": "nafl kabi emas, alohida qoida"},
            ],
            "summary": "Nafl fajrdan keyin, zenitda, botish oldida, asrdan keyin va ba'zi jamoat holatlarida cheklanadi. Farz va qazoni aralashtirmang.",
        },
    ),
    "body_purity": _lesson(
        ru={
            "lessonObjective": "Понять, что тело должно быть ритуально чистым для намаза: вуду, гусль и общие правила.",
            "introduction": (
                "Чистота тела — первый и один из главных шарут намаза. "
                "Речь идёт о тахарате: малом омовении (вуду) и при необходимости о полном (гусль). "
                "Подробная практика вуду — в модуле 3, гусля — в модуле 4; здесь — обзор для подготовки."
            ),
            "mainText": [
                (
                    "Тахарат в широком смысле — ритуальная чистота, позволяющая приступить к намазу. "
                    "Для обычного дня чаще всего достаточно вуду: омовение лица, рук, протирание головы и мытьё ног. "
                    "Вуду обязателен (фард) перед каждым фард-намазом, если нет большого осквернения. "
                    "Без вуду намаз недействителен — это четвёртый из восьми шарут."
                ),
                (
                    "Гусль — полное омовение всего тела — требуется при большом осквернении (джанаба), "
                    "после менструации и послеродового кровотечения, а также в других случаях, "
                    "которые подробно разбираются позже. Если гусль обязателен, одного вуду недостаточно: "
                    "сначала гусль, затем при необходимости вуду перед намазом по правилам мазхаба."
                ),
                (
                    "Вуду портится при выходе мочи, кала, газов; при обильной крови или гною; "
                    "при рвоте, заполнившей рот; при потере сознания или сильном опьянении; "
                    "при сне лёжа или с опорой. Смех в намазе громко настолько, что слышат рядом, "
                    "по ханафитскому мнению портит и намаз, и вуду. Эти перечни выучите детально в модуле 3."
                ),
                (
                    "Не всё нарушает вуду: лёгкое прикосновение к супруге без желания, улыбка в намазе, "
                    "прикосновение к своему аурату по ханафитской позиции в этом курсе не портит вуду. "
                    "Спорные случаи — к местному учёному; здесь важно знать, что вуду — не «на весь день любой ценой», "
                    "а состояние, которое нужно проверять перед намазом."
                ),
                (
                    "Перед вуду желательно устранить физическую нечистоту с тела — хадис, "
                    "если она есть. Истинджа (омовение после мочеиспускания) — часть гигиены мусульманина; "
                    "книга упоминает его кратко. Мази (предэякулят) считается нечистым и требует очищения; "
                    "он портит вуду, но не обязывает гусль. Сперма требует гусля — об этом в модуле 4."
                ),
                (
                    "При хроническом недержании (маъзур) человеку даётся облегчение: одно вуду на время каждого намаза "
                    "при смене или стирке испачканной одежды. Это напоминание, что шариат учитывает болезнь. "
                    "Если воды нет или её использование вредно, применяют тайаммум — замену омовения чистой землёй; "
                    "детали в модуле 4."
                ),
                (
                    "Коран связывает очищение с молитвой: верующий очищается и поминает Аллаха. "
                    "Чистое тело — не формальность, а знак уважения к поклонению. "
                    "Приучайте себя проверять: «Есть ли у меня вуду? Нужен ли гусль?» перед каждым намазом."
                ),
                (
                    "Практика для начинающего: выучите минимум — вуду обязателен перед фардом; "
                    "после туалета, сна, крови и т.п. нужно обновить омовение; гусль — при большом осквернении. "
                    "Остальное придёт с модулем о вуду. Не начинайте намаз в сомнении относительно тахарата."
                ),
            ],
            "quranEvidence": "О вы, которые уверовали! Когда встаёте на молитву… (аль-Маида, 5:6). Очистился и помянул (аль-Мулк, 87:14–15).",
            "hadithEvidence": {"text": "Описание вуду Пророка, да благословит его Аллах и приветствует, приводится в «Сахих аль-Бухари» и «Сахих Муслим». Детали передачи требуют проверки.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Вуду — фард перед фард-намазом. Без тахарата тела намаз недействителен.",
            "practice": "Перед следующим намазом сознательно проверьте: есть ли вуду, не нужен ли гусль.",
            "importantNote": "Черновик. Полные списки портящих вуду — в модуле 3.",
            "commonMistake": "Молиться «на памяти» о вуду час назад, не проверяя текущее состояние.",
            "remember": "Тело должно быть в состоянии тахарата: вуду или гусль при необходимости.",
            "assignment": {"text": "Запишите три случая, когда точно нужно обновить вуду, и один случай, когда гусль обязателен."},
            "reviewQuestions": [
                {"id": "body_purity_rq1", "type": "single", "question": "Перед фардом обычно нужно", "options": ["вуду", "только дуа", "ничего"], "answer": "вуду"},
                {"id": "body_purity_rq2", "type": "true_false", "question": "Без тахарата тела намаз недействителен.", "options": ["Верно", "Неверно"], "answer": "Верно"},
            ],
            "summary": "Чистота тела — основа шарут. Вуду обязателен перед фардом; гусль — при большом осквернении. Вуду портится рядом причин; детали в модулях 3–4. Перед намазом проверяйте тахарат.",
        },
        en={
            "lessonObjective": "Understand that the body must be ritually pure for Salah: wudu, ghusl, and general rules.",
            "introduction": "Bodily purity is among the first shurut of Salah — taharah through wudu and when needed ghusl. Detailed wudu is module 3, ghusl module 4; here is an overview for preparation.",
            "mainText": [
                "Taharah is ritual purity allowing Salah. On a normal day wudu suffices: washing face and hands, wiping the head, washing feet. Wudu is fard before each fard prayer without major impurity. Without wudu Salah is invalid — the fourth shurut.",
                "Ghusl — full washing of the body — is required after major impurity (janabah), menstruation, postnatal bleeding, and other cases studied later. When ghusl is due, wudu alone is not enough: ghusl first, then wudu if required by the madhhab.",
                "Wudu breaks with urine, stool, wind; flowing blood or pus; mouth-filling vomit; loss of consciousness or severe intoxication; sleeping lying down or leaning. Loud laughter in Salah heard by others breaks both Salah and wudu in Hanafi teaching. Full lists come in module 3.",
                "Not everything breaks wudu: light touch of spouse without desire, smiling in Salah, touching one's own awrah in this course's Hanafi position do not break wudu. Ask scholars on disputed cases; check wudu before each prayer.",
                "Remove physical filth before wudu when present. Istinja after urination is part of hygiene; mazi is impure and breaks wudu but does not require ghusl. Semen requires ghusl (module 4).",
                "Chronic incontinence (ma'zur) has concession: one wudu per prayer time with changing or washing soiled clothes. Without water or when harmful, tayammum with clean earth applies (module 4).",
                "The Qur'an links purification with prayer. A clean body honors worship. Ask: 'Do I have wudu? Do I need ghusl?' before Salah.",
                "Minimum for beginners: wudu before fard; renew after toilet, sleep, blood, etc.; ghusl for major impurity. Do not pray doubting taharah.",
            ],
            "quranEvidence": "When you rise for prayer… (al-Ma'idah, 5:6). Whoever purifies himself and remembers (al-Mulk, 87:14–15).",
            "hadithEvidence": {"text": "The Prophet's wudu is described in Sahih al-Bukhari and Sahih Muslim. Details need verification.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Wudu is fard before fard Salah. Without bodily taharah Salah is invalid.",
            "practice": "Before your next Salah consciously check wudu and whether ghusl is needed.",
            "importantNote": "Draft. Full lists of what breaks wudu are in module 3.",
            "commonMistake": "Praying on 'memory' of wudu an hour ago without checking now.",
            "remember": "The body must be in taharah: wudu or ghusl when required.",
            "assignment": {"text": "Write three cases when wudu must be renewed and one when ghusl is obligatory."},
            "reviewQuestions": [
                {"id": "body_purity_rq1", "type": "single", "question": "Before fard one usually needs", "options": ["wudu", "only dua", "nothing"], "answer": "wudu"},
                {"id": "body_purity_rq2", "type": "true_false", "question": "Without bodily taharah Salah is invalid.", "options": ["True", "False"], "answer": "True"},
            ],
            "summary": "Bodily purity is a core shurut. Wudu is obligatory before fard; ghusl for major impurity. Check taharah before every prayer.",
        },
        tg={
            "lessonObjective": "Фаҳмидани покизагии бадан барои намоз: вуду, ғусл ва қоидаҳои умумӣ.",
            "introduction": "Покизагии бадан аз шартҳои асосии намоз аст. Таҳорат бо вуду ва дар зарурат бо ғусл. Тафсилот дар модули 3 ва 4.",
            "mainText": [
                "Таҳорат иҷозат медиҳад, ки ба намоз даромад. Дар рӯзи оддӣ вуду кофӣ аст. Вуду пеш аз ҳар фарз вожиб аст. Бе вуду намоз ботил аст.",
                "Ғусл пас аз наҷосати калон лозим аст. Агар ғусл вожиб бошад, танҳо вуду кофӣ нест.",
                "Вудуро ихроҷи об, наҷосат, хун, қай, беҳушӣ, хоби хобида ва қаҳқаҳаи баланд дар намоз батил мекунад. Рӯйхати пурра дар модули 3.",
                "Ҳама чиз вудуро батил намекунад. Пеш аз намоз вудуро санҷед.",
                "Пеш аз вуду наҷосати ҷисмониро дур кунед. Мазӣ наҷис аст ва вудуро батил мекунад.",
                "Барои маъзур облагчонӣ ҳаст. Бе об — тайаммум (модули 4).",
                "Қуръон покизагиро бо намоз пайванд медиҳад.",
                "Асос: вуду пеш аз фарз; ғусл дар наҷосати калон. Бо шубҳаи таҳорат намоз нагузоред.",
            ],
            "quranEvidence": "Вақте барои намоз мехезед… (ал-Моида, 5:6).",
            "hadithEvidence": {"text": "Вудуи Пайғамбар дар Бухорӣ ва Муслим. Санҷед.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Вуду пеш аз фарз вожиб аст.",
            "practice": "Пеш аз намози навбатӣ вуду ва зарурии ғуслро санҷед.",
            "importantNote": "Қоралама. Рӯйхати пурра дар модули 3.",
            "commonMistake": "Намоз бо «ёди» вудуи як соат пеш.",
            "remember": "Бадан бояд дар ҳолати таҳорат бошад.",
            "assignment": {"text": "Се ҳолати навсозии вуду ва як ҳолати ғуслро нависед."},
            "reviewQuestions": [
                {"id": "body_purity_rq1", "type": "single", "question": "Пеш аз фарз одатан", "options": ["вуду", "танҳо дуо", "ҳеҷ чиз"], "answer": "вуду"},
                {"id": "body_purity_rq2", "type": "true_false", "question": "Бе таҳорати бадан намоз ботил аст.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
            ],
            "summary": "Покизагии бадан асоси шарт аст. Вуду пеш аз фарз; ғусл дар наҷосати калон.",
        },
        uz={
            "lessonObjective": "Namoz uchun tananing tahoratli bo'lishi: tahorat, g'usl va umumiy qoidalar.",
            "introduction": "Tana tozaligi namozning asosiy shartlaridan. Tahorat — vudu va kerak bo'lsa g'usl. Tafsilotlar 3 va 4-modulda.",
            "mainText": [
                "Tahorat namozga kirishga ruxsat beradi. Oddiy kunda vudu kifoya. Har farzdan oldin vudu farz. Vudusiz namoz batil.",
                "Katta najosatdan keyin g'usl kerak. G'usl farz bo'lsa, faqat vudu yetmaydi.",
                "Vuduni siydik, najosat, qon, qayt qilish, hushdan ketish, yotib uxlash va baland kulgi buzadi. To'liq ro'yxat 3-modulda.",
                "Hamma narsa vuduni buzmaydi. Har namozdan oldin tekshiring.",
                "Vududan oldin jismoniy ifloslikni olib tashlang. Mazi najis va vuduni buzadi.",
                "Ma'zur uchun ruxsat bor. Suv bo'lmasa — tayammum (4-modul).",
                "Qur'on tozalashni namoz bilan bog'laydi.",
                "Asos: farzdan oldin vudu; katta najosatda g'usl. Tahorat shubhasida namoz o'qmang.",
            ],
            "quranEvidence": "Namozga turganingizda… (al-Moida, 5:6).",
            "hadithEvidence": {"text": "Payg'ambar vudusi Buxoriy va Muslimda. Tekshiring.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Farzdan oldin vudu farz.",
            "practice": "Keyingi namozdan oldin vudu va g'usl zaruratini tekshiring.",
            "importantNote": "Qoralama. To'liq ro'yxat 3-modulda.",
            "commonMistake": "Bir soat oldingi vuduni eslab namoz o'qish.",
            "remember": "Tana tahorat holatida bo'lishi kerak.",
            "assignment": {"text": "Vuduni yangilash kerak bo'lgan uch holat va g'usl farz bo'lgan bir holatni yozing."},
            "reviewQuestions": [
                {"id": "body_purity_rq1", "type": "single", "question": "Farzdan oldin odatda", "options": ["vudu", "faqat duo", "hech narsa"], "answer": "vudu"},
                {"id": "body_purity_rq2", "type": "true_false", "question": "Tana tahoratisiz namoz batil.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
            ],
            "summary": "Tana tozaligi asosiy shart. Farzdan oldin vudu; katta najosatda g'usl.",
        },
    ),
    "clothing_purity": _lesson(
        ru={
            "lessonObjective": "Узнать, почему одежда для намаза должна быть чистой и как устранять нечистоту.",
            "introduction": "Второй шарут — очищение одежды от грязи и нечистоты. Намаз в испачканной одежде недействителен, если на ней есть то, что считается наджасой по шариату.",
            "mainText": [
                "Коран призывает очищать одежды (аль-Муддассир, 74:4). В контексте намаза это означает: то, что на вас во время молитвы, не должно нести постороннюю нечистоту. Речь о одежде, поясе, носках, покрывале — обо всём, что считается «одеждой» в фикхе.",
                "Нечистота (наджаса) — это, например, кровь, моча, кал, рвота, алкоголь и другие вещества, перечень которых учёные определяют подробно. Маленькая случайная капля иногда не мешает по правилам количества — тонкости в классических книгах; для начала достаточно стремиться к чистой одежде.",
                "Если на одежде остался след менструальной крови, по переданному хадису след удаляют, поливают водой, потирают и при необходимости побрызгивают — затем можно молиться в этой одежде после очищения. Это практичное правило для женщин.",
                "Мази на бельё после истинджа смывают водой; это связано с чистотой тела и одежды одновременно. При хроническом недержании испачканную одежду меняют или стирают перед намазом — облегчение не отменяет гигиену.",
                "Во время намаза попадание нечистоты на одежду портит молитву (танаджус). Поэтому проверяйте, нет ли на рукавах, подоле или носках следов грязи. Рабочая одежда после труда может требовать смены перед молитвой.",
                "Чистота одежды — также воспитание: вы встречаете Аллаха в опрятном виде. Это не обязательно новая одежда, а очищенная. Достаточно иметь одну молитвенную рубашку или платок, который не используется в кухне или мастерской.",
                "Если сомневаетесь в пятне — постирайте или ополосните место трижды водой по общеизвестному принципу очищения ткани. При сомнении лучше перестраховаться, чем молиться в сомнительной одежде.",
                "Запомните: шарут одежды — до начала намаза. Во время молитвы нечистота, попавшая на одежду, — отдельная проблема (портит намаз); оба аспекта важны.",
            ],
            "quranEvidence": "Одежды свои очищай! (аль-Муддассир, 74:4).",
            "hadithEvidence": {"text": "В «Сахих аль-Бухари» описан случай с кровью хайд на одежде и способом очищения. Точный текст требует проверки.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Очищение одежды — второй шарут. Намаз в одежде с наджасой недействителен.",
            "practice": "Осмотрите одежду, в которой обычно молитесь, и устраните заметные пятна.",
            "importantNote": "Черновик. Минимальный размер наджасы на одежде требует уточнения у учёных.",
            "commonMistake": "Молиться в рабочих перчатках или фартуке с жиром и нечистотой.",
            "remember": "Одежда для намаза должна быть свободна от наджасы.",
            "assignment": {"text": "Выделите одну вещь «для намаза» и держите её чистой."},
            "reviewQuestions": [
                {"id": "clothing_purity_rq1", "type": "single", "question": "Чистота одежды — это шарут номер", "options": ["2", "5", "8"], "answer": "2"},
                {"id": "clothing_purity_rq2", "type": "true_false", "question": "След крови на одежде нужно очистить перед намазом.", "options": ["Верно", "Неверно"], "answer": "Верно"},
            ],
            "summary": "Одежда должна быть чистой от наджасы — второй шарут. Следы очищают водой. Во время намаза попадание нечистоты портит молитву. Имейте отдельную чистую одежду для поклонения.",
        },
        en={
            "lessonObjective": "Learn why clothing for Salah must be pure and how to remove impurity.",
            "introduction": "The second shurut is purity of clothing from filth and najasah. Salah in soiled clothes is invalid when najasah is present.",
            "mainText": [
                "The Qur'an urges purifying clothing (al-Muddaththir, 74:4). For Salah everything worn must be free of impurity — shirt, belt, socks, head cover.",
                "Najasah includes blood, urine, stool, vomit, alcohol, and more per scholarly lists. Small amounts may be excused by quantity rules; beginners aim for clearly clean clothes.",
                "Menstrual blood on clothes: a reported hadith describes scraping, washing, rubbing, and sprinkling water — then prayer is allowed after cleaning.",
                "Mazi on undergarments is washed after istinja. Ma'zur must change or wash soiled clothes before prayer.",
                "Impurity landing on clothes during Salah invalidates it (tanajus). Check sleeves, hem, and socks. Work clothes may need changing.",
                "Clean clothes honor meeting Allah in prayer — not necessarily new, but purified. Keep one prayer garment away from kitchen or workshop use.",
                "If unsure about a stain, wash or rinse the spot three times with water. When in doubt, be cautious.",
                "Clothing shurut applies before Salah starts. Impurity during Salah is a separate invalidator — both matter.",
            ],
            "quranEvidence": "Purify your garments! (al-Muddaththir, 74:4).",
            "hadithEvidence": {"text": "Sahih al-Bukhari describes cleansing menstrual blood from clothing. Verify exact text.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Pure clothing is the second shurut. Salah in najasah-soiled clothes is invalid.",
            "practice": "Inspect the clothes you usually pray in and remove visible stains.",
            "importantNote": "Draft. Minimum najasah amount on clothes needs scholarly clarification.",
            "commonMistake": "Praying in greasy work apron or gloves.",
            "remember": "Prayer clothing must be free of najasah.",
            "assignment": {"text": "Set aside one garment for Salah and keep it clean."},
            "reviewQuestions": [
                {"id": "clothing_purity_rq1", "type": "single", "question": "Clothing purity is shurut number", "options": ["2", "5", "8"], "answer": "2"},
                {"id": "clothing_purity_rq2", "type": "true_false", "question": "Blood stains on clothes must be cleaned before Salah.", "options": ["True", "False"], "answer": "True"},
            ],
            "summary": "Clothing must be pure — second shurut. Clean stains with water. Impurity during Salah invalidates it. Keep dedicated clean prayer clothes.",
        },
        tg={
            "lessonObjective": "Донистани покизагии либос барои намоз.",
            "introduction": "Шарти дуюм — покизагии либос аз наҷосат.",
            "mainText": [
                "Қуръон либосро пок карданро амр мекунад (ал-Муддассир, 74:4). Ҳамаи либоси бар тан бояд аз наҷосат холӣ бошад.",
                "Наҷосат хун, ихроҷоти об, наҷосат ва ғайра мебошад. Барои оғоз кӯшиш ба либоси пок кофӣ аст.",
                "Хуни ҳайдро мебароранд, мешӯянд ва об мепошанд — баъд намоз мумкин аст.",
                "Мазӣро мешӯянд. Маъзур либоси ифлосшударо иваз мекунад.",
                "Наҷосат дар намоз намозро ботил мекунад. Оҳанги даст, доман ва ҷӯробро санҷед.",
                "Либоси пок ибодатро эҳтиром мекунад. Як либоси махсуси намоз нигоҳ доред.",
                "Дар шубҳа маконро бо об бишӯед.",
                "Шарти либос пеш аз намоз аст; наҷосат ҳангоми намоз мушкилоти ҷудост.",
            ],
            "quranEvidence": "Либосҳои худро пок кунед! (ал-Муддассир, 74:4).",
            "hadithEvidence": {"text": "Дар Бухорӣ тозакунии хуни ҳайд омадааст.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Покизагии либос шарти дуюм аст.",
            "practice": "Либоси одатии намозро санҷед ва лакчаҳоеро тоза кунед.",
            "importantNote": "Қоралама.",
            "commonMistake": "Намоз дар либоси кори ифлос.",
            "remember": "Либос бояд аз наҷосат пок бошад.",
            "assignment": {"text": "Як либоси махсуси намоз таъин кунед."},
            "reviewQuestions": [
                {"id": "clothing_purity_rq1", "type": "single", "question": "Покизагии либос шарти", "options": ["2", "5", "8"], "answer": "2"},
                {"id": "clothing_purity_rq2", "type": "true_false", "question": "Лакчаи хунро пеш аз намоз тоза кардан лозим.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
            ],
            "summary": "Либос бояд пок бошад — шарти дуюм.",
        },
        uz={
            "lessonObjective": "Namoz kiyimining toza bo'lishi va najosatni olib tashlash.",
            "introduction": "Ikkinchi shart — kiyimning najosatdan tozaligi.",
            "mainText": [
                "Qur'on kiyimni tozalashni buyuradi (al-Muddassir, 74:4). Kiydigan hamma narsa najosatsiz bo'lishi kerak.",
                "Najosat qon, siydik, najosat va boshqalardir. Boshlanish uchun aniq toza kiyim maqsad.",
                "Hayz qoni olib tashlanadi, yuviladi va suv sepiladi — keyin namoz mumkin.",
                "Mazi yuviladi. Ma'zur iflos kiyimni almashtiradi.",
                "Namoz paytida najosat namozni buzadi. Yeng, etag va paypoqni tekshiring.",
                "Toza kiyim ibodatga hurmat. Namoz uchun alohida kiyim saqlang.",
                "Shubhada dog'ni suv bilan yuving.",
                "Kiyim sharti namozdan oldin; namoz paytidagi najosat alohida muammo.",
            ],
            "quranEvidence": "Kiyimlaringizni tozalang! (al-Muddassir, 74:4).",
            "hadithEvidence": {"text": "Buxoriyda hayz qonini tozalash bor.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Kiyim tozaligi ikkinchi shart.",
            "practice": "Odatda namoz o'qigan kiyimingizni tekshiring.",
            "importantNote": "Qoralama.",
            "commonMistake": "Ish kiyimida iflos namoz.",
            "remember": "Kiyim najosatsiz bo'lishi kerak.",
            "assignment": {"text": "Namoz uchun alohida kiyim ajrating."},
            "reviewQuestions": [
                {"id": "clothing_purity_rq1", "type": "single", "question": "Kiyim tozaligi shart", "options": ["2", "5", "8"], "answer": "2"},
                {"id": "clothing_purity_rq2", "type": "true_false", "question": "Qon dog'ini namozdan oldin tozalash kerak.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
            ],
            "summary": "Kiyim toza bo'lishi kerak — ikkinchi shart.",
        },
    ),
    "place_purity": _lesson(
        ru={
            "lessonObjective": "Понять, почему место намаза должно быть чистым и как подготовить пространство для молитвы.",
            "introduction": "Третий шарут — очищение места, где вы стоите, кладёте колени и лоб. Это касается пола, коврика, земли под ногами.",
            "mainText": [
                "Место намаза — не абстрактное «пространство», а конкретная поверхность, с которой соприкасается тело в суджуде. Если на ней есть нечистота, намаз не начинается действительным по шаруту. В мечети пол обычно уже чист; дома ответственность на молящемся.",
                "Коврик для намаза (саджада) — практичный способ обеспечить чистое место в любом доме. Он должен сам быть чистым: не использовать для еды или обуви. Складывайте его в чистом месте. Многие мусульмане берут дорожный коврик в путешествие.",
                "Если молитесь на земле без коврика, убедитесь, что трава, песок или пол не испачканы наджасой. В парке избегайте мест, где ходят собаки или разбросан мусор. На работе выделите угол, который не используется для «грязных» задач.",
                "Попадание нечистоты на коврик во время намаза портит молитву. Поэтому не молитесь рядом с открытой корзиной для мусора или лужей. Дети и домашние животные иногда создают сюрпризы — осмотрите место перед такбиром.",
                "Очищение твёрдой поверхности от наджасы в классическом фикхе делают водой (достаточное количество, стирание). Книга «Тахарат и намаз» не даёт полной схемы — при сомнении спросите учёного или постирайте коврик.",
                "Чистота места в мечети — также общественная этика: не входите с грязной обувью на ковёр, не оставляйте мусор. Это адаб, воспитывающий уважение к дому молитвы.",
                "Тайаммум совершают на чистой земле, камне или песке — ещё одно напоминание, что «место» в исламе имеет значение для поклонения.",
                "Перед намазом: выбрали место — проверили коврик и пол — только потом ният и такбир. Три шага чистоты (тело, одежда, место) идут рядом.",
            ],
            "quranEvidence": "Чистота места вытекает из общего требования тахарата перед молитвой (аль-Маида, 5:6).",
            "fiqhHanafi": "Чистое место — третий шарут. Нечистота на месте суджуда делает намаз недействительным.",
            "practice": "Осмотрите своё обычное место намаза и уберите всё сомнительное с пола и коврика.",
            "importantNote": "Черновик. Правила очищения земли от наджасы — уточнить у учёных.",
            "commonMistake": "Суджуд на ковре, по которому ходят в уличной обуви.",
            "remember": "Место намаза должно быть свободно от наджасы.",
            "assignment": {"text": "Приведите в порядок угол для намаза: чистый коврик, свободный пол."},
            "reviewQuestions": [
                {"id": "place_purity_rq1", "type": "single", "question": "Чистота места — шарут номер", "options": ["3", "1", "6"], "answer": "3"},
                {"id": "place_purity_rq2", "type": "true_false", "question": "Коврик для намаза сам должен быть чистым.", "options": ["Верно", "Неверно"], "answer": "Верно"},
            ],
            "summary": "Место намаза — третий шарут. Коврик и пол должны быть чистыми. Нечистота во время молитвы портит её. Проверяйте место перед каждым намазом.",
        },
        en={
            "lessonObjective": "Understand why the prayer place must be pure and how to prepare it.",
            "introduction": "The third shurut is purity of the place where you stand and prostrate.",
            "mainText": [
                "The prayer place is the actual surface touching the body in sujud. Najasah there invalidates the shurut. At home you are responsible; mosques are usually clean.",
                "A prayer rug (sajjadah) secures a clean spot anywhere. Keep it clean — not for food or shoes. Many carry a travel rug.",
                "Praying on bare ground requires checking grass, sand, or floor for filth. Avoid dog areas and litter. At work set aside a clean corner.",
                "Impurity on the rug during Salah invalidates it. Do not pray near open bins or spills. Check the spot before takbir.",
                "Cleaning solid surfaces from najasah uses water and wiping in classical fiqh. This book gives limited detail — ask a scholar or wash the rug.",
                "Mosque cleanliness is communal adab: clean shoes, no litter.",
                "Tayammum uses clean earth — place matters in worship.",
                "Choose place, check rug and floor, then niyyah and takbir. Body, clothes, and place purity go together.",
            ],
            "quranEvidence": "Place purity follows from the general requirement of taharah before prayer (al-Ma'idah, 5:6).",
            "fiqhHanafi": "Pure place is the third shurut.",
            "practice": "Inspect your usual prayer spot and clear the floor and rug.",
            "importantNote": "Draft. Ground cleansing rules need scholarly detail.",
            "commonMistake": "Sujud on a rug walked on with outdoor shoes.",
            "remember": "The prayer place must be free of najasah.",
            "assignment": {"text": "Organize a prayer corner: clean rug, clear floor."},
            "reviewQuestions": [
                {"id": "place_purity_rq1", "type": "single", "question": "Place purity is shurut number", "options": ["3", "1", "6"], "answer": "3"},
                {"id": "place_purity_rq2", "type": "true_false", "question": "The prayer rug itself must be clean.", "options": ["True", "False"], "answer": "True"},
            ],
            "summary": "Place purity is the third shurut. Check rug and floor before Salah.",
        },
        tg={
            "lessonObjective": "Фаҳмидани покизагии ҷойи намоз.",
            "introduction": "Шарти сеюм — покизагии ҷое, ки истода ва саҷда мекунед.",
            "mainText": [
                "Ҷойи намоз сатҳи воқеӣ аст, ки бадан ба он мерасад. Наҷосат дар он шарти эътиборро мепарад.",
                "Ҷойи намоз (саҷда) ҷойи пок таъмин мекунад. Онро пок нигоҳ доред.",
                "Дар замин ё парк ҷойи ифлосро ибтидо кунед.",
                "Наҷосат ҳангоми намоз намозро ботил мекунад. Пеш аз такбир санҷед.",
                "Тозакунии сатҳ бо об — тафсилотро аз уламо пурсед.",
                "Дар масҷид покизагӣ адаб аст.",
                "Тайаммум дар замини пок аст.",
                "Ҷой, коврик, баъд ният ва такбир.",
            ],
            "quranEvidence": "Покизагии ҷой аз талаботи умумии таҳорат (ал-Моида, 5:6).",
            "fiqhHanafi": "Ҷойи пок шарти сеюм аст.",
            "practice": "Ҷойи одатии намозро санҷед.",
            "importantNote": "Қоралама.",
            "commonMistake": "Саҷда дар коврики ифлос.",
            "remember": "Ҷой бояд аз наҷосат пок бошад.",
            "assignment": {"text": "Кунҷи намозро тартиб диҳед."},
            "reviewQuestions": [
                {"id": "place_purity_rq1", "type": "single", "question": "Покизагии ҷой шарти", "options": ["3", "1", "6"], "answer": "3"},
                {"id": "place_purity_rq2", "type": "true_false", "question": "Коврик бояд пок бошад.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
            ],
            "summary": "Ҷойи намоз шарти сеюм аст.",
        },
        uz={
            "lessonObjective": "Namoz joyining toza bo'lishi.",
            "introduction": "Uchinchi shart — turgan va sajda qilgan joyning tozaligi.",
            "mainText": [
                "Namoz joyi tan tegadigan yuzadir. Undagi najosat shartni buzadi.",
                "Namoz gilami toza joy ta'minlaydi. Uni toza saqlang.",
                "Yerdagi namozda iflos joydan saqlaning.",
                "Namoz paytida najosat namozni buzadi. Takbirdan oldin tekshiring.",
                "Qattiq yuzani suv bilan tozalash — tafsilot ulamodan.",
                "Masjidda tozalik odobidir.",
                "Tayammum toza yerda.",
                "Joy, gilam, keyin niyat va takbir.",
            ],
            "quranEvidence": "Joy tozaligi umumiy tahorat talabidan kelib chiqadi (al-Moida, 5:6).",
            "fiqhHanafi": "Toza joy uchinchi shart.",
            "practice": "Odatiy namoz joyingizni tekshiring.",
            "importantNote": "Qoralama.",
            "commonMistake": "Iflos gilamda sajda.",
            "remember": "Joy najosatsiz bo'lishi kerak.",
            "assignment": {"text": "Namoz burchagini tartibga keltiring."},
            "reviewQuestions": [
                {"id": "place_purity_rq1", "type": "single", "question": "Joy tozaligi shart", "options": ["3", "1", "6"], "answer": "3"},
                {"id": "place_purity_rq2", "type": "true_false", "question": "Gilam toza bo'lishi kerak.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
            ],
            "summary": "Joy tozaligi uchinchi shart.",
        },
    ),
    "awrah": _lesson(
        ru={
            "lessonObjective": "Узнать, какие части тела должны быть прикрыты в намазе (аурат).",
            "introduction": "Пятый шарут — покрытие аурата. Термин «гаурат» в некоторых книгах совпадает по смыслу с «аурат» — то, что нельзя показывать в молитве.",
            "mainText": [
                "У мужчины в намазе по ханафитскому мазхабу аурат — от пупка до колен включительно. Эти части должны быть прикрыты непрозрачной одеждой. Плечи, спина, грудь также прикрываются обычной рубашкой или курткой.",
                "У женщины в намазе аурат шире: всё тело, кроме лица, кистей рук и ступней (по распространённому изложению в этом курсе). На голове платок или хиджаб. Одежда не должна быть облегающей и просвечивающей.",
                "Коран говорит об украшении себя для молитвы (ан-Ниса, 4:31) — в фикхе это связано с достойным покрытием при входе в мечеть и намазе.",
                "Раскрытие четверти аурата во время намаза портит молитву по ханафитскому мазхабу — даже если это произошло случайно и ненадолго. Поэтому проверяйте пояс, рукава и платок перед началом.",
                "Аурат в намазе — не то же самое, что правила одежды вне молитвы перед немахрамами; здесь мы говорим только о шаруте для действительности намаза.",
                "Дома у мужчины иногда молятся в шортах, если закрыты пупок и колени; женщине нужен полный набор покрытия. В мечети одежда должна быть скромной и чистой.",
                "Дети до балюга учатся постепенно; когда намаз становится обязательным, правила аурата применяются полностью.",
                "Запомните: прикрытие аурата — условие до такбира и в течение всего намаза.",
            ],
            "quranEvidence": "Облекайтесь в украшения при каждой мечети (ан-Ниса, 4:31).",
            "fiqhHanafi": "Мужчина: пупок–колени; женщина: всё кроме лица, кистей и ступней. Четверть аурата во время намаза портит его.",
            "practice": "Проверьте перед намазом, прикрыты ли обязательные части тела.",
            "importantNote": "Черновик. Границы аурата сверить с классическими ханифитскими текстами.",
            "commonMistake": "Молиться в укороченной футболке, открывающей пупок при руку.",
            "remember": "Аурат в намазе должен быть прикрыт; у мужчин и женщин разные границы.",
            "assignment": {"text": "Подберите комплект одежды, полностью закрывающий ваш аурат для намаза."},
            "reviewQuestions": [
                {"id": "awrah_rq1", "type": "single", "question": "Аурат мужчины в намазе (по уроку)", "options": ["от пупка до колен", "только голова", "всё тело"], "answer": "от пупка до колен"},
                {"id": "awrah_rq2", "type": "true_false", "question": "Покрытие аурата — пятый шарут.", "options": ["Верно", "Неверно"], "answer": "Верно"},
            ],
            "summary": "Аурат — пятый шарут. Мужчина прикрывает от пупка до колен; женщина — почти всё тело. Раскрытие четверти аурата портит намаз. Проверяйте одежду перед молитвой.",
        },
        en={
            "lessonObjective": "Learn which body parts must be covered in Salah (awrah).",
            "introduction": "The fifth shurut is covering awrah — what must not be exposed in prayer.",
            "mainText": [
                "For men in Hanafi fiqh awrah in Salah is from the navel to the knees inclusive, covered with opaque clothing. Torso is covered by normal shirt.",
                "For women awrah in Salah is the whole body except face, hands, and feet in this course's presentation. Head covered; clothing not tight or see-through.",
                "The Qur'an mentions adornment for prayer (an-Nisa, 4:31), linked to proper covering.",
                "Exposing a quarter of awrah during Salah invalidates it in Hanafi fiqh. Check belt, sleeves, and scarf.",
                "Awrah in Salah differs from dress rules outside prayer with non-mahrams; here we only discuss validity.",
                "At home men may use shorts if navel and knees are covered; women need full coverage. In mosque dress is modest and clean.",
                "Children learn gradually; after puberty full rules apply.",
                "Covering awrah is required before takbir and throughout Salah.",
            ],
            "quranEvidence": "Put on your adornment at every mosque (an-Nisa, 4:31).",
            "fiqhHanafi": "Men: navel to knees; women: all but face, hands, feet. Quarter exposure invalidates Salah.",
            "practice": "Before Salah verify required parts are covered.",
            "importantNote": "Draft. Cross-check awrah boundaries with classical Hanafi texts.",
            "commonMistake": "Short shirt exposing navel when bowing.",
            "remember": "Awrah must be covered; men's and women's limits differ.",
            "assignment": {"text": "Choose an outfit that fully covers your awrah for Salah."},
            "reviewQuestions": [
                {"id": "awrah_rq1", "type": "single", "question": "Men's awrah in Salah (this lesson)", "options": ["navel to knees", "head only", "whole body"], "answer": "navel to knees"},
                {"id": "awrah_rq2", "type": "true_false", "question": "Covering awrah is the fifth shurut.", "options": ["True", "False"], "answer": "True"},
            ],
            "summary": "Awrah is the fifth shurut. Men cover navel to knees; women nearly all. Quarter exposure invalidates Salah.",
        },
        tg={
            "lessonObjective": "Кадом қисмҳои бадан дар намоз пӯшида бошад (аврат).",
            "introduction": "Шарти панҷум — пӯшидани аврат.",
            "mainText": [
                "Барои мард аз ном то занӯ (ҳанафӣ). Бо либоси нофаъш.",
                "Барои зан ҳама ҷуз рӯй, кафҳо ва пойҳо (дар ин курс).",
                "Қуръон зебо пӯшиданро зикр мекунад (ан-Нисо, 4:31).",
                "Ошкор шудани ¼ аврат намозро ботил мекунад.",
                "Аврати намоз аз либоси беруни намоз фарқ дорад.",
                "Дар хона ва масҷид либоси мувофиқ.",
                "Пас аз балоғат қоидаи пурра.",
                "Пеш аз такбир ва дар тамоми намоз пӯшида бошад.",
            ],
            "quranEvidence": "Дар ҳар масҷид зебо шавед (ан-Нисо, 4:31).",
            "fiqhHanafi": "Мард: ном–занӯ; зан: қариб ҳама.",
            "practice": "Пеш аз намоз авратро санҷед.",
            "importantNote": "Қоралама.",
            "commonMistake": "Куртаи кӯтоҳ дар рукуъ.",
            "remember": "Аврат бояд пӯшида бошад.",
            "assignment": {"text": "Либоси пурраи аврат интихоб кунед."},
            "reviewQuestions": [
                {"id": "awrah_rq1", "type": "single", "question": "Аврати мард", "options": ["ном то занӯ", "танҳо сар", "ҳама"], "answer": "ном то занӯ"},
                {"id": "awrah_rq2", "type": "true_false", "question": "Аврат шарти панҷум аст.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
            ],
            "summary": "Аврат шарти панҷум аст.",
        },
        uz={
            "lessonObjective": "Namozda qaysi tana qismlari yopiq bo'lishi kerak (avrat).",
            "introduction": "Beshinchi shart — avratni yopish.",
            "mainText": [
                "Erkak uchun kindikdan tizzagacha (hanafiy). Shaffof bo'lmagan kiyim.",
                "Ayol uchun yuz, kaft va oyoq bundan mustasno (bu kursda).",
                "Qur'on bezak kiyishni zikr qiladi (an-Niso, 4:31).",
                "Avratning 1/4 ochilishi namozni buzadi.",
                "Namoz avrati namozdan tashqari kiyim qoidalaridan farq qiladi.",
                "Uy va masjidda mos kiyim.",
                "Balog'atdan keyin to'liq qoidalar.",
                "Takbirdan oldin va butun namoz davomida yopiq.",
            ],
            "quranEvidence": "Har masjidda bezak kiying (an-Niso, 4:31).",
            "fiqhHanafi": "Erkak: kindik–tizza; ayol: deyarli hammasi.",
            "practice": "Namozdan oldin avratni tekshiring.",
            "importantNote": "Qoralama.",
            "commonMistake": "Qisqa ko'ylak rukuda ochiladi.",
            "remember": "Avrat yopiq bo'lishi kerak.",
            "assignment": {"text": "Avratni to'liq yopadigan kiyim tanlang."},
            "reviewQuestions": [
                {"id": "awrah_rq1", "type": "single", "question": "Erkak avrati", "options": ["kindikdan tizzagacha", "faqat bosh", "butun tana"], "answer": "kindikdan tizzagacha"},
                {"id": "awrah_rq2", "type": "true_false", "question": "Avrat beshinchi shart.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
            ],
            "summary": "Avrat beshinchi shart.",
        },
    ),
    "qibla": _lesson(
        ru={
            "lessonObjective": "Понять, что такое кибла и почему направление к Каабе — условие намаза.",
            "introduction": "Седьмой шарут — обращение лица к кибле, священной Каабе в Мекке. Это направление объединяет мусульман по всему миру.",
            "mainText": [
                "Кибла — не просто «на восток», а конкретное географическое направление на Каабу. Где бы вы ни были, намаз начинается с поворота лица к этому направлению. Коран указывает обращаться к Заповедной мечети (аль-Бакара, 2:150).",
                "Дома и в мечети обычно есть указатель киблы или михраб. В новых районах используют компас или приложение с проверенным расчётом. Начинающему достаточно следовать мечети или надёжному приложению своего города.",
                "Отклонение от киблы во время намаза портит молитву по ханафитскому мазхабу. Поэтому не начинайте, не зная направления, если можете его определить. Случайный поворот спиной к кибле — серьёзная ошибка.",
                "При вуду и дуа после омовения желательно стоять лицом к кибле — это адаб, не шарут вуду. При гусле сунна стоять спиной к кибле — не путайте с правилами намаза.",
                "В пути нафильный намаз в транспорте по ханафитскому мазхабу можно читать в любом направлении; фард в дороге — при необходимости, стараясь найти киблу. Дома действуют обычные правила.",
                "Если живёте в необычной географии (далёкий север), расчёт киблы может удивлять — доверяйте исламским организациям и учёным, а не случайным стрелкам на карте.",
                "Кибла символизирует единство уммы: все обращены к одному дому Аллаха. Это напоминание перед личной молитвой.",
                "Перед намазом: определили киблу — встали — ният — такбир. Направление — часть подготовки наряду с чистотой и временем.",
            ],
            "quranEvidence": "Обращай лицо в сторону Заповедной мечети (аль-Бакара, 2:150).",
            "fiqhHanafi": "Лицо к кибле — седьмой шарут. Отклонение во время намаза портит его.",
            "practice": "Определите киблу в комнате, где чаще всего молитесь, и отметьте направление.",
            "importantNote": "Черновик. Допустимое отклонение в градусах — уточнить у учёных.",
            "commonMistake": "Молиться «на восток» в городе, где кибла не совпадает с географическим востоком.",
            "remember": "Кибла — направление на Каабу; седьмой шарут намаза.",
            "assignment": {"text": "Сверьте направление в вашей молитвенной комнате с мечетью или приложением."},
            "reviewQuestions": [
                {"id": "qibla_rq1", "type": "single", "question": "Кибла — это направление на", "options": ["Каабу в Мекке", "Иерусалим", "Медину"], "answer": "Каабу в Мекке"},
                {"id": "qibla_rq2", "type": "true_false", "question": "Кибла — седьмой шарут.", "options": ["Верно", "Неверно"], "answer": "Верно"},
            ],
            "summary": "Кибла — седьмой шарут: лицо к Каабе. Определяйте направление до намаза. Отклонение во время молитвы портит её. В пути для нафля действуют облегчения.",
        },
        en={
            "lessonObjective": "Understand qiblah and why facing the Ka'bah is a condition of Salah.",
            "introduction": "The seventh shurut is facing the qiblah — the Ka'bah in Makkah.",
            "mainText": [
                "Qiblah is the geographic direction to the Ka'bah, not simply 'east'. Salah begins facing it. The Qur'an commands turning toward the Sacred Mosque (al-Baqarah, 2:150).",
                "Homes and mosques have qiblah markers or mihrabs. Use a trusted compass or app. Beginners may follow the local mosque.",
                "Turning away from qiblah during Salah invalidates it in Hanafi fiqh. Do not start without knowing direction when you can find it.",
                "Facing qiblah for du'a after wudu is adab, not a wudu requirement. Ghusl sunnah may face away — do not confuse with Salah.",
                "While traveling, nafl in transport may face any direction; fard when necessary while seeking qiblah.",
                "In unusual geography trust Islamic organizations for qiblah calculation.",
                "Qiblah symbolizes ummah unity toward Allah's House.",
                "Find qiblah, stand, niyyah, takbir — direction is part of preparation.",
            ],
            "quranEvidence": "Turn your face toward the Sacred Mosque (al-Baqarah, 2:150).",
            "fiqhHanafi": "Facing qiblah is the seventh shurut.",
            "practice": "Mark qiblah in your usual prayer room.",
            "importantNote": "Draft. Permissible deviation in degrees needs scholarly input.",
            "commonMistake": "Praying 'east' where qiblah is not geographic east.",
            "remember": "Qiblah is toward the Ka'bah — seventh shurut.",
            "assignment": {"text": "Compare your room's direction with mosque or app."},
            "reviewQuestions": [
                {"id": "qibla_rq1", "type": "single", "question": "Qiblah points to", "options": ["Ka'bah in Makkah", "Jerusalem", "Madinah"], "answer": "Ka'bah in Makkah"},
                {"id": "qibla_rq2", "type": "true_false", "question": "Qiblah is the seventh shurut.", "options": ["True", "False"], "answer": "True"},
            ],
            "summary": "Qiblah is the seventh shurut. Face the Ka'bah before Salah.",
        },
        tg={
            "lessonObjective": "Фаҳмидани қибла ва шарти рӯ овардан ба Каъба.",
            "introduction": "Шарти ҳафтум — қибла ба сӯи Каъба.",
            "mainText": [
                "Қибла самти ҷуғрофии Каъба аст, на танҳо шарқ. Қуръон ба Масҷидул-ҳаром ишора мекунад (ал-Бақара, 2:150).",
                "Дар хона ва масҷид нишона ё барнома истифода баред.",
                "Инклиф аз қибла ҳангоми намоз намозро ботил мекунад.",
                "Ба қибла барои дуо адаб аст, на шарти вуду.",
                "Дар сафар нафл дар ҳар самт; фарз бо кӯшиши ёфтани қибла.",
                "Дар ҷуғрофияи ғайриоддӣ ба ташкилотҳои исломӣ такя кунед.",
                "Қибла ягонагии умматро нишон медиҳад.",
                "Қибла, истода, ният, такбир.",
            ],
            "quranEvidence": "Рӯй ба Масҷидул-ҳаром (ал-Бақара, 2:150).",
            "fiqhHanafi": "Қибла шарти ҳафтум аст.",
            "practice": "Қибларо дар утоқи намоз қайд кунед.",
            "importantNote": "Қоралама.",
            "commonMistake": "Намоз ба шарқ ҳангоми қиблаи дигар.",
            "remember": "Қибла — сӯи Каъба.",
            "assignment": {"text": "Самтро бо масҷид мувофиқ кунед."},
            "reviewQuestions": [
                {"id": "qibla_rq1", "type": "single", "question": "Қибла ба", "options": ["Каъба", "Қудс", "Мадина"], "answer": "Каъба"},
                {"id": "qibla_rq2", "type": "true_false", "question": "Қибла шарти ҳафтум.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
            ],
            "summary": "Қибла шарти ҳафтум аст.",
        },
        uz={
            "lessonObjective": "Qibla va Ka'ba tomonga yuzlanish shartini tushunish.",
            "introduction": "Yettinchi shart — qibla, Ka'baga qaratish.",
            "mainText": [
                "Qibla Ka'baning geografik yo'nalishi, shunchaki sharq emas. Qur'on Masjidul-haromga buyuradi (al-Baqara, 2:150).",
                "Uy va masjidda belgi yoki ilova ishlating.",
                "Namoz paytida qibladan burilish namozni buzadi.",
                "Duoda qiblaga yuzlanish odob, vudu sharti emas.",
                "Safarda nafl har yo'nalishda; farz qiblani topishga harakat bilan.",
                "G'ayrioddiy geografiyada islom tashkilotlariga tayaning.",
                "Qibla ummat birligini ramz qiladi.",
                "Qibla, turish, niyat, takbir.",
            ],
            "quranEvidence": "Yuzingizni Masjidul-haromga qiling (al-Baqara, 2:150).",
            "fiqhHanafi": "Qibla yettinchi shart.",
            "practice": "Namoz xonangizda qiblani belgilang.",
            "importantNote": "Qoralama.",
            "commonMistake": "Qibla sharq bo'lmaganda sharqqa namoz.",
            "remember": "Qibla — Ka'ba tomonga.",
            "assignment": {"text": "Yo'nalishni masjid bilan solishtiring."},
            "reviewQuestions": [
                {"id": "qibla_rq1", "type": "single", "question": "Qibla", "options": ["Makka Ka'basi", "Quddus", "Madina"], "answer": "Makka Ka'basi"},
                {"id": "qibla_rq2", "type": "true_false", "question": "Qibla yettinchi shart.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
            ],
            "summary": "Qibla yettinchi shart.",
        },
    ),
    "intention_niyyah": _lesson(
        ru={
            "lessonObjective": "Понять роль намерения (нията) в намазе и когда оно формируется.",
            "introduction": "Восьмой шарут — ният, намерение в сердце совершить конкретный намаз. Без него внешние действия не становятся поклонением.",
            "mainText": [
                "Ният — это решение сердца: «Я совершаю такой-то фард или сунну сейчас». Оно не обязательно произносится вслух по большинству изложений; главное — осознанность. Хадис «Поистине, дела только по намерениям» — основа этой темы.",
                "Ният формируется до такбира тахрима (входа в намаз). Если вы начали без намерения, намаз недействителен. Разговоры, телефон и суета до молитвы мешают сосредоточить ният.",
                "Нужно намереваться в конкретный намаз: «два ракаата фаджра», «четыре ракаата зухра» и т.д. Общее «я молюсь» слабее; детальные формулировки изучаются с практикой. Каза требует намерения каза.",
                "Молящийся за имамом (муктади) должен иметь особое намерение следовать за ним — не просто стоять рядом. Об этом подробнее в модуле о джамаате.",
                "Ният для тайаммума и гусля тоже обязателен — связь всех актов поклонения с осознанностью. Та же логика применяется к намазу.",
                "Произнесение нията тихо на родном языке некоторые учёные рекомендуют для ясности; это не единогласный фард, а усиление намерения.",
                "Ният отличается от сомнения: если вы не знаете, какой намаз читаете, остановитесь и уточните в уме до такбира.",
                "Восьмой шарут завершает картину подготовки: тело, одежда, место, вуду, аурат, время, кибла — и намерение связывает всё в акт поклонения.",
            ],
            "hadithEvidence": {"text": "«Поистине, дела только по намерениям» — приводится в «Сахих аль-Бухари». Проверьте точный текст.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Ният в сердце — восьмой шарут. Без него намаз недействителен.",
            "practice": "Перед следующим намазом несколько секунд в тишине сформулируйте в сердце, какой намаз совершаете.",
            "importantNote": "Черновик. Голосовой ният — рекомендация части учёных.",
            "commonMistake": "Начинать намаз рассеянно, не зная, какой именно намаз читаете.",
            "remember": "Ният в сердце до такбира — восьмой шарут.",
            "assignment": {"text": "Пропишите ният для фаджра и зухра своими словами (не обязательно на арабском)."},
            "reviewQuestions": [
                {"id": "intention_niyyah_rq1", "type": "single", "question": "Ният формируется", "options": ["до такбира", "после салама", "в суджуде"], "answer": "до такбира"},
                {"id": "intention_niyyah_rq2", "type": "true_false", "question": "Ният — восьмой шарут.", "options": ["Верно", "Неверно"], "answer": "Верно"},
                {"id": "intention_niyyah_rq3", "type": "single", "question": "Основной хадис о нияте в", "options": ["Бухари", "не указан", "Табарани"], "answer": "Бухари"},
            ],
            "summary": "Ният — восьмой шарут: намерение в сердце до такбира совершить конкретный намаз. Без нията молитва недействительна. Муктади намеревается следовать за имамом.",
        },
        en={
            "lessonObjective": "Understand the role of intention (niyyah) in Salah.",
            "introduction": "The eighth shurut is niyyah in the heart to perform this specific prayer.",
            "mainText": [
                "Niyyah is the heart's decision to perform this fard or sunnah now. It need not be spoken aloud; awareness is key. The hadith 'Actions are only by intentions' is central.",
                "Niyyah is formed before the opening takbir. Starting without it invalidates Salah. Distraction before prayer weakens niyyah.",
                "Intend the specific prayer: two rak'ahs of Fajr, four of Dhuhr, etc. Qada requires intention of qada.",
                "Following an imam requires intention to follow, not merely stand nearby (module 11).",
                "Niyyah is also required for tayammum and ghusl — worship acts need awareness.",
                "Some scholars recommend quiet verbal niyyah for clarity; not unanimous fard.",
                "Doubt about which prayer you are performing should be resolved before takbir.",
                "The eighth shurut completes preparation: purity, time, qiblah, and intention unite the act.",
            ],
            "hadithEvidence": {"text": "'Actions are only by intentions' in Sahih al-Bukhari. Verify wording.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Niyyah in the heart is the eighth shurut.",
            "practice": "Before next Salah silently form intention for which prayer you perform.",
            "importantNote": "Draft. Spoken niyyah is recommended by some, not all scholars.",
            "commonMistake": "Starting Salah distracted without knowing which prayer it is.",
            "remember": "Niyyah in heart before takbir — eighth shurut.",
            "assignment": {"text": "Write niyyah for Fajr and Dhuhr in your own words."},
            "reviewQuestions": [
                {"id": "intention_niyyah_rq1", "type": "single", "question": "Niyyah is formed", "options": ["before takbir", "after salam", "in sujud"], "answer": "before takbir"},
                {"id": "intention_niyyah_rq2", "type": "true_false", "question": "Niyyah is the eighth shurut.", "options": ["True", "False"], "answer": "True"},
                {"id": "intention_niyyah_rq3", "type": "single", "question": "Main hadith on niyyah in", "options": ["Bukhari", "unspecified", "Tabarani"], "answer": "Bukhari"},
            ],
            "summary": "Niyyah is the eighth shurut before takbir for a specific prayer. Without it Salah is invalid.",
        },
        tg={
            "lessonObjective": "Нақши ният дар намоз.",
            "introduction": "Шарти ҳаштум — ният дар дил.",
            "mainText": [
                "Ният қарори дил аст: ин фарз ё суннатро адо мекунам. Ҳадис «Амалҳо бо ниятҳо» асос аст.",
                "Пеш аз такбири таҳрим ният лозим аст. Бе он намоз ботил.",
                "Нияти мушаххас: 2 ракати фаҷр, 4 ракати зуҳр. Қазо нияти қазо мехоҳад.",
                "Пайрави имом нияти пайравӣ мехоҳад.",
                "Ният барои тайаммум ва ғусл низ вожиб аст.",
                "Баъзе уламо нияти овозӣ тавсия мекунанд.",
                "Шубҳаро пеш аз такбир бартараф кунед.",
                "Ният ҳамаи омодагиро муттаҳид мекунад.",
            ],
            "hadithEvidence": {"text": "«Амалҳо бо ниятҳо» дар Бухорӣ.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Ният дар дил шарти ҳаштум аст.",
            "practice": "Пеш аз намози навбатӣ ниятро дар дил тайёр кунед.",
            "importantNote": "Қоралама.",
            "commonMistake": "Оғоз бе нияти мушаххас.",
            "remember": "Ният пеш аз такбир.",
            "assignment": {"text": "Нияти фаҷр ва зуҳрро нависед."},
            "reviewQuestions": [
                {"id": "intention_niyyah_rq1", "type": "single", "question": "Ният", "options": ["пеш аз такбир", "пас аз салом", "дар саҷда"], "answer": "пеш аз такбир"},
                {"id": "intention_niyyah_rq2", "type": "true_false", "question": "Ният шарти ҳаштум.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
                {"id": "intention_niyyah_rq3", "type": "single", "question": "Ҳадис дар", "options": ["Бухорӣ", "номаълум", "Табаронӣ"], "answer": "Бухорӣ"},
            ],
            "summary": "Ният шарти ҳаштум пеш аз такбир аст.",
        },
        uz={
            "lessonObjective": "Namozdagi niyat roli.",
            "introduction": "Sakkizinchi shart — qalbdagi niyat.",
            "mainText": [
                "Niyat qalb qarori: bu farz yoki sunnani ado etaman. «Amallar niyatlarga ko'ra» hadisi asosi.",
                "Tahrim takbiridan oldin niyat kerak. Niyatsiz namoz batil.",
                "Aniq niyat: 2 rakat fajr, 4 rakat zuhr. Qazoda qazo niyati.",
                "Imomga ergashishda ergashish niyati.",
                "Tayammum va g'uslda ham niyat farz.",
                "Ba'zi ulamolar ovozli niyat tavsiya qiladi.",
                "Shubhani takbirdan oldin hal qiling.",
                "Niyat barcha tayyorgarlikni birlashtiradi.",
            ],
            "hadithEvidence": {"text": "«Amallar niyatlarga ko'ra» Buxoriyda.", "sourceVerificationRequired": True},
            "fiqhHanafi": "Qalbdagi niyat sakkizinchi shart.",
            "practice": "Keyingi namozdan oldin qalbingizda niyat qiling.",
            "importantNote": "Qoralama.",
            "commonMistake": "Aniq niyatsiz boshlash.",
            "remember": "Niyat takbirdan oldin.",
            "assignment": {"text": "Fajr va zuhr niyatini yozing."},
            "reviewQuestions": [
                {"id": "intention_niyyah_rq1", "type": "single", "question": "Niyat qachon", "options": ["takbirdan oldin", "salomdan keyin", "sajdada"], "answer": "takbirdan oldin"},
                {"id": "intention_niyyah_rq2", "type": "true_false", "question": "Niyat sakkizinchi shart.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
                {"id": "intention_niyyah_rq3", "type": "single", "question": "Hadis", "options": ["Buxoriy", "ko'rsatilmagan", "Tabaroniy"], "answer": "Buxoriy"},
            ],
            "summary": "Niyat sakkizinchi shart — takbirdan oldin.",
        },
    ),
}

MODULE_SUMMARY_CONTENT: dict[str, dict[str, Any]] = {
    "ru": {
        "title": "Итог модуля: Подготовка к намазу",
        "blocks": [
            {"id": "prep_summary__recap", "type": "moduleSummary", "title": "Краткое повторение", "text": "Вы изучили восемь шарут, время пяти намазов, запретные времена для нафля, чистоту тела, одежды и места, аурат, киблу и ният."},
            {"id": "prep_summary__checklist", "type": "checklist", "title": "Чек-лист навыков (9 пунктов)", "items": [
                "Перечисляю восемь шарут намаза",
                "Знаю границы времени пяти намазов",
                "Различаю запретные времена для нафля и правила фарда/каза",
                "Понимаю необходимость вуду и гусля для тела",
                "Проверяю чистоту одежды перед намазом",
                "Готовлю чистое место и коврик",
                "Знаю аурат мужчины и женщины в намазе",
                "Умею определить киблу",
                "Формирую ният до такбира",
            ]},
            {"id": "prep_summary__selfcheck", "type": "reviewQuestions", "title": "Самопроверка (12 вопросов)", "questions": [
                {"id": "m2_q1", "type": "single", "question": "Сколько шарут у намаза?", "options": ["8", "5", "10"], "answer": "8"},
                {"id": "m2_q2", "type": "true_false", "question": "Фаджр длится до восхода солнца.", "options": ["Верно", "Неверно"], "answer": "Верно"},
                {"id": "m2_q3", "type": "multiple", "question": "Выберите шарут", "options": ["Вуду", "Руку", "Ният", "Салам"], "answers": ["Вуду", "Ният"]},
                {"id": "m2_q4", "type": "single", "question": "Запретные времена в основном касаются", "options": ["нафля", "фарда всегда", "только джума"], "answer": "нафля"},
                {"id": "m2_q5", "type": "matching", "question": "Сопоставьте", "options": ["Тело-вуду", "Одежда-наджаса", "Место-коврик"], "answers": ["Тело-вуду", "Одежда-наджаса", "Место-коврик"]},
                {"id": "m2_q6", "type": "single", "question": "Аурат мужчины в намазе", "options": ["пупок–колени", "всё тело", "только голова"], "answer": "пупок–колени"},
                {"id": "m2_q7", "type": "true_false", "question": "Кибла — направление на Каабу.", "options": ["Верно", "Неверно"], "answer": "Верно"},
                {"id": "m2_q8", "type": "single", "question": "Ният формируется", "options": ["до такбира", "после Фатихи", "в суджуде"], "answer": "до такбира"},
                {"id": "m2_q9", "type": "multiple", "question": "Что портит вуду (общее)", "options": ["Моча", "Улыбка в намазе", "Сон лёжа", "Дуа"], "answers": ["Моча", "Сон лёжа"]},
                {"id": "m2_q10", "type": "single", "question": "Чистота места — шарут номер", "options": ["3", "6", "1"], "answer": "3"},
                {"id": "m2_q11", "type": "true_false", "question": "Шарут отсутствие не исправляется садждой саhв.", "options": ["Верно", "Неверно"], "answer": "Верно"},
                {"id": "m2_q12", "type": "single", "question": "Следующий модуль о", "options": ["вуду", "такбире", "джума"], "answer": "вуду"},
            ]},
            {"id": "prep_summary__assignment", "type": "practice", "title": "Практическое задание модуля", "text": "Перед пятью намазами одного дня пройдите полный чек-лист шарут и запишите, что было сложнее всего. Обсудите с наставником один спорный вопрос из модуля."},
        ],
    },
    "en": {
        "title": "Module summary: Preparing for Salah",
        "blocks": [
            {"id": "prep_summary__recap", "type": "moduleSummary", "title": "Brief recap", "text": "You studied eight shurut, prayer times, forbidden times for nafl, bodily, clothing and place purity, awrah, qiblah, and niyyah."},
            {"id": "prep_summary__checklist", "type": "checklist", "title": "Skills checklist (9 items)", "items": [
                "I can list the eight shurut",
                "I know boundaries of the five prayer times",
                "I distinguish nafl forbidden times from fard/qada rules",
                "I understand wudu and ghusl for the body",
                "I check clothing purity before Salah",
                "I prepare a clean place and rug",
                "I know men's and women's awrah in Salah",
                "I can find qiblah",
                "I form niyyah before takbir",
            ]},
            {"id": "prep_summary__selfcheck", "type": "reviewQuestions", "title": "Self-check (12 questions)", "questions": [
                {"id": "m2_q1", "type": "single", "question": "How many shurut?", "options": ["8", "5", "10"], "answer": "8"},
                {"id": "m2_q2", "type": "true_false", "question": "Fajr lasts until sunrise.", "options": ["True", "False"], "answer": "True"},
                {"id": "m2_q3", "type": "multiple", "question": "Select shurut", "options": ["Wudu", "Ruku", "Niyyah", "Salam"], "answers": ["Wudu", "Niyyah"]},
                {"id": "m2_q4", "type": "single", "question": "Forbidden times mainly concern", "options": ["nafl", "fard always", "only Jumu'ah"], "answer": "nafl"},
                {"id": "m2_q5", "type": "matching", "question": "Match", "options": ["Body-wudu", "Clothes-najasah", "Place-rug"], "answers": ["Body-wudu", "Clothes-najasah", "Place-rug"]},
                {"id": "m2_q6", "type": "single", "question": "Men's awrah", "options": ["navel–knees", "whole body", "head only"], "answer": "navel–knees"},
                {"id": "m2_q7", "type": "true_false", "question": "Qiblah is toward the Ka'bah.", "options": ["True", "False"], "answer": "True"},
                {"id": "m2_q8", "type": "single", "question": "Niyyah is formed", "options": ["before takbir", "after Fatiha", "in sujud"], "answer": "before takbir"},
                {"id": "m2_q9", "type": "multiple", "question": "What breaks wudu (general)", "options": ["Urine", "Smiling in Salah", "Sleeping lying", "Dua"], "answers": ["Urine", "Sleeping lying"]},
                {"id": "m2_q10", "type": "single", "question": "Place purity is shurut number", "options": ["3", "6", "1"], "answer": "3"},
                {"id": "m2_q11", "type": "true_false", "question": "Missing shurut is not fixed by sajdah sahw.", "options": ["True", "False"], "answer": "True"},
                {"id": "m2_q12", "type": "single", "question": "Next module is about", "options": ["wudu", "takbir", "Jumu'ah"], "answer": "wudu"},
            ]},
            {"id": "prep_summary__assignment", "type": "practice", "title": "Module practical assignment", "text": "For one day's five prayers run the full shurut checklist and note what was hardest. Discuss one disputed point with a teacher."},
        ],
    },
    "tg": {
        "title": "Хулосаи модул: Омодагӣ ба намоз",
        "blocks": [
            {"id": "prep_summary__recap", "type": "moduleSummary", "title": "Такрори мухтасар", "text": "Ҳашт шарут, вақт, вақти манъ, покизагии бадан, либос, ҷой, аврат, қибла ва ният омӯхта шуд."},
            {"id": "prep_summary__checklist", "type": "checklist", "title": "Чек-лист (9)", "items": [
                "Ҳашт шарутро мегӯям", "Вақти панҷ намоз", "Фарқи манъи нафл", "Вуду/ғусл", "Либоси пок", "Ҷойи пок", "Аврат", "Қибла", "Ният пеш аз такбир",
            ]},
            {"id": "prep_summary__selfcheck", "type": "reviewQuestions", "title": "Худсанҷӣ (12)", "questions": [
                {"id": "m2_q1", "type": "single", "question": "Чанд шарут?", "options": ["8", "5", "10"], "answer": "8"},
                {"id": "m2_q2", "type": "true_false", "question": "Фаҷр то тулӯ.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
                {"id": "m2_q3", "type": "multiple", "question": "Шарут", "options": ["Вуду", "Рукуъ", "Ният", "Салом"], "answers": ["Вуду", "Ният"]},
                {"id": "m2_q4", "type": "single", "question": "Вақти манъ барои", "options": ["нафл", "ҳамеша фарз", "ҷумъа"], "answer": "нафл"},
                {"id": "m2_q5", "type": "matching", "question": "Мутобиқ", "options": ["Бадан-вуду", "Либос-наҷосат", "Ҷой-коврик"], "answers": ["Бадан-вуду", "Либос-наҷосат", "Ҷой-коврик"]},
                {"id": "m2_q6", "type": "single", "question": "Аврати мард", "options": ["ном–занӯ", "ҳама", "сар"], "answer": "ном–занӯ"},
                {"id": "m2_q7", "type": "true_false", "question": "Қибла ба Каъба.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
                {"id": "m2_q8", "type": "single", "question": "Ният", "options": ["пеш аз такбир", "пас аз Фотиҳа", "саҷда"], "answer": "пеш аз такбир"},
                {"id": "m2_q9", "type": "multiple", "question": "Вудуро батил мекунад", "options": ["Ихроҷ", "Табассум", "Хоби хобида", "Дуо"], "answers": ["Ихроҷ", "Хоби хобида"]},
                {"id": "m2_q10", "type": "single", "question": "Ҷой шарти", "options": ["3", "6", "1"], "answer": "3"},
                {"id": "m2_q11", "type": "true_false", "question": "Камомади шарут бо саҳв ислоҳ намешавад.", "options": ["Дуруст", "Нодуруст"], "answer": "Дуруст"},
                {"id": "m2_q12", "type": "single", "question": "Модули навбатӣ", "options": ["вуду", "такбир", "ҷумъа"], "answer": "вуду"},
            ]},
            {"id": "prep_summary__assignment", "type": "practice", "title": "Вазифаи модул", "text": "Як рӯз панҷ намоз чек-листи шарутро гузаронед ва як саволро бо устод мубоҳиса кунед."},
        ],
    },
    "uz": {
        "title": "Modul xulosasi: Namozga tayyorgarlik",
        "blocks": [
            {"id": "prep_summary__recap", "type": "moduleSummary", "title": "Qisqa takror", "text": "Sakkiz shart, vaqt, taqiqlangan vaqtlar, tana, kiyim, joy tozaligi, avrat, qibla va niyat o'rganildi."},
            {"id": "prep_summary__checklist", "type": "checklist", "title": "Ro'yxat (9)", "items": [
                "Sakkiz shartni sanayman", "Besh vaqt chegarasi", "Nafl taqiqi farqi", "Vudu/g'usl", "Toza kiyim", "Toza joy", "Avrat", "Qibla", "Takbirdan oldin niyat",
            ]},
            {"id": "prep_summary__selfcheck", "type": "reviewQuestions", "title": "O'z-o'zini tekshirish (12)", "questions": [
                {"id": "m2_q1", "type": "single", "question": "Nechta shart?", "options": ["8", "5", "10"], "answer": "8"},
                {"id": "m2_q2", "type": "true_false", "question": "Fajr quyosh chiqishigacha.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
                {"id": "m2_q3", "type": "multiple", "question": "Shart", "options": ["Vudu", "Ruku", "Niyat", "Salom"], "answers": ["Vudu", "Niyat"]},
                {"id": "m2_q4", "type": "single", "question": "Taqiqlangan vaqt", "options": ["nafl", "har doim farz", "juma"], "answer": "nafl"},
                {"id": "m2_q5", "type": "matching", "question": "Moslashtiring", "options": ["Tana-vudu", "Kiyim-najosat", "Joy-gilam"], "answers": ["Tana-vudu", "Kiyim-najosat", "Joy-gilam"]},
                {"id": "m2_q6", "type": "single", "question": "Erkak avrati", "options": ["kindik–tizza", "butun", "bosh"], "answer": "kindik–tizza"},
                {"id": "m2_q7", "type": "true_false", "question": "Qibla Ka'baga.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
                {"id": "m2_q8", "type": "single", "question": "Niyat", "options": ["takbirdan oldin", "Fotiha keyin", "sajda"], "answer": "takbirdan oldin"},
                {"id": "m2_q9", "type": "multiple", "question": "Vuduni buzadi", "options": ["Siydik", "Tabassum", "Yotib uxlash", "Duo"], "answers": ["Siydik", "Yotib uxlash"]},
                {"id": "m2_q10", "type": "single", "question": "Joy sharti", "options": ["3", "6", "1"], "answer": "3"},
                {"id": "m2_q11", "type": "true_false", "question": "Shart yetishmovchiligi sajda sahv bilan tuzatilmaydi.", "options": ["To'g'ri", "Noto'g'ri"], "answer": "To'g'ri"},
                {"id": "m2_q12", "type": "single", "question": "Keyingi modul", "options": ["tahorat", "takbir", "juma"], "answer": "tahorat"},
            ]},
            {"id": "prep_summary__assignment", "type": "practice", "title": "Modul topshirig'i", "text": "Bir kunda beshta namoz uchun to'liq shartlar ro'yxatidan o'ting va bir savolni ustoz bilan muhokama qiling."},
        ],
    },
}

LESSON_IDS: tuple[str, ...] = (
    "validity_conditions_of_prayer",
    "prayer_times",
    "forbidden_times",
    "body_purity",
    "clothing_purity",
    "place_purity",
    "awrah",
    "qibla",
    "intention_niyyah",
)
