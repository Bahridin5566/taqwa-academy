#!/usr/bin/env python3
"""Apply DUA-PACK-026: final prophets duas catalog wrappers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

# dua_isa intentionally omitted: no physical cards for Qur'an 5:114 or 5:118 exist in project.
DUA_ISA_BLOCKED = False

CATALOG_TITLES = {
    "ru": {
        "dua_ayyub": "Дуа Айюба عليه السلام",
        "dua_zakariya": "Дуа Закарии عليه السلام",
        "dua_isa": "Дуа Исы عليه السلام",
        "dua_muhammad": "Дуа Пророка Мухаммада ﷺ",
    },
    "tg": {
        "dua_ayyub": "Дуои Айюб عليه السلام",
        "dua_zakariya": "Дуоҳои Закариё عليه السلام",
        "dua_isa": "Дуоҳои Исо عليه السلام",
        "dua_muhammad": "Дуоҳои Паёмбар Муҳаммад ﷺ",
    },
    "uz": {
        "dua_ayyub": "Ayyub عليه السلام duosi",
        "dua_zakariya": "Zakariyo عليه السلام duolari",
        "dua_isa": "Iso عليه السلام duolari",
        "dua_muhammad": "Muhammad ﷺ duolari",
    },
    "en": {
        "dua_ayyub": "Supplication of Job عليه السلام",
        "dua_zakariya": "Supplications of Zechariah عليه السلام",
        "dua_isa": "Supplications of Jesus عليه السلام",
        "dua_muhammad": "Supplications of Prophet Muhammad ﷺ",
    },
}

DUA_AYYUB_NOTES = {
    "ru": "Дуа Айюба عليه السلام является обращением к Аллаху во время тяжёлого испытания. Она не заменяет медицинское обследование и дозволенное лечение.",
    "tg": "Дуои Айюб عليه السلام муроҷиат ба Аллоҳ ҳангоми озмоиши сахт аст. Он ҷойгузини муоинаи тиббӣ ва табобати ҷоиз нест.",
    "uz": "Ayyub عليه السلام duosi og‘ir sinov paytida Allohga murojaatdir. U tibbiy tekshiruv va joiz davolanishning o‘rnini bosmaydi.",
    "en": "The supplication of Job عليه السلام is an appeal to Allah during severe trial. It does not replace medical assessment or permissible treatment.",
}

DUA_ZAKARIYA_NOTES = {
    "ru": "Эти дуа Закарии عليه السلام являются просьбами к Аллаху о благом потомстве и милости. Они не являются гарантией рождения ребёнка и не заменяют медицинское обследование.",
    "tg": "Ин дуоҳои Закариё عليه السلام дархости насли нек ва раҳмати Аллоҳ мебошанд. Онҳо таваллуди фарзандро кафолат намедиҳанд ва ҷойгузини муоинаи тиббӣ нестанд.",
    "uz": "Zakariyo عليه السلامning bu duolari Allohdan yaxshi zurriyot va rahmat so‘rashdir. Ular farzand tug‘ilishini kafolatlamaydi va tibbiy tekshiruvning o‘rnini bosmaydi.",
    "en": "These supplications of Zechariah عليه السلام ask Allah for good offspring and mercy. They do not guarantee the birth of a child or replace medical assessment.",
}

DUA_MUHAMMAD_NOTES = {
    "ru": "Раздел содержит ограниченную редакционную подборку коранических дуа, которым Аллах обучил Пророка Мухаммада ﷺ. Он не является полным собранием всех его дуа из Корана и Сунны.",
    "tg": "Ин бахш маҷмӯаи маҳдуди таҳриршудаи дуоҳои қуръониро дар бар мегирад, ки Аллоҳ ба Паёмбар Муҳаммад ﷺ омӯзонидааст. Он маҷмӯаи пурраи ҳамаи дуоҳои ӯ аз Қуръон ва Суннат нест.",
    "uz": "Bu bo‘lim Alloh Muhammad ﷺga o‘rgatgan Qur’oniy duolarning tahririy jihatdan cheklangan to‘plamidir. U zotning Qur’on va Sunnatdagi barcha duolarining to‘liq jamlanmasi emas.",
    "en": "This section is a limited editorial collection of Quranic supplications taught by Allah to Prophet Muhammad ﷺ. It is not a complete compilation of all his supplications from the Quran and Sunnah.",
}

DUA_ZAKARIYA_ITEMS = [
    "righteous_offspring_zakariyya",
    "not_left_childless",
]

# Editorially approved Qur'anic variants with existing physical/reference cards only.
# Variants 23:97–98 and 21:112 await dedicated physical cards in the project.
DUA_MUHAMMAD_ITEMS = [
    "rabbi_zidni_ilma_quran",
    "truthful_entrance_and_exit",
]


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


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
            items_dir / "dua_ayyub.json",
            reference_card(
                "dua_ayyub",
                "ayyub_affliction_mercy",
                "prophets_duas",
                DUA_AYYUB_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "dua_zakariya.json",
            collection_card(
                "dua_zakariya",
                DUA_ZAKARIYA_ITEMS,
                DUA_ZAKARIYA_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "dua_muhammad.json",
            collection_card(
                "dua_muhammad",
                DUA_MUHAMMAD_ITEMS,
                DUA_MUHAMMAD_NOTES[locale],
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
    if DUA_ISA_BLOCKED:
        print(
            "DUA-PACK-026 applied (dua_isa blocked — editorial decision required; "
            "no physical cards for Qur'an 5:114 or 5:118)."
        )
    else:
        print("DUA-PACK-026 applied.")


if __name__ == "__main__":
    main()
