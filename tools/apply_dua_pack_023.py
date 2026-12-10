#!/usr/bin/env python3
"""Apply DUA-PACK-023: nature, protection, and repentance catalog wrappers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

CATALOG_TITLES = {
    "ru": {
        "thunder_lightning": "При громе и молнии",
        "new_moon": "При появлении нового месяца",
        "from_shaytan": "Защита от шайтана",
        "from_evil_eye": "Защита от сглаза",
        "from_sorcery": "Защита от колдовства",
        "from_harm": "Защита от вреда",
        "protect_children": "Защита детей",
        "protect_property": "Защита имущества",
        "istighfar": "Истигфар",
        "forgiveness_sins": "Просьба о прощении грехов",
    },
    "tg": {
        "thunder_lightning": "Ҳангоми раъду барқ",
        "new_moon": "Ҳангоми дидани моҳи нав",
        "from_shaytan": "Паноҳ аз шайтон",
        "from_evil_eye": "Паноҳ аз чашми бад",
        "from_sorcery": "Паноҳ аз сеҳру ҷоду",
        "from_harm": "Паноҳ аз зарар",
        "protect_children": "Ҳифзи фарзандон",
        "protect_property": "Ҳифзи молу мулк",
        "istighfar": "Истиғфор",
        "forgiveness_sins": "Дархости омурзиши гуноҳон",
    },
    "uz": {
        "thunder_lightning": "Momaqaldiroq va chaqmoq paytida",
        "new_moon": "Yangi oy ko‘ringanda",
        "from_shaytan": "Shaytondan himoyalanish",
        "from_evil_eye": "Ko‘z tegishidan himoyalanish",
        "from_sorcery": "Sehr-jodudan himoyalanish",
        "from_harm": "Zarardan himoyalanish",
        "protect_children": "Bolalarni himoya qilish",
        "protect_property": "Mol-mulkni himoya qilish",
        "istighfar": "Istig‘for",
        "forgiveness_sins": "Gunohlarni mag‘firat qilishni so‘rash",
    },
    "en": {
        "thunder_lightning": "During thunder and lightning",
        "new_moon": "Upon sighting the new moon",
        "from_shaytan": "Protection from Satan",
        "from_evil_eye": "Protection from the evil eye",
        "from_sorcery": "Protection from sorcery",
        "from_harm": "Protection from harm",
        "protect_children": "Protection of children",
        "protect_property": "Protection of property",
        "istighfar": "Seeking forgiveness",
        "forgiveness_sins": "Asking forgiveness for sins",
    },
}

THUNDER_ARABIC = (
    "سُبْحَانَ الَّذِي يُسَبِّحُ الرَّعْدُ بِحَمْدِهِ، "
    "وَالْمَلَائِكَةُ مِنْ خِيفَتِهِ"
)
THUNDER_TRANSLITERATION = (
    "Subhanalladhi yusabbihur-ra‘du bihamdihi wal-mala’ikatu min khifatih."
)
THUNDER_TRANSLATION = {
    "ru": "Пречист Тот, Кого гром прославляет хвалой, и ангелы — из страха перед Ним.",
    "tg": "Пок аст Он Зоте, ки раъд Ӯро бо ситоиш тасбеҳ мегӯяд ва фариштагон аз тарси Ӯ.",
    "uz": "Momaqaldiroq Uni hamd bilan poklab yod etadigan, farishtalar esa Undan qo‘rqadigan Zot barcha nuqsonlardan pokdir.",
    "en": "Glory is to Him whom thunder glorifies with praise, and the angels out of fear of Him.",
}
THUNDER_SOURCE = {
    "ru": "Передано от ‘Абдуллаха ибн аз-Зубайра رضي الله عنهما, аль-Муватта имама Малика; сообщение маукуф",
    "tg": "Аз ‘Абдуллоҳ ибни аз-Зубайр رضي الله عنهما ривоят шуда, ал-Муваттаи имоми Молик; матни мавқуф",
    "uz": "Abdulloh ibn az-Zubayr رضي الله عنهما rivoyati, imom Molikning al-Muvatta’si; mawquf matn",
    "en": "Reported from ‘Abdullah ibn az-Zubayr رضي الله عنهما, al-Muwatta of Imam Malik; mawquf report",
}
THUNDER_NOTES = {
    "ru": (
        "Передано от ‘Абдуллаха ибн аз-Зубайра как слова сподвижника (маукуф), "
        "а не как достоверный марфу‘-хадис Пророка ﷺ. "
        "При грозе соблюдайте реальные меры безопасности; дуа не заменяет укрытие и правила поведения при грозе."
    ),
    "tg": (
        "Аз ‘Абдуллоҳ ибни аз-Зубайр ҳамчун сухани саҳобӣ (мавқуф) ривоят шуда, "
        "на ҳамчун марфу‘-ҳадиси достоверии Пайғамбар ﷺ. "
        "Дар тундбод чораҳои бехатарии воқеиро риоя кунед; дуо паноҳ ва қоидаҳои рафтор дар тундбодро иваз намекунад."
    ),
    "uz": (
        "Abdulloh ibn az-Zubayr so‘zlari sifatida (mawquf) rivoyat qilingan, "
        "Payg‘ambar ﷺning sahih marfu‘ hadisi sifatida emas. "
        "Momaqaldiroqda haqiqiy xavfsizlik choralariga rioya qiling; duo momaqaldiroqda panoh va xulq-qoidalar o‘rnini bosmaydi."
    ),
    "en": (
        "Reported from ‘Abdullah ibn az-Zubayr as the words of a companion (mawquf), "
        "not as an authentic marfu‘ prophetic hadith. "
        "During storms, observe real safety measures; supplication does not replace shelter and storm safety rules."
    ),
}

NEW_MOON_ARABIC = (
    "اللَّهُمَّ أَهِلَّهُ عَلَيْنَا بِالْأَمْنِ وَالْإِيمَانِ، وَالسَّلَامَةِ وَالْإِسْلَامِ، "
    "وَالتَّوْفِيقِ لِمَا تُحِبُّ وَتَرْضَى، رَبُّنَا وَرَبُّكَ اللَّهُ"
)
NEW_MOON_TRANSLITERATION = (
    "Allahumma ahillahu ‘alayna bil-amni wal-iman, was-salamati wal-Islam, "
    "wat-tawfiqi lima tuhibbu wa tarda. Rabbuna wa rabbukallah."
)
NEW_MOON_TRANSLATION = {
    "ru": (
        "О Аллах, яви этот месяц над нами с безопасностью и верой, благополучием и исламом, "
        "а также с содействием в том, что Ты любишь и чем доволен. Наш Господь и твой Господь — Аллах."
    ),
    "tg": (
        "Эй Аллоҳ, ин моҳро бар мо бо амнияту имон, саломативу ислом ва тавфиқ ба он чи дӯст медорӣ "
        "ва аз он розӣ ҳастӣ, падидор гардон. Парвардигори мо ва Парвардигори ту Аллоҳ аст."
    ),
    "uz": (
        "Ey Alloh, bu oyni bizga omonlik va iymon, salomatlik va Islom hamda O‘zing sevadigan va rozi bo‘ladigan "
        "ishlarga muvaffaqiyat bilan keltirgin. Bizning ham, sening ham Robbing Allohdir."
    ),
    "en": (
        "O Allah, bring this moon upon us with security and faith, safety and Islam, "
        "and success in what You love and are pleased with. Our Lord and your Lord is Allah."
    ),
}
NEW_MOON_SOURCE = {
    "ru": "Хадис Тальхи ибн ‘Убайдуллаха رضي الله عنه, ат-Тирмизи; сохранить принятую редакцией оценку источника",
    "tg": "Ҳадиси Талҳа ибни ‘Убайдуллоҳ رضي الله عنه, ат-Тирмизӣ; баҳоди муҳаррир нигоҳ дошта шавад",
    "uz": "Talha ibn Ubaydulloh رضي الله عنه hadisi, at-Tirmiziy; muharrir bahosi saqlansin",
    "en": "Hadith of Talhah ibn ‘Ubaydullah رضي الله عنه, at-Tirmidhi; preserve the editor-approved grading",
}
NEW_MOON_NOTES = {
    "ru": "Обращение направлено Аллаху, а не Луне. Не смешивать с дуа начала месяца Рамадан.",
    "tg": "Муроҷиат ба Аллоҳ аст, на ба Моҳ. Бо дуои оғози моҳи Рамазон омехта нашавад.",
    "uz": "Murojaat Oyga emas, Allohga qilinadi. Ramazon oyining boshlanish duosi bilan aralashtirilmasin.",
    "en": "The supplication is addressed to Allah, not to the moon. Do not mix it with the Ramadan month-opening supplication.",
}

FROM_SHAYTAN_NOTES = {
    "ru": "Использовать только установленные аяты, дуа и азкары. Не добавлять амулеты, неизвестные формулы и суеверные действия.",
    "tg": "Танҳо оятҳо, дуоҳо ва азкори собитшударо истифода баред. Тӯмор, ибораҳои номаълум ва амалҳои хурофиро илова накунед.",
    "uz": "Faqat sobit oyatlar, duolar va zikrlardan foydalaning. Tumorlar, noma’lum iboralar va xurofiy amallarni qo‘shmang.",
    "en": "Use only established verses, supplications and remembrances. Do not add amulets, unknown formulas or superstitious practices.",
}

FROM_EVIL_EYE_NOTES = {
    "ru": (
        "Ислам признаёт существование сглаза. Нельзя объявлять любой симптом результатом сглаза без основания. "
        "Медицинское обследование и лечение не противоречат дуа. Запрещено обращаться к колдунам и гадателям. "
        "Использовать только установленные аяты, дозволенную рукъю и достоверные дуа."
    ),
    "tg": (
        "Ислом вуҷуди чашми бадро эътироф мекунад. Набояд ҳар аломатро бе асос натиҷаи чашми бад эълон кард. "
        "Тафтиши табиб ва табобат ба дуо зид нест. Муроҷиат ба сеҳргарон ва фолбинон манъ аст. "
        "Танҳо оятҳои собит, руқяи ҷоиз ва дуоҳои достоверро истифода баред."
    ),
    "uz": (
        "Islom ko‘z tegishini tan oladi. Har qanday alomatni asossiz ko‘z tegishi natijasi deb e’lon qilish mumkin emas. "
        "Tibbiy tekshiruv va davolash duoga zid emas. Sehrgarlar va folbinlarga murojaat qilish taqiqlangan. "
        "Faqat sobit oyatlar, ruxsat etilgan rukya va ishonchli duolardan foydalaning."
    ),
    "en": (
        "Islam acknowledges the evil eye. Do not declare every symptom to be caused by the evil eye without evidence. "
        "Medical examination and treatment do not contradict supplication. It is forbidden to consult sorcerers and fortune-tellers. "
        "Use only established verses, lawful ruqyah and authentic supplications."
    ),
}

FROM_SORCERY_NOTES = {
    "ru": (
        "Карточка не подтверждает наличие колдовства у конкретного человека. "
        "Тревога, бессонница, боли, судороги и другие симптомы требуют медицинской оценки. "
        "Запрещено обращаться к колдунам, гадалкам и людям, использующим неизвестные символы. "
        "Запрещены амулеты и непонятные заклинания."
    ),
    "tg": (
        "Ин карточка вуҷуди сеҳр ё ҷоду дар як шахси муайянро тасдиқ намекунад. "
        "Изтироб, беҳавфии хоб, дард, судорога ва дигар аломатҳо ба арзёбии табиб ниёз доранд. "
        "Муроҷиат ба сеҳргарон, фолбинон ва одамоне, ки рамзҳои номаълум истифода мебаранд, манъ аст. "
        "Тӯмор ва закамҳои номафҳум манъанд."
    ),
    "uz": (
        "Bu kartochka aniq bir kishida sehr-jodu borligini tasdiqlamaydi. "
        "Xavotir, uyqusizlik, og‘riq, tutqanoq va boshqa alomatlar tibbiy baholashni talab qiladi. "
        "Sehrgarlar, folbinlar va noma’lum ramzlardan foydalanadigan odamlarga murojaat qilish taqiqlangan. "
        "Tumorlar va tushunarsiz sehr iboralari taqiqlangan."
    ),
    "en": (
        "This card does not confirm sorcery in any specific person. "
        "Anxiety, insomnia, pain, convulsions and other symptoms require medical assessment. "
        "It is forbidden to consult sorcerers, fortune-tellers or people who use unknown symbols. "
        "Amulets and incomprehensible incantations are forbidden."
    ),
}

FROM_HARM_NOTES = {
    "ru": (
        "Контекстный вход к установленной утренней и вечерней формуле защиты от вреда. "
        "Повторение три раза сохраняется в исходной карточке. Дуа не заменяет меры безопасности и не обещает абсолютную неуязвимость."
    ),
    "tg": (
        "Воридшавии контекстӣ ба формулаи собитшудаи ҳифз аз зарар барои субҳ ва шом. "
        "Такрори се маротиба дар карточкаи аслӣ нигоҳ дошта мешавад. Дуо чораҳои бехатариро иваз намекунад ва беҳисоб муҳофизатро ваъда намедиҳад."
    ),
    "uz": (
        "Ertalab va kechqurun zarardan himoya duosiga kontekstli kirish. "
        "Uch marta takror asl kartochkada saqlanadi. Duo xavfsizlik choralarining o‘rnini bosmaydi va mutlaq darmonsizlik va’da qilmaydi."
    ),
    "en": (
        "A contextual entry to the established morning and evening protection-from-harm formula. "
        "The three-time repetition remains in the source card. Supplication does not replace safety measures or promise absolute invulnerability."
    ),
}

PROTECT_CHILDREN_NOTES = {
    "ru": (
        "Дуа читается вместе с реальными мерами защиты ребёнка. "
        "Она не заменяет лечение, вакцинацию, присмотр и безопасную среду. "
        "Нельзя обвинять конкретного человека в сглазе без доказательства. "
        "Формула передана в двойственном числе для аль-Хасана и аль-Хусайна."
    ),
    "tg": (
        "Дуо бо чораҳои воқеии ҳифзи кӯдак хонда мешавад. "
        "Он табобат, ваксинатсия, назорат ва муҳити бехатариро иваз намекунад. "
        "Бе далил наметавон як шахси муайянро дар чашми бад айбдор кард. "
        "Ибора барои al-Hasan ва al-Husayn ба шакли ҷамъи ду гуфта шудааст."
    ),
    "uz": (
        "Duo bolani himoya qilishning haqiqiy choralari bilan o‘qiladi. "
        "U davolash, emlash, nazorat va xavfsiz muhitning o‘rnini bosmaydi. "
        "Dalilsiz aniq bir odamni ko‘z tegishida ayblab bo‘lmaydi. "
        "Ibora al-Hasan va al-Husayn uchun ikki lik shaklida rivoyat qilingan."
    ),
    "en": (
        "The supplication is recited together with real measures to protect the child. "
        "It does not replace treatment, vaccination, supervision or a safe environment. "
        "Do not accuse a specific person of the evil eye without evidence. "
        "The wording is in the dual form as reported for al-Hasan and al-Husayn."
    ),
}

PROTECT_PROPERTY_NOTES = {
    "ru": "Дуа не отменяет необходимость запирать имущество, соблюдать пожарную безопасность, выполнять условия хранения и использовать законные средства защиты.",
    "tg": "Дуо зарурати қулф кардани молу мулк, риояи бехатарии сӯхтор, шартҳои нигоҳдорӣ ва истифодаи воситаҳои қонунии муҳофизатро бекор намекунад.",
    "uz": "Duo mol-mulkni qulflash, yong‘in xavfsizligiga rioya qilish, saqlash shartlarini bajarish va qonuniy himoya vositalaridan foydalanish zaruratini bekor qilmaydi.",
    "en": "Supplication does not remove the need to secure property, observe fire safety, follow storage requirements and use lawful protective measures.",
}

ISTIGHFAR_NOTES = {
    "ru": (
        "Истигфар включает просьбу Аллаха о прощении. Искреннее покаяние также требует прекращения греха, "
        "сожаления, намерения не возвращаться к нему и восстановления нарушенных прав людей. "
        "Карточка `after_prayer_istighfar` относится к контексту сразу после обязательного намаза."
    ),
    "tg": (
        "Истиғфор дархости омурзиш аз Аллоҳ аст. Тавбаи самимӣ ҳамчунин тарки гуноҳ, пушаймонӣ, "
        "нияти бознагаштан ба он ва барқарор кардани ҳуқуқи поймолшудаи мардумро талаб мекунад. "
        "Карточкаи `after_prayer_istighfar` ба контексти баъд аз намози фарзӣ тааллуқ дорад."
    ),
    "uz": (
        "Istig‘for Allohdan mag‘firat so‘rashdir. Samimiy tavba gunohni tark etish, pushaymon bo‘lish, "
        "unga qaytmaslikka ahd qilish va buzilgan inson huquqlarini tiklashni ham talab qiladi. "
        "`after_prayer_istighfar` kartochkasi farz namozdan keyingi kontekstga tegishli."
    ),
    "en": (
        "Istighfar is asking Allah for forgiveness. Sincere repentance also requires leaving the sin, regretting it, "
        "intending not to return to it and restoring violated human rights. "
        "The `after_prayer_istighfar` card belongs to the context immediately after the obligatory prayer."
    ),
}

FORGIVENESS_SINS_NOTES = {
    "ru": (
        "Прощение просится у Аллаха. Нарушение прав людей требует возвращения имущества, выплаты долга, "
        "исправления вреда или просьбы о прощении. Словесная дуа не превращает запретное действие в дозволенное. "
        "Некоторые карточки подборки относятся к контексту намаза или ночного пробуждения."
    ),
    "tg": (
        "Омурзиш аз Аллоҳ дархост мешавад. Поймол кардани ҳуқуқи мардум баргардонидани мол, пардохти қарз, "
        "ислоҳи зарар ё дархости омурзишро талаб мекунад. Дуои лафзӣ амали ҳаромро ҳалол намекунад. "
        "Баъзе карточкаҳои маҷмӯа ба контексти намоз ё бедоршавии шабона тааллуқ доранд."
    ),
    "uz": (
        "Mag‘firat Allohdan so‘raladi. Inson huquqlarini buzish mol-mulkni qaytarish, qarzni to‘lash, "
        "zararni tuzatish yoki kechirim so‘rashni talab qiladi. So‘zli duo taqiqlangan amalni ruxsat etilgan qilmaydi. "
        "To‘plamdagi ba’zi kartochkalar namoz yoki tunda uyg‘onish kontekstiga tegishli."
    ),
    "en": (
        "Forgiveness is sought from Allah. Violating people’s rights requires returning property, paying debts, "
        "repairing harm or asking for pardon. Verbal supplication does not turn a forbidden act into something lawful. "
        "Some cards in this collection belong to prayer or night-waking contexts."
    ),
}

FROM_SHAYTAN_ITEMS = [
    "anger_refuge",
    "seeking_refuge_from_self",
    "ayat_al_kursi_after_prayer",
    "sleep_ayat_al_kursi",
    "morning_three_surahs",
    "evening_three_surahs",
    "sleep_three_quls",
    "after_bad_dream",
]

FROM_EVIL_EYE_ITEMS = [
    "children_protection_ibrahim",
    "morning_three_surahs",
    "evening_three_surahs",
    "sleep_three_quls",
    "ruqyah_in_name_of_allah",
    "ruqyah_for_illness",
    "from_harm",
]

FROM_SORCERY_ITEMS = [
    "ayat_al_kursi",
    "morning_three_surahs",
    "evening_three_surahs",
    "sleep_three_quls",
    "last_two_ayahs_baqarah",
    "sleep_last_ayahs_baqarah",
    "ruqyah_in_name_of_allah",
    "from_shaytan",
]

PROTECT_PROPERTY_ITEMS = [
    "entering_home",
    "leaving_home",
    "stopping_place",
    "new_home",
    "from_harm",
]

ISTIGHFAR_ITEMS = [
    "istighfar_3",
    "sayyidul_istighfar",
    "after_prayer_istighfar",
]

FORGIVENESS_SINS_ITEMS = [
    "sayyidul_istighfar",
    "forgiveness_in_prayer",
    "sujud_complete_forgiveness",
    "ruku_sujud_forgiveness",
    "before_salam_tawhid_forgiveness",
    "waking_at_night_dua",
]


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def physical_card(
    card_id: str,
    locale: str,
    arabic: str,
    transliteration: str,
    translation: str,
    source: str,
    notes: str,
    repeat: int = 1,
) -> dict:
    return {
        "id": card_id,
        "status": "available",
        "source": source,
        "notes": notes,
        "repeat": repeat,
        "entries": [
            {
                "arabic": arabic,
                "transliteration": transliteration,
                "translation": translation,
            }
        ],
    }


def reference_card(card_id: str, related_id: str, context: str, notes: str) -> dict:
    return {
        "id": card_id,
        "type": "reference",
        "status": "available",
        "related_dua_id": related_id,
        "context": context,
        "notes": notes,
    }


def collection_card(card_id: str, item_ids: list[str], notes: str) -> dict:
    return {
        "id": card_id,
        "type": "collection",
        "status": "available",
        "item_ids": item_ids,
        "notes": notes,
    }


def create_items() -> None:
    for locale in LOCALES:
        items_dir = ITEMS / locale / "duas/items"

        write_json(
            items_dir / "thunder_lightning.json",
            physical_card(
                "thunder_lightning",
                locale,
                THUNDER_ARABIC,
                THUNDER_TRANSLITERATION,
                THUNDER_TRANSLATION[locale],
                THUNDER_SOURCE[locale],
                THUNDER_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "new_moon.json",
            physical_card(
                "new_moon",
                locale,
                NEW_MOON_ARABIC,
                NEW_MOON_TRANSLITERATION,
                NEW_MOON_TRANSLATION[locale],
                NEW_MOON_SOURCE[locale],
                NEW_MOON_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "from_shaytan.json",
            collection_card(
                "from_shaytan",
                FROM_SHAYTAN_ITEMS,
                FROM_SHAYTAN_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "from_evil_eye.json",
            collection_card(
                "from_evil_eye",
                FROM_EVIL_EYE_ITEMS,
                FROM_EVIL_EYE_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "from_sorcery.json",
            collection_card(
                "from_sorcery",
                FROM_SORCERY_ITEMS,
                FROM_SORCERY_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "from_harm.json",
            reference_card(
                "from_harm",
                "bismillah_protection",
                "protection",
                FROM_HARM_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "protect_children.json",
            reference_card(
                "protect_children",
                "children_protection_ibrahim",
                "protection",
                PROTECT_CHILDREN_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "protect_property.json",
            collection_card(
                "protect_property",
                PROTECT_PROPERTY_ITEMS,
                PROTECT_PROPERTY_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "istighfar.json",
            collection_card(
                "istighfar",
                ISTIGHFAR_ITEMS,
                ISTIGHFAR_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "forgiveness_sins.json",
            collection_card(
                "forgiveness_sins",
                FORGIVENESS_SINS_ITEMS,
                FORGIVENESS_SINS_NOTES[locale],
            ),
        )


def patch_catalog(path: Path) -> None:
    locale = path.parts[-3]
    titles = CATALOG_TITLES[locale]
    data = json.loads(path.read_text(encoding="utf-8"))
    for section in data["sections"]:
        for item in section.get("items", []):
            if item["id"] in titles:
                item["title"] = titles[item["id"]]
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    create_items()
    for locale in LOCALES:
        patch_catalog(ITEMS / locale / "duas/catalog.json")
    print("DUA-PACK-023 applied.")


if __name__ == "__main__":
    main()
