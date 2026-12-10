#!/usr/bin/env python3
"""Apply DUA-PACK-020: waking, wudu, travel cards."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

WAKING_AT_NIGHT = {
    "arabic": (
        "لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، "
        "وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، الْحَمْدُ لِلَّهِ، وَسُبْحَانَ اللَّهِ، "
        "وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ، "
        "اللَّهُمَّ اغْفِرْ لِي"
    ),
    "transliteration": (
        "La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamd, "
        "wa Huwa ‘ala kulli shay’in qadir. Alhamdu lillah, wa subhanallah, "
        "wa la ilaha illallah, wallahu akbar, wa la hawla wa la quwwata illa billah. "
        "Allahummaghfir li."
    ),
    "source": {
        "ru": "Хадис ‘Убады ибн ас-Самита رضي الله عنه, аль-Бухари",
        "tg": "Ҳадиси ‘Убода ибни ас-Сомит رضي الله عنه, ал-Бухорӣ",
        "uz": "Ubada ibn as-Somit رضي الله عنه hadisi, al-Buxoriy",
        "en": "Hadith of ‘Ubadah ibn as-Samit رضي الله عنه, al-Bukhari",
    },
    "notes": {
        "ru": (
            "Произносится человеком, который проснулся или перевернулся ночью. "
            "В хадисе после этого упоминаются дуа и намаз. "
            "Карточка не означает, что человек обязан полностью просыпаться каждую ночь."
        ),
        "tg": (
            "Ҳангоми шабона бедор шудан ё аз паҳлу ба паҳлу гаштан хонда мешавад. "
            "Дар ҳадис баъд аз ин дуо ва намоз зикр шудаанд. "
            "Карточка маънои онро надорад, ки инсон бояд ҳар шаб ҳатман пурра бедор шавад."
        ),
        "uz": (
            "Kechasi uyg‘onganda yoki yonboshlab o‘girilganda aytiladi. "
            "Hadisda bundan keyin duo va namoz zikr qilingan. "
            "Kartochka har kecha albatta to‘liq uyg‘onish majburiyligini anglatmaydi."
        ),
        "en": (
            "Recite when waking or turning over during the night. "
            "The hadith subsequently mentions supplication and prayer. "
            "The card does not mean that a person must deliberately wake fully every night."
        ),
    },
    "translation": {
        "ru": (
            "Нет никого достойного поклонения, кроме одного Аллаха, у Которого нет сотоварища. "
            "Ему принадлежит власть и Ему принадлежит хвала. Он способен на всякую вещь. "
            "Хвала Аллаху, пречист Аллах, нет никого достойного поклонения, кроме Аллаха, "
            "Аллах Велик, и нет силы и могущества ни у кого, кроме как с помощью Аллаха. "
            "О Аллах, прости меня."
        ),
        "tg": (
            "Ҳеҷ маъбуде барҳақ ҷуз Аллоҳи Ягона нест, ки шарике надорад. "
            "Фармонравоӣ ва ситоиш аз они Ӯст ва Ӯ бар ҳар чиз тавоност. "
            "Ҳамду ситоиш барои Аллоҳ аст, Аллоҳ пок аст, ҳеҷ маъбуде барҳақ ҷуз Аллоҳ нест, "
            "Аллоҳ Бузург аст ва ҳеҷ тавону нерӯе ҷуз бо ёрии Аллоҳ нест. Эй Аллоҳ, маро биёмурз."
        ),
        "uz": (
            "Yagona, sherigi bo‘lmagan Allohdan boshqa ibodatga loyiq zot yo‘q. "
            "Mulk ham, hamd ham Unikidir. U har narsaga qodirdir. Allohga hamd bo‘lsin, "
            "Alloh barcha nuqsonlardan pokdir, Allohdan boshqa ibodatga loyiq zot yo‘q, "
            "Alloh Buyukdir. Allohning yordamisiz hech qanday kuch va quvvat yo‘q. "
            "Ey Alloh, meni mag‘firat qilgin."
        ),
        "en": (
            "None has the right to be worshipped except Allah alone, without partner. "
            "To Him belongs all dominion and praise, and He has power over all things. "
            "All praise is for Allah, glory be to Allah, none has the right to be worshipped "
            "except Allah, Allah is the Greatest, and there is no might or power except through Allah. "
            "O Allah, forgive me."
        ),
    },
}

GOING_TO_PRAYER = {
    "arabic": (
        "اللَّهُمَّ اجْعَلْ فِي قَلْبِي نُورًا، وَفِي لِسَانِي نُورًا، وَاجْعَلْ فِي سَمْعِي نُورًا، "
        "وَاجْعَلْ فِي بَصَرِي نُورًا، وَاجْعَلْ مِنْ خَلْفِي نُورًا، وَمِنْ أَمَامِي نُورًا، "
        "وَاجْعَلْ مِنْ فَوْقِي نُورًا، وَمِنْ تَحْتِي نُورًا، اللَّهُمَّ أَعْطِنِي نُورًا"
    ),
    "transliteration": (
        "Allahummaj‘al fi qalbi nuran, wa fi lisani nuran, waj‘al fi sam‘i nuran, "
        "waj‘al fi basari nuran, waj‘al min khalfi nuran, wa min amami nuran, "
        "waj‘al min fawqi nuran, wa min tahti nuran. Allahumma a‘tini nura."
    ),
    "source": {
        "ru": "Хадис Ибн ‘Аббаса رضي الله عنهما о дуа Пророка ﷺ при выходе на утренний намаз, аль-Бухари и Муслим; утверждена данная граница варианта",
        "tg": "Ҳадиси Ибни ‘Аббос رضي الله عنهма дар бораи дуои Пайғамбар ﷺ ҳангоми баромадан ба намози саҳар, ал-Бухорӣ ва Муслим; ин ҳудуди вариант тасдиқ шудааст",
        "uz": "Ibn Abbos رضي الله عنهما hadisi — Payg‘ambar ﷺ tong namoziga chiqishda aytilgan duo, al-Buxoriy va Muslim; ushbu chegarasi tasdiqlangan variant",
        "en": "Hadith of Ibn ‘Abbas رضي الله عنهما on the Prophet’s ﷺ supplication when going out for the morning prayer, al-Bukhari and Muslim; this boundary of the wording is approved",
    },
    "notes": {
        "ru": "Передан ряд вариантов этой дуа с дополнительными фразами. Для карточки используется только утверждённая редактором граница; технический агент не должен объединять варианты.",
        "tg": "Ин дуо бо чанд варианти дорои ибораҳои иловагӣ ривоят шудааст. Дар карточка танҳо ҳудуди аз ҷониби муҳаррир тасдиқшуда истифода мешавад; агенти техникӣ набояд вариантҳоро якҷо кунад.",
        "uz": "Bu duo qo‘shimcha iboralarga ega bir necha shaklda rivoyat qilingan. Kartochkada faqat muharrir tasdiqlagan chegara ishlatiladi; texnik agent variantlarni birlashtirmasligi kerak.",
        "en": "Several versions of this supplication contain additional phrases. The card uses only the editor-approved boundary; the technical agent must not combine variants.",
    },
    "translation": {
        "ru": (
            "О Аллах, помести свет в моё сердце и свет в мой язык. "
            "Помести свет в мой слух и свет в моё зрение. "
            "Помести свет позади меня и свет впереди меня. "
            "Помести свет надо мной и свет подо мной. О Аллах, даруй мне свет."
        ),
        "tg": (
            "Эй Аллоҳ, дар дилам нур ва дар забонам нур қарор деҳ. "
            "Дар шунавоиям нур ва дар биноиям нур қарор деҳ. "
            "Аз пушти ман нур ва аз пеши ман нур қарор деҳ. "
            "Аз болои ман нур ва аз зери ман нур қарор деҳ. Эй Аллоҳ, ба ман нур ато намо."
        ),
        "uz": (
            "Ey Alloh, qalbimda nur, tilimda nur qilgin. "
            "Eshitishimda nur va ko‘rishimda nur qilgin. "
            "Orqamda nur va oldimda nur qilgin. "
            "Tepamda nur va ostimda nur qilgin. Ey Alloh, menga nur ato etgin."
        ),
        "en": (
            "O Allah, place light in my heart and light upon my tongue. "
            "Place light in my hearing and light in my sight. "
            "Place light behind me and light before me. "
            "Place light above me and light beneath me. O Allah, grant me light."
        ),
    },
}

TRAVELER_DUA = {
    "arabic": "اللَّهُمَّ إِنِّي أَسْأَلُكَ فِي سَفَرِي هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى",
    "transliteration": "Allahumma inni as’aluka fi safari hadhal-birra wat-taqwa, wa minal-‘amali ma tarda.",
    "source": {
        "ru": "Часть установленной дуа путешествия из хадиса ‘Абдуллаха ибн ‘Умара رضي الله عنهما, Муслим",
        "tg": "Қисми дуои собитшудаи сафар аз ҳадиси ‘Абдуллоҳ ибни ‘Умар رضي الله عنهما, Муслим",
        "uz": "Abdulloh ibn Umar رضي الله عنهما hadisidagi sobit safar duosining qismi, Muslim",
        "en": "Part of the established travel supplication from the hadith of ‘Abdullah ibn ‘Umar رضي الله عنهما, Muslim",
    },
    "notes": {
        "ru": "Это утверждённая смысловая часть полной дуа путешествия. Перед интеграцией необходимо проверить `travel_dua`: при полном совпадении использовать ссылочную модель, а не создавать копию.",
        "tg": "Ин қисми тасдиқшудаи дуои пурраи сафар аст. Пеш аз ҳамгироӣ `travel_dua`-ро санҷед: агар матн пурра яксон бошад, аз модели истинодӣ истифода баред ва нусха насозед.",
        "uz": "Bu to‘liq safar duosining tasdiqlangan mazmuniy qismidir. Integratsiyadan oldin `travel_dua` tekshirilsin: matn to‘liq bir xil bo‘lsa, nusxa yaratmasdan havola modelidan foydalanilsin.",
        "en": "This is an approved thematic portion of the complete travel supplication. Before integration, inspect `travel_dua`: if the full wording matches, use a reference rather than creating a duplicate.",
    },
    "translation": {
        "ru": "О Аллах, прошу Тебя в этом моём путешествии о благочестии, богобоязненности и о таких делах, которыми Ты доволен.",
        "tg": "Эй Аллоҳ, дар ин сафарам аз Ту некиву тақво ва амалеро металабам, ки аз он розӣ бошӣ.",
        "uz": "Ey Alloh, ushbu safarimda Sendan yaxshilik, taqvo va O‘zing rozi bo‘ladigan amallarni so‘rayman.",
        "en": "O Allah, I ask You during this journey of mine for righteousness, piety and deeds with which You are pleased.",
    },
}

AFTER_SLEEP_NOTES = {
    "ru": "Произносится после пробуждения ото сна. Сон назван подобием смерти, а пробуждение напоминает человеку о воскресении.",
    "tg": "Баъд аз бедор шудан аз хоб хонда мешавад. Хоб ба марг монанд дониста шуда, бедоршавӣ инсонро ба эҳё ёдрас мекунад.",
    "uz": "Uyqudan uyg‘ongandan keyin aytiladi. Uyqu o‘limga o‘xshatiladi, uyg‘onish esa insonga qayta tirilishni eslatadi.",
    "en": "Recite after waking from sleep. Sleep is described as resembling death, while awakening reminds a person of resurrection.",
}

GRATITUDE_NOTES = {
    "ru": "Пробуждение после сна является милостью Аллаха и напоминанием о воскресении. Этот раздел открывает установленную дуа после сна и не создаёт новый религиозный текст.",
    "tg": "Бедор шудан баъд аз хоб раҳмати Аллоҳ ва ёдоварии эҳё мебошад. Ин бахш дуои собитшудаи баъд аз хобро мекушояд ва матни нави динӣ намесозад.",
    "uz": "Uyqudan uyg‘onish Allohning ne’mati va qayta tirilish haqidagi eslatmadir. Ushbu bo‘lim uyqudan keyingi sobit duoni ochadi va yangi diniy matn yaratmaydi.",
    "en": "Awakening after sleep is a mercy from Allah and a reminder of resurrection. This entry opens the established supplication after sleep and does not create a new religious text.",
}

BEFORE_WUDU_NOTES = {
    "ru": "Произнести имя Аллаха перед началом омовения. Степень отдельных передач обсуждается учёными, поэтому источник необходимо сохранять в осторожной формулировке.",
    "tg": "Пеш аз оғози таҳорат номи Аллоҳро бигӯед. Дараҷаи ривоятҳои алоҳида миёни олимон баҳс шудааст, бинобар ин манбаъ бояд бо ибораи эҳтиёткорона нигоҳ дошта шавад.",
    "uz": "Tahoratni boshlashdan oldin Allohning nomini ayting. Ayrim rivoyatlarning darajasi ulamolar orasida muhokama qilingan, shu sabab manba ehtiyotkor ifoda bilan saqlanishi kerak.",
    "en": "Mention Allah’s name before beginning wudu. Scholars have discussed the strength of individual reports, so the source must retain cautious wording.",
}

BEFORE_WUDU_SOURCE = {
    "ru": "Хадисы о произнесении имени Аллаха перед омовением, Абу Дауд, ат-Тирмизи, Ибн Маджа; передача имеет различные оценки, общий смысл принят рядом учёных",
    "tg": "Ҳадисҳо дар бораи гуфтани номи Аллоҳ пеш аз таҳорат, Абу Довуд, ат-Тирмизӣ, Ибни Можа; дараҷаи ривоятҳо мухталиф аст, маънои умумӣ аз ҷониби як қатор олимон қабул шудааст",
    "uz": "Tahoratdan oldin Alloh nomini aytish haqidagi hadislar, Abu Dovud, at-Tirmiziy, Ibn Moja; rivoyatlar darajasi turlicha, umumiy ma’no bir qator ulamolar tomonidan qabul qilingan",
    "en": "Reports on mentioning Allah’s name before wudu, Abu Dawud, at-Tirmidhi, Ibn Majah; the chains are graded variously, though the general meaning is accepted by a number of scholars",
}

RETURNING_HOME_NOTES = {
    "ru": "Карточка относится к возвращению домой после поездки и открывает установленную дуа возвращения из путешествия. Она не заменяет обычную дуа входа в дом.",
    "tg": "Карточка ба бозгашт ба хона баъд аз сафар дахл дорад ва дуои собитшудаи бозгашт аз сафарро мекушояд. Он ҷойгузини дуои одии ворид шудан ба хона нест.",
    "uz": "Kartochka safardan keyin uyga qaytishga tegishli va safardan qaytishdagi sobit duoni ochadi. U uyga oddiy kirish duosining o‘rnini bosmaydi.",
    "en": "This entry concerns returning home after a journey and opens the established supplication for returning from travel. It does not replace the ordinary supplication for entering the home.",
}

NEW_HOME_NOTES = {
    "ru": "Установленная дуа читается при остановке или размещении в каком-либо месте. Она применима при заселении во временное или новое место, но не является специальной формулой покупки недвижимости.",
    "tg": "Дуои собитшуда ҳангоми таваққуф ё ҷойгир шудан дар ягон макон хонда мешавад. Он ҳангоми ҷойгир шудан дар макони муваққатӣ ё нав муносиб аст, вале дуои махсуси харидани хона нест.",
    "uz": "Sobit duo biror joyda to‘xtaganda yoki joylashganda aytiladi. U vaqtinchalik yoki yangi joyga joylashishda qo‘llanadi, ammo ko‘chmas mulk sotib olishga xos maxsus duo emas.",
    "en": "This established supplication is recited when stopping or settling in a place. It applies to temporary accommodation or a new location but is not a special formula for purchasing property.",
}

BEFORE_TRAVEL_NOTES = {
    "ru": "Подборка установленных дуа при выходе из дома и начале поездки. Каждая карточка сохраняет собственный текст, источник и число повторений.",
    "tg": "Маҷмӯаи дуоҳои собитшуда ҳангоми баромадан аз хона ва оғози сафар. Ҳар карточка матн, манбаъ ва шумораи такрори худро нигоҳ медорад.",
    "uz": "Uydan chiqish va safarni boshlashdagi sobit duolar to‘plami. Har bir kartochka o‘z matni, manbasi va takror sonini saqlaydi.",
    "en": "A collection of established supplications for leaving home and beginning a journey. Every card retains its own wording, source and repetition count.",
}

CATALOG_TITLES = {
    "ru": {
        "waking_at_night_dua": "Дуа при пробуждении ночью",
        "after_sleep_dua": "Дуа после пробуждения",
        "gratitude_new_life": "Благодарность за новую жизнь",
        "after_waking_adhkar": "Азкары после пробуждения",
        "before_wudu": "Перед омовением",
        "going_to_prayer": "При выходе на намаз",
        "before_travel": "Перед поездкой",
        "traveler_dua": "Дуа путешественника",
        "returning_home": "При возвращении домой",
        "new_home": "При заселении в новое место",
    },
    "tg": {
        "waking_at_night_dua": "Дуо ҳангоми бедор шудан шабона",
        "after_sleep_dua": "Дуо баъд аз бедор шудан",
        "gratitude_new_life": "Шукр барои зиндагии нав",
        "after_waking_adhkar": "Азкорҳо баъд аз бедор шудан",
        "before_wudu": "Пеш аз таҳорат",
        "going_to_prayer": "Ҳангоми баромадан ба намоз",
        "before_travel": "Пеш аз сафар",
        "traveler_dua": "Дуои мусофир",
        "returning_home": "Ҳангоми бозгашт ба хона",
        "new_home": "Ҳангоми ҷойгир шудан дар макони нав",
    },
    "uz": {
        "waking_at_night_dua": "Kechasi uyg‘ongandagi duo",
        "after_sleep_dua": "Uyqudan uyg‘ongandan keyingi duo",
        "gratitude_new_life": "Yangi hayot uchun shukr",
        "after_waking_adhkar": "Uyg‘ongandan keyingi zikrlar",
        "before_wudu": "Tahoratdan oldin",
        "going_to_prayer": "Namozga chiqishda",
        "before_travel": "Safardan oldin",
        "traveler_dua": "Musofirning duosi",
        "returning_home": "Uyga qaytishda",
        "new_home": "Yangi joyga joylashganda",
    },
    "en": {
        "waking_at_night_dua": "Supplication upon waking during the night",
        "after_sleep_dua": "Supplication after waking",
        "gratitude_new_life": "Gratitude for renewed life",
        "after_waking_adhkar": "Adhkar after waking",
        "before_wudu": "Before wudu",
        "going_to_prayer": "When going out for prayer",
        "before_travel": "Before travelling",
        "traveler_dua": "Supplication of the traveller",
        "returning_home": "When returning home",
        "new_home": "When settling in a new place",
    },
}


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def physical_card(card_id: str, locale: str, arabic: str, transliteration: str, translation: str, source: str, notes: str, repeat: int = 1) -> dict:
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


def reference_card(card_id: str, related_id: str, context: str, notes: str, context_source: str | None = None, repeat: int | None = None) -> dict:
    data: dict = {
        "id": card_id,
        "type": "reference",
        "status": "available",
        "related_dua_id": related_id,
        "context": context,
        "notes": notes,
    }
    if context_source:
        data["context_source"] = context_source
    if repeat is not None:
        data["repeat"] = repeat
    return data


def collection_card(card_id: str, item_ids: list[str], notes: str | None = None) -> dict:
    data: dict = {
        "id": card_id,
        "type": "collection",
        "status": "available",
        "item_ids": item_ids,
    }
    if notes:
        data["notes"] = notes
    return data


def create_items() -> None:
    for locale in LOCALES:
        items_dir = ITEMS / locale / "duas/items"

        write_json(
            items_dir / "waking_at_night_dua.json",
            physical_card(
                "waking_at_night_dua",
                locale,
                WAKING_AT_NIGHT["arabic"],
                WAKING_AT_NIGHT["transliteration"],
                WAKING_AT_NIGHT["translation"][locale],
                WAKING_AT_NIGHT["source"][locale],
                WAKING_AT_NIGHT["notes"][locale],
            ),
        )

        write_json(
            items_dir / "after_sleep_dua.json",
            reference_card(
                "after_sleep_dua",
                "waking_up",
                "after_waking",
                AFTER_SLEEP_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "gratitude_new_life.json",
            reference_card(
                "gratitude_new_life",
                "waking_up",
                "gratitude_after_waking",
                GRATITUDE_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "after_waking_adhkar.json",
            collection_card(
                "after_waking_adhkar",
                ["after_sleep_dua", "waking_at_night_dua"],
            ),
        )

        write_json(
            items_dir / "before_wudu.json",
            reference_card(
                "before_wudu",
                "before_eating",
                "before_wudu",
                BEFORE_WUDU_NOTES[locale],
                BEFORE_WUDU_SOURCE[locale],
                repeat=1,
            ),
        )

        write_json(
            items_dir / "going_to_prayer.json",
            physical_card(
                "going_to_prayer",
                locale,
                GOING_TO_PRAYER["arabic"],
                GOING_TO_PRAYER["transliteration"],
                GOING_TO_PRAYER["translation"][locale],
                GOING_TO_PRAYER["source"][locale],
                GOING_TO_PRAYER["notes"][locale],
            ),
        )

        write_json(
            items_dir / "before_travel.json",
            collection_card(
                "before_travel",
                ["leaving_home", "travel_dua"],
                BEFORE_TRAVEL_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "traveler_dua.json",
            physical_card(
                "traveler_dua",
                locale,
                TRAVELER_DUA["arabic"],
                TRAVELER_DUA["transliteration"],
                TRAVELER_DUA["translation"][locale],
                TRAVELER_DUA["source"][locale],
                TRAVELER_DUA["notes"][locale],
            ),
        )

        write_json(
            items_dir / "returning_home.json",
            reference_card(
                "returning_home",
                "return_from_travel",
                "returning_home_after_travel",
                RETURNING_HOME_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "new_home.json",
            reference_card(
                "new_home",
                "stopping_place",
                "settling_in_new_place",
                NEW_HOME_NOTES[locale],
            ),
        )


def patch_catalog(path: Path) -> None:
    locale = path.parts[-3]
    data = json.loads(path.read_text(encoding="utf-8"))
    titles = CATALOG_TITLES[locale]
    for section in data["sections"]:
        for item in section.get("items", []):
            if item["id"] in titles:
                item["title"] = titles[item["id"]]
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    create_items()
    for locale in LOCALES:
        patch_catalog(ITEMS / locale / "duas/catalog.json")
    print("DUA-PACK-020 applied.")


if __name__ == "__main__":
    main()
