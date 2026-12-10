#!/usr/bin/env python3
"""Apply DUA-PACK-025: quranic and prophets duas catalog wrappers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

CATALOG_TITLES = {
    "ru": {
        "rabbishrahli_sadri": "«Господь мой, раскрой мою грудь»",
        "rabbi_inni_lima_anzalta": "«Господь мой, я нуждаюсь в ниспосланном Тобой благе»",
        "rabbana_la_tuzigh": "«Господь наш, не уклоняй наши сердца»",
        "rabbana_hablana": "«Господь наш, даруй нам отраду глаз»",
        "other_quranic_duas": "Другие дуа из Корана",
        "dua_adam": "Дуа Адама عليه السلام",
        "dua_nuh": "Дуа Нуха عليه السلام",
        "dua_ibrahim": "Дуа Ибрахима عليه السلام",
        "dua_musa": "Дуа Мусы عليه السلام",
        "dua_yunus": "Дуа Юнуса عليه السلام",
    },
    "tg": {
        "rabbishrahli_sadri": "«Эй Парвардигори ман, синаамро кушода гардон»",
        "rabbi_inni_lima_anzalta": "«Эй Парвардигори ман, ба хайре, ки мефиристӣ, ниёзмандам»",
        "rabbana_la_tuzigh": "«Эй Парвардигори мо, дилҳои моро каҷ магардон»",
        "rabbana_hablana": "«Эй Парвардигори мо, аз ҳамсарону фарзандонамон равшании чашм ато кун»",
        "other_quranic_duas": "Дуоҳои дигари Қуръон",
        "dua_adam": "Дуои Одам عليه السلام",
        "dua_nuh": "Дуои Нӯҳ عليه السلام",
        "dua_ibrahim": "Дуоҳои Иброҳим عليه السلام",
        "dua_musa": "Дуоҳои Мӯсо عليه السلام",
        "dua_yunus": "Дуои Юнус عليه السلام",
    },
    "uz": {
        "rabbishrahli_sadri": "«Robbim, ko‘ksimni keng qil»",
        "rabbi_inni_lima_anzalta": "«Robbim, Sen tushiradigan yaxshilikka muhtojman»",
        "rabbana_la_tuzigh": "«Robbimiz, qalblarimizni og‘dirma»",
        "rabbana_hablana": "«Robbimiz, juftlarimiz va farzandlarimizdan ko‘z quvonchi ato et»",
        "other_quranic_duas": "Qur’ondagi boshqa duolar",
        "dua_adam": "Odam عليه السلام duosi",
        "dua_nuh": "Nuh عليه السلام duosi",
        "dua_ibrahim": "Ibrohim عليه السلام duolari",
        "dua_musa": "Muso عليه السلام duolari",
        "dua_yunus": "Yunus عليه السلام duosi",
    },
    "en": {
        "rabbishrahli_sadri": "“My Lord, expand my chest”",
        "rabbi_inni_lima_anzalta": "“My Lord, I am in need of whatever good You send”",
        "rabbana_la_tuzigh": "“Our Lord, do not let our hearts deviate”",
        "rabbana_hablana": "“Our Lord, grant us comfort through our spouses and children”",
        "other_quranic_duas": "Other Quranic supplications",
        "dua_adam": "Supplication of Adam عليه السلام",
        "dua_nuh": "Supplication of Noah عليه السلام",
        "dua_ibrahim": "Supplications of Abraham عليه السلام",
        "dua_musa": "Supplications of Moses عليه السلام",
        "dua_yunus": "Supplication of Jonah عليه السلام",
    },
}

DUA_ADAM_ARABIC = (
    "رَبَّنَا ظَلَمْنَا أَنْفُسَنَا، وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا "
    "لَنَكُونَنَّ مِنَ الْخَاسِرِينَ"
)
DUA_ADAM_TRANSLITERATION = (
    "Rabbana zalamna anfusana, wa illam taghfir lana wa tarhamna lanakunanna minal-khasirin."
)
DUA_ADAM_TRANSLATION = {
    "ru": "Господь наш, мы поступили несправедливо по отношению к самим себе. Если Ты не простишь нас и не помилуешь, мы непременно окажемся среди потерпевших убыток.",
    "tg": "Эй Парвардигори мо, мо ба худ ситам кардем. Агар моро наёмурзӣ ва бар мо раҳм накунӣ, ҳатман аз зиёнкорон хоҳем шуд.",
    "uz": "Robbimiz, biz o‘zimizga zulm qildik. Agar Sen bizni mag‘firat qilmasang va rahm etmasang, albatta, ziyon ko‘ruvchilardan bo‘lamiz.",
    "en": "Our Lord, we have wronged ourselves. If You do not forgive us and have mercy upon us, we will surely be among the losers.",
}
DUA_ADAM_SOURCE = {
    "ru": "Коран, сура «Аль-А‘раф», 7:23",
    "tg": "Қуръон, сураи «Ал-A‘раф», 7:23",
    "uz": "Qur’on, «Al-A’raf» surasi, 7:23",
    "en": "Qur’an, Surah al-A‘raf, 7:23",
}
DUA_ADAM_NOTES = {
    "ru": "Кораническая дуа Адама и Хаввы عليهما السلام после осознания ошибки. Искреннее покаяние требует прекращения греха и намерения не возвращаться к нему.",
    "tg": "Дуои қуръонии Одам ва Ҳавво عليهما السلام пас аз огоҳ шудан аз хато. Тавбаи самимӣ тарки гуноҳ ва нияти бознагаштанро талаб мекунад.",
    "uz": "Xatoni anglagach Odam va Havvo عليهما السلام duosi. Samimiy tavba gunohni tark etish va unga qaytmaslik niyatini talab qiladi.",
    "en": "The Quranic supplication of Adam and Hawwa عليهما السلام after recognizing their mistake. Sincere repentance requires leaving the sin and intending not to return to it.",
}

RABBISHRAHLI_SADRI_NOTES = {
    "ru": "Контекстный вход к полной коранической дуа Мусы عليه السلام (20:25–28). Не является гарантированной «дуа экзамена» и не заменяет подготовку к делу.",
    "tg": "Воридшавии контекстӣ ба дуои пурраи қуръонии Мӯсо عليه السلام (20:25–28). «Дуои имтиҳон»-и кафолатнок нест ва омодагии корро иваз намекунад.",
    "uz": "Musa عليه السلام to‘liq Qur’on duosiga (20:25–28) kontekstli kirish. Kafolatlangan «imtihon duosi» emas va ishga tayyorgarlikning o‘rnini bosmaydi.",
    "en": "A contextual entry to the full Quranic supplication of Musa عليه السلام (20:25–28). It is not a guaranteed “exam supplication” and does not replace preparation for one’s task.",
}

RABBI_INNI_LIMA_ANZALTA_NOTES = {
    "ru": "Контекстный вход к коранической дуа Мусы عليه السلام (28:24). «خَيْرٍ» не ограничивается только деньгами, браком или работой.",
    "tg": "Воридшавии контекстӣ ба дуои қуръонии Мӯсо عليه السلام (28:24). «Хайр» танҳо ба пул, оилa ё кор маҳдуд намешавад.",
    "uz": "Musa عليه السلام Qur’on duosiga (28:24) kontekstli kirish. «Xayr» faqat pul, nikoh yoki ish bilan cheklanmaydi.",
    "en": "A contextual entry to the Quranic supplication of Musa عليه السلام (28:24). “Khayr” is not limited to money, marriage or work alone.",
}

RABBANA_LA_TUZIGH_NOTES = {
    "ru": "Контекстный вход к полному аяту 3:8 о сохранении наставления и милости. Текст не сокращён.",
    "tg": "Воридшавии контекстӣ ба ояти пурраи 3:8 дар бораи нигоҳ доштани ҳидоят ва раҳмат. Матн мухтасар нашудааст.",
    "uz": "3:8 oyatining to‘liq matniga — hidoyat va rahmatni saqlash duosiga kontekstli kirish. Matn qisqartirilmagan.",
    "en": "A contextual entry to the full verse 3:8 on preserving guidance and mercy. The text is not shortened.",
}

RABBANA_HABLANA_NOTES = {
    "ru": "Контекстный вход к полному аяту 25:74 о семье и праведном примере. Не обещает обязательное исправление супруга или детей; имена не подставляются.",
    "tg": "Воридшавии контекстӣ ба ояти пурраи 25:74 дар бораи оила ва намунаи парҳезгорӣ. Ислоҳи ҳатмии ҳамсар ё фарзандро ваъда намедиҳад; номҳо илова намешаванд.",
    "uz": "25:74 oyatining to‘liq matniga — oila va taqvodorlar uchun namuna duosiga kontekstli kirish. Juft yoki farzandni majburiy tuzatish va’da qilinmaydi; ismlar qo‘shilmaydi.",
    "en": "A contextual entry to the full verse 25:74 on family and righteous example. It does not promise compulsory reform of spouse or children; names are not inserted.",
}

DUA_YUNUS_NOTES = {
    "ru": "Контекстный вход к установленной коранической дуа Юнуса عليه السلام (21:87). Не добавляет «فَاغْفِرْ لِي» и продолжение следующего аята.",
    "tg": "Воридшавии контекстӣ ба дуои қуръонии собитшудаи Юнус عليه السلام (21:87). «Фағфир лӣ» ва идомаи ояти навбатиро илова намекунад.",
    "uz": "Yunus عليه السلام sobit Qur’on duosiga (21:87) kontekstli kirish. «Faghfir li» va keyingi oyat davomi qo‘shilmaydi.",
    "en": "A contextual entry to the established Quranic supplication of Yunus عليه السلام (21:87). It does not add “faghfir li” or the continuation of the next verse.",
}

OTHER_QURANIC_DUAS_NOTES = {
    "ru": "Тематический список утверждённых коранических дуа из проекта. Не является обязательной последовательностью чтения и не объединяет аяты в один текст.",
    "tg": "Рӯйхати мавзӯии дуоҳои қуръонии тасдиқшудаи лоиҳа. Тартиби ҳатмии хондан нест ва оятҳоро якҷо намекунад.",
    "uz": "Loyihadagi tasdiqlangan Qur’on duolarining mavzuli ro‘yxati. Majburiy o‘qish ketma-ketligi emas va oyatlarni birlashtirmaydi.",
    "en": "A thematic list of approved Quranic supplications from the project. It is not a compulsory reading sequence and does not merge verses into one text.",
}

DUA_NUH_NOTES = {
    "ru": "Подборка установленных коранических дуа Нуха عليه السلام, имеющихся в проекте. В Коране передано несколько дуа; здесь включены только существующие карточки без склеивания аятов.",
    "tg": "Маҷмӯаи дуоҳои қуръонии собитшудаи Нӯҳ عليه السلام, ки дар лоиҳа мавҷуданд. Дар Қуръон чанд дуо омадааст; ин ҷо танҳо карточкаҳои мавҷуда бе якҷо кардани оятҳо.",
    "uz": "Loyihada mavjud bo‘lgan Nuh عليه السلام Qur’on duolar to‘plami. Qur’onda bir necha duo bor; bu yerda faqat mavjud kartochkalar, oyatlarni birlashtirmasdan.",
    "en": "A collection of established Quranic supplications of Nuh عليه السلام available in the project. The Qur’an contains several supplications; only existing cards are included without merging verses.",
}

DUA_IBRAHIM_NOTES = {
    "ru": "Подборка коранических дуа Ибрахима عليه السلام из существующих карточек. Хадисные тексты, связанные с его именем, не смешиваются с аятами.",
    "tg": "Маҷмӯаи дуоҳои қуръонии Иброҳим عليه السلام аз карточкаҳои мавҷуда. Матнҳои ҳадисӣ бо оятҳо омехта намешаванд.",
    "uz": "Mavjud kartochkalardan Ibrohim عليه السلام Qur’on duolari to‘plami. Hadis matnlari oyatlar bilan aralashtirilmaydi.",
    "en": "A collection of Quranic supplications of Ibrahim عليه السلام from existing cards. Hadith texts associated with his name are not mixed with verses.",
}

DUA_MUSA_NOTES = {
    "ru": "Подборка коранических дуа Мусы عليه السلام из разных сур. Аяты не склеены и не представлены как одна дуа одного события.",
    "tg": "Маҷмӯаи дуоҳои қуръонии Мӯсо عليه السلام аз сураҳои гуногун. Оятҳо якҷо нашудаанд ва ҳамчун як дуои як рӯйдод намоиш дода намешаванд.",
    "uz": "Turli suralardan Musa عليه السلام Qur’on duolari to‘plami. Oyatlar birlashtirilmagan va bitta voqeaning bitta duosi sifatida ko‘rsatilmagan.",
    "en": "A collection of Quranic supplications of Musa عليه السلام from different surahs. The verses are not merged and are not presented as one supplication from a single event.",
}

OTHER_QURANIC_DUAS_ITEMS = [
    "rabbana_atina",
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

DUA_NUH_ITEMS = [
    "noah_parents_home_believers",
]

DUA_IBRAHIM_ITEMS = [
    "prayer_for_self_and_offspring",
    "righteous_child_ibrahim",
    "parents_and_believers_forgiveness",
    "accept_our_deeds",
    "wisdom_and_righteous_company",
    "submission_and_righteous_descendants",
]

DUA_MUSA_ITEMS = [
    "rabbishrahli_sadri",
    "rabbi_inni_lima_anzalta",
]


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def physical_card(
    card_id: str,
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
            items_dir / "rabbishrahli_sadri.json",
            reference_card(
                "rabbishrahli_sadri",
                "musa_ease_and_eloquence",
                "quranic_duas",
                RABBISHRAHLI_SADRI_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "rabbi_inni_lima_anzalta.json",
            reference_card(
                "rabbi_inni_lima_anzalta",
                "need_for_allah_goodness",
                "quranic_duas",
                RABBI_INNI_LIMA_ANZALTA_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "rabbana_la_tuzigh.json",
            reference_card(
                "rabbana_la_tuzigh",
                "hearts_not_deviate",
                "quranic_duas",
                RABBANA_LA_TUZIGH_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "rabbana_hablana.json",
            reference_card(
                "rabbana_hablana",
                "family_comfort_and_leadership",
                "quranic_duas",
                RABBANA_HABLANA_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "dua_yunus.json",
            reference_card(
                "dua_yunus",
                "yunus_dua",
                "prophets_duas",
                DUA_YUNUS_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "dua_adam.json",
            physical_card(
                "dua_adam",
                DUA_ADAM_ARABIC,
                DUA_ADAM_TRANSLITERATION,
                DUA_ADAM_TRANSLATION[locale],
                DUA_ADAM_SOURCE[locale],
                DUA_ADAM_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "other_quranic_duas.json",
            collection_card(
                "other_quranic_duas",
                OTHER_QURANIC_DUAS_ITEMS,
                OTHER_QURANIC_DUAS_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "dua_nuh.json",
            collection_card("dua_nuh", DUA_NUH_ITEMS, DUA_NUH_NOTES[locale]),
        )

        write_json(
            items_dir / "dua_ibrahim.json",
            collection_card("dua_ibrahim", DUA_IBRAHIM_ITEMS, DUA_IBRAHIM_NOTES[locale]),
        )

        write_json(
            items_dir / "dua_musa.json",
            collection_card("dua_musa", DUA_MUSA_ITEMS, DUA_MUSA_NOTES[locale]),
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
    print("DUA-PACK-025 applied.")


if __name__ == "__main__":
    main()
