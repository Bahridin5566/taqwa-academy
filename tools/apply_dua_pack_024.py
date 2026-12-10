#!/usr/bin/env python3
"""Apply DUA-PACK-024: repentance, rizq, and quranic dua catalog wrappers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

# rabbana_ghfir_lana intentionally omitted: no editor-approved full ayah text in project.
RABBANA_GHFIR_LANA_BLOCKED = False

CATALOG_TITLES = {
    "ru": {
        "repentance_after_mistake": "Покаяние после ошибки",
        "halal_rizq": "Просьба о халяльном уделе",
        "barakah": "Просьба о баракате",
        "ease_debts": "Просьба об облегчении долгов",
        "success_trade": "Просьба об успехе в торговле",
        "blessing_work": "Просьба о благословении в работе",
        "rabbana_atina": "«Господь наш, даруй нам благо»",
        "rabbana_ghfir_lana": "«Господь наш, прости нас»",
        "rabbi_zidni_ilma_quran": "Кораническая дуа об увеличении знания",
        "rabbighfir_li": "«Господь мой, прости меня»",
    },
    "tg": {
        "repentance_after_mistake": "Тавба баъд аз хато",
        "halal_rizq": "Дархости ризқи ҳалол",
        "barakah": "Дархости баракат",
        "ease_debts": "Дархости осонӣ дар пардохти қарз",
        "success_trade": "Дархости муваффақият дар тиҷорат",
        "blessing_work": "Дархости баракат дар кор",
        "rabbana_atina": "«Эй Парвардигори мо, ба мо некӣ ато кун»",
        "rabbana_ghfir_lana": "«Эй Парвардигори мо, моро биёмурз»",
        "rabbi_zidni_ilma_quran": "Дуои қуръонӣ барои зиёд шудани дониш",
        "rabbighfir_li": "«Эй Парвардигори ман, маро биёмурз»",
    },
    "uz": {
        "repentance_after_mistake": "Xatodan keyingi tavba",
        "halal_rizq": "Halol rizq so‘rash",
        "barakah": "Baraka so‘rash",
        "ease_debts": "Qarzni yengil to‘lashni so‘rash",
        "success_trade": "Savdoda muvaffaqiyat so‘rash",
        "blessing_work": "Ishda baraka so‘rash",
        "rabbana_atina": "«Robbimiz, bizga yaxshilik ato et»",
        "rabbana_ghfir_lana": "«Robbimiz, bizni mag‘firat qil»",
        "rabbi_zidni_ilma_quran": "Ilmni ziyoda qilish haqidagi Qur’on duosi",
        "rabbighfir_li": "«Robbim, meni mag‘firat qil»",
    },
    "en": {
        "repentance_after_mistake": "Repentance after a mistake",
        "halal_rizq": "Asking for lawful provision",
        "barakah": "Asking for blessing",
        "ease_debts": "Asking for ease in repaying debt",
        "success_trade": "Asking for success in trade",
        "blessing_work": "Asking for blessing in work",
        "rabbana_atina": "“Our Lord, grant us good”",
        "rabbana_ghfir_lana": "“Our Lord, forgive us”",
        "rabbi_zidni_ilma_quran": "Quranic supplication for increased knowledge",
        "rabbighfir_li": "“My Lord, forgive me”",
    },
}

RABBANA_ATINA_ARABIC = (
    "رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً، وَفِي الْآخِرَةِ حَسَنَةً، وَقِنَا عَذَابَ النَّارِ"
)
RABBANA_ATINA_TRANSLITERATION = (
    "Rabbana atina fid-dunya hasanatan, wa fil-akhirati hasanatan, wa qina ‘adhaban-nar."
)
RABBANA_ATINA_TRANSLATION = {
    "ru": "Господь наш, даруй нам благо в этом мире и благо в Последней жизни и защити нас от мучений Огня.",
    "tg": "Эй Парвардигори мо, дар дунё ба мо некӣ ато кун ва дар охират низ некӣ ато кун ва моро аз азоби Оташ нигоҳ дор.",
    "uz": "Robbimiz, bizga bu dunyoda yaxshilik, oxiratda ham yaxshilik ato et va bizni Do‘zax azobidan saqla.",
    "en": "Our Lord, grant us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.",
}
RABBANA_ATINA_SOURCE = {
    "ru": "Коран, сура «Аль-Бакара», 2:201",
    "tg": "Қуръон, сураи «Ал-Бақара», 2:201",
    "uz": "Qur’on, «Al-Baqara» surasi, 2:201",
    "en": "Qur’an, Surah al-Baqarah, 2:201",
}
RABBANA_ATINA_NOTES = {
    "ru": "Коранический аят без добавления «اللَّهُمَّ». «حَسَنَةً» не ограничивается только деньгами или имуществом.",
    "tg": "Ояти қуръонӣ бе иловаи «Аллоҳумма». «Ҳасана» танҳо ба пул ё мол маҳдуд намешавад.",
    "uz": "«Allohumma» qo‘shilmagan Qur’on oyati. «Hasana» faqat pul yoki mol bilan cheklanmaydi.",
    "en": "The Quranic verse without adding “Allahumma”. “Hasanah” is not limited to money or property alone.",
}

RABBIGHFIR_LI_ARABIC = "رَبِّ اغْفِرْ لِي"
RABBIGHFIR_LI_TRANSLITERATION = "Rabbighfir li."
RABBIGHFIR_LI_TRANSLATION = {
    "ru": "Господь мой, прости меня.",
    "tg": "Эй Парвардигори ман, маро биёмурз.",
    "uz": "Robbim, meni mag‘firat qil.",
    "en": "My Lord, forgive me.",
}
RABBIGHFIR_LI_SOURCE = {
    "ru": "Кораническая и общеустановленная формула просьбы о прощении; точную ссылку сохранить согласно утверждённому редакционному источнику",
    "tg": "Ибораи қуръонӣ ва умуман қабулшудаи дархости омурзиш; манбаи дақиқ мувофиқи манбаи муҳаррир нигоҳ дошта шавад",
    "uz": "Mag‘firat so‘rashning Qur’oniy va umumiy qabul qilingan iborasi; aniq manba muharrir manbasiga muvofiq saqlansin",
    "en": "A Quranic and generally established formula of seeking forgiveness; preserve the exact reference according to the editor-approved source",
}
RABBIGHFIR_LI_NOTES = {
    "ru": "Краткая формула не смешивается с более длинными дуа, содержащими те же слова. Наличие фразы внутри длинной дуа не является полным совпадением.",
    "tg": "Ибораи мухтасар бо дуоҳои дарозтар, ки ҳамин калимаҳоро доранд, омехта намешавад. Мавҷуд будани ибора дар дуои дароз мувофиқати пурра нест.",
    "uz": "Qisqa ibora shu so‘zlarni o‘z ichiga olgan uzun duolar bilan aralashtirilmaydi. Uzun duodagi ibora to‘liq moslik emas.",
    "en": "The short formula is not merged with longer supplications containing the same words. Presence of the phrase inside a longer supplication is not a full match.",
}

REPENTANCE_AFTER_MISTAKE_NOTES = {
    "ru": "Искреннее покаяние требует прекращения греха, сожаления о нём и твёрдого намерения не возвращаться к нему. Если нарушены права людей, необходимо также вернуть имущество, выплатить долг, исправить причинённый вред или попросить прощения.",
    "tg": "Тавбаи самимӣ тарки гуноҳ, пушаймонӣ аз он ва нияти устувори бознагаштанро талаб мекунад. Агар ҳуқуқи мардум поймол шуда бошад, молро баргардондан, қарзро пардохтан, зарарро ислоҳ кардан ё узр пурсидан низ зарур аст.",
    "uz": "Samimiy tavba gunohni tark etish, undan pushaymon bo‘lish va unga qaytmaslikka qat’iy ahd qilishni talab etadi. Agar insonlarning huquqlari buzilgan bo‘lsa, molni qaytarish, qarzni to‘lash, zararni tuzatish yoki kechirim so‘rash ham zarur.",
    "en": "Sincere repentance requires leaving the sin, regretting it and firmly intending not to return to it. If people’s rights were violated, property must also be returned, debts repaid, harm corrected or forgiveness requested.",
}

HALAL_RIZQ_NOTES = {
    "ru": "Просьба о дозволенном уделе не заменяет честный труд и не делает запретный заработок дозволенным. Необходимо соблюдать договоры, права работников, покупателей, партнёров и государства.",
    "tg": "Дархости ризқи ҳалол ҷойгузини меҳнати ҳалол нест ва даромади ҳаромро ҳалол намекунад. Риояи шартномаҳо ва ҳуқуқи коргарон, харидорон, шарикон ва давлат зарур аст.",
    "uz": "Halol rizq so‘rash halol mehnatning o‘rnini bosmaydi va harom daromadni halol qilmaydi. Shartnomalar hamda ishchilar, xaridorlar, hamkorlar va davlat huquqlariga rioya qilish zarur.",
    "en": "Asking for lawful provision does not replace honest work or make unlawful earnings permissible. Contracts and the rights of workers, customers, partners and the state must be respected.",
}

BARAKAH_NOTES = {
    "ru": "Баракат означает дарованное Аллахом благо, устойчивость и пользу. Он не обязательно выражается только увеличением денег или имущества.",
    "tg": "Баракат неъмат, пойдорӣ ва судест, ки Аллоҳ ато мекунад. Он ҳатман танҳо бо зиёд шудани пул ё мол ифода намеёбад.",
    "uz": "Baraka — Alloh ato etadigan yaxshilik, barqarorlik va manfaatdir. U faqat pul yoki mol-mulkning ko‘payishi bilan ifodalanishi shart emas.",
    "en": "Barakah is goodness, stability and benefit granted by Allah. It is not necessarily expressed only through an increase in money or property.",
}

EASE_DEBTS_NOTES = {
    "ru": "Дуа не отменяет обязанность возвращать долги. Необходимо составить реальный план погашения, контролировать расходы, связаться с кредиторами и избегать новых необязательных долгов.",
    "tg": "Дуо ӯҳдадории баргардондани қарзро бекор намекунад. Нақшаи воқеии пардохт, назорати хароҷот, тамос бо қарздиҳандагон ва худдорӣ аз қарзҳои нави нолозим зарур аст.",
    "uz": "Duo qarzni qaytarish majburiyatini bekor qilmaydi. Haqiqiy to‘lov rejasi, xarajatlarni nazorat qilish, qarz beruvchilar bilan bog‘lanish va yangi keraksiz qarzlardan saqlanish kerak.",
    "en": "Supplication does not remove the duty to repay debt. A realistic repayment plan, expense control, communication with creditors and avoidance of unnecessary new debt are required.",
}

SUCCESS_TRADE_NOTES = {
    "ru": "Отдельная гарантированная формула для прибыли в торговле не установлена. Успех должен достигаться дозволенными средствами: честностью, качеством, выполнением обещаний и отказом от обмана.",
    "tg": "Барои фоидаи кафолатнок дар тиҷорат дуои махсус муқаррар нашудааст. Муваффақият бояд бо роҳҳои ҳалол — ростқавлӣ, сифат, иҷрои ваъда ва дурӣ аз фиреб — ба даст оварда шавад.",
    "uz": "Savdoda kafolatlangan foyda uchun alohida duo belgilanmagan. Muvaffaqiyat halol yo‘llar — rostgo‘ylik, sifat, va’dalarni bajarish va aldovdan saqlanish bilan izlanadi.",
    "en": "No separate formula guarantees profit in trade. Success must be pursued through lawful means: honesty, quality, fulfilment of promises and avoidance of deception.",
}

BLESSING_WORK_NOTES = {
    "ru": "Благословение в работе связано не только с доходом, но также с дозволенностью, пользой, качеством, выполнением обязательств и отсутствием вреда людям.",
    "tg": "Баракат дар кор танҳо ба даромад вобаста нест, балки ҳалол будан, судмандӣ, сифат, иҷрои ӯҳдадориҳо ва зарар нарасондан ба мардумро низ дар бар мегирад.",
    "uz": "Ishdagi baraka faqat daromad bilan bog‘liq emas. U halollik, foyda, sifat, majburiyatlarni bajarish va odamlarga zarar yetkazmaslikni ham qamrab oladi.",
    "en": "Blessing in work is not limited to income. It also includes lawfulness, benefit, quality, fulfilment of obligations and avoiding harm to people.",
}

RABBI_ZIDNI_ILMA_QURAN_NOTES = {
    "ru": "Ссылка на установленную кораническую формулу без добавления слов «وَفَهْمًا», «وَحِكْمَةً» или «نَافِعًا».",
    "tg": "Истинод ба формулаи қуръонии собитшуда бе иловаи «ва фаҳм», «ва ҳikmat» ё «нофиъ».",
    "uz": "«Va fahm», «va hikmat» yoki «nafi’» qo‘shilmagan sobit Qur’on formulasiga havola.",
    "en": "Reference to the established Quranic formula without adding “wa fahman”, “wa hikmah” or “nafi‘an”.",
}

REPENTANCE_AFTER_MISTAKE_ITEMS = [
    "istighfar_3",
    "sayyidul_istighfar",
    "istighfar",
    "forgiveness_sins",
    "rabbighfir_li",
]

BARAKAH_ITEMS = [
    "newlywed_blessing",
    "new_clothes",
    "new_home",
    "halal_rizq",
    "protect_property",
    "fajr_beneficial_knowledge_provision_deeds",
    "general_world_hereafter_good",
]

EASE_DEBTS_ITEMS = [
    "anxiety_and_debt",
    "debt_enemy_rejoicing",
    "before_salam_sin_and_debt",
    "lawful_sufficiency_and_grace",
]

SUCCESS_TRADE_ITEMS = [
    "halal_rizq",
    "need_for_allah_goodness",
    "ease_in_affairs",
    "barakah",
]

BLESSING_WORK_ITEMS = [
    "fajr_beneficial_knowledge_provision_deeds",
    "halal_rizq",
    "rabbi_zidni_ilma_quran",
    "ease_in_affairs",
    "accept_our_deeds",
    "barakah",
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
            items_dir / "rabbana_atina.json",
            physical_card(
                "rabbana_atina",
                RABBANA_ATINA_ARABIC,
                RABBANA_ATINA_TRANSLITERATION,
                RABBANA_ATINA_TRANSLATION[locale],
                RABBANA_ATINA_SOURCE[locale],
                RABBANA_ATINA_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "rabbighfir_li.json",
            physical_card(
                "rabbighfir_li",
                RABBIGHFIR_LI_ARABIC,
                RABBIGHFIR_LI_TRANSLITERATION,
                RABBIGHFIR_LI_TRANSLATION[locale],
                RABBIGHFIR_LI_SOURCE[locale],
                RABBIGHFIR_LI_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "halal_rizq.json",
            reference_card(
                "halal_rizq",
                "lawful_sufficiency_and_grace",
                "rizq",
                HALAL_RIZQ_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "rabbi_zidni_ilma_quran.json",
            reference_card(
                "rabbi_zidni_ilma_quran",
                "increase_in_knowledge",
                "quranic_duas",
                RABBI_ZIDNI_ILMA_QURAN_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "repentance_after_mistake.json",
            collection_card(
                "repentance_after_mistake",
                REPENTANCE_AFTER_MISTAKE_ITEMS,
                REPENTANCE_AFTER_MISTAKE_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "barakah.json",
            collection_card("barakah", BARAKAH_ITEMS, BARAKAH_NOTES[locale]),
        )

        write_json(
            items_dir / "ease_debts.json",
            collection_card("ease_debts", EASE_DEBTS_ITEMS, EASE_DEBTS_NOTES[locale]),
        )

        write_json(
            items_dir / "success_trade.json",
            collection_card(
                "success_trade",
                SUCCESS_TRADE_ITEMS,
                SUCCESS_TRADE_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "blessing_work.json",
            collection_card(
                "blessing_work",
                BLESSING_WORK_ITEMS,
                BLESSING_WORK_NOTES[locale],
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
    if RABBANA_GHFIR_LANA_BLOCKED:
        print("DUA-PACK-024 applied (rabbana_ghfir_lana blocked — editorial clarification required).")
    else:
        print("DUA-PACK-024 applied.")


if __name__ == "__main__":
    main()
