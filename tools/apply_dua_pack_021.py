#!/usr/bin/env python3
"""Apply DUA-PACK-021: prayer preparation catalog wrappers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

PACK021_ORDER = [
    "after_wudu",
    "entering_mosque",
    "leaving_mosque",
    "adhan_response",
    "after_adhan",
    "between_adhan_iqamah",
    "iqamah_started",
    "straighten_rows",
    "opening_takbir",
    "opening_supplication",
]

CATALOG_TITLES = {
    "ru": {
        "after_wudu": "После омовения",
        "entering_mosque": "При входе в мечеть",
        "leaving_mosque": "При выходе из мечети",
        "adhan_response": "Ответ муаззину",
        "after_adhan": "После азана",
        "between_adhan_iqamah": "Между азаном и икаматом",
        "iqamah_started": "Начало икамата",
        "straighten_rows": "Выравнивание рядов",
        "opening_takbir": "Вступительный такбир",
        "opening_supplication": "Вступительная дуа намаза",
    },
    "tg": {
        "after_wudu": "Баъд аз таҳорат",
        "entering_mosque": "Ҳангоми ворид шудан ба масjid",
        "leaving_mosque": "Ҳангоми баромадан аз масjid",
        "adhan_response": "Посух ба муаззин",
        "after_adhan": "Баъд аз азон",
        "between_adhan_iqamah": "Миёни азон ва иқомат",
        "iqamah_started": "Оғози иқомат",
        "straighten_rows": "Мутобиқ кардани сафҳо",
        "opening_takbir": "Такбири оғози намоз",
        "opening_supplication": "Дуои оғози намоз",
    },
    "uz": {
        "after_wudu": "Tahoratdan keyin",
        "entering_mosque": "Masjidga kirishda",
        "leaving_mosque": "Masjiddan chiqishda",
        "adhan_response": "Muazzinga javob",
        "after_adhan": "Azondan keyin",
        "between_adhan_iqamah": "Azon va iqomat orasida",
        "iqamah_started": "Iqomat boshlanganda",
        "straighten_rows": "Saf tortish",
        "opening_takbir": "Namoz ochilish takbiri",
        "opening_supplication": "Namoz boshidagi duo",
    },
    "en": {
        "after_wudu": "After ablution",
        "entering_mosque": "Upon entering the mosque",
        "leaving_mosque": "Upon leaving the mosque",
        "adhan_response": "Response to the muadhin",
        "after_adhan": "After the adhan",
        "between_adhan_iqamah": "Between the adhan and iqamah",
        "iqamah_started": "When the iqamah begins",
        "straighten_rows": "Straightening the rows",
        "opening_takbir": "Opening takbir of prayer",
        "opening_supplication": "Opening supplication of prayer",
    },
}

ADHAN_RESPONSE_NOTES = {
    "ru": (
        "Подборка установленных ответов во время азана. "
        "Каждая фраза сохраняет собственный источник во вложенной карточке."
    ),
    "tg": (
        "Маҷмӯаи посухҳои собитшуда ҳангоми азон. "
        "Ҳар ибора манбаи худро дар карточкаи дохилӣ нигоҳ медорад."
    ),
    "uz": (
        "Azon vaqtidagi sobit javoblar to‘plami. "
        "Har bir ibora ichki kartochkada o‘z manbasini saqlaydi."
    ),
    "en": (
        "A collection of established responses during the adhan. "
        "Each phrase keeps its own source in the nested card."
    ),
}

BETWEEN_ADHAN_IQAMAH_NOTES = {
    "ru": (
        "Подборка установленных дуа между азаном и икаматом. "
        "Не создаёт новый арабский текст и не объединяет ответ муаззину с дуа после азана."
    ),
    "tg": (
        "Маҷмӯаи дуоҳои собитшудаи миёни азон ва иқомат. "
        "Матни нави арабӣ намесозад ва посух ба муаззинро бо дуои баъд аз азон якҷо намекунад."
    ),
    "uz": (
        "Azon va iqomat orasidagi sobit duolar to‘plami. "
        "Yangi arab matn yaratmaydi va muazzinga javobni azondan keyingi duo bilan birlashtirmaydi."
    ),
    "en": (
        "A collection of established supplications between the adhan and iqamah. "
        "It does not create new Arabic text or merge the muadhin response with the after-adhan supplication."
    ),
}

IQAMAH_STARTED_NOTES = {
    "ru": (
        "При начале икамата повторяют слова, которые произносит муэдзин, "
        "по той же установленной модели, что и во время азана."
    ),
    "tg": (
        "Ҳангоми оғози иқомат калимаҳои муаззин такрор карда мешаванд "
        "бо ҳамон модели собитшуда, ки дар вақти азон истифода мешавад."
    ),
    "uz": (
        "Iqomat boshlanganda muazzin aytgan so‘zlar takrorlanadi — "
        "azon vaqtidagi sobit model bilan bir xil."
    ),
    "en": (
        "When the iqamah begins, repeat the words spoken by the muadhin "
        "using the same established model as during the adhan."
    ),
}

OPENING_TAKBIR_NOTES = {
    "ru": (
        "Вступительный такбир намаза — произнесение «Аллаху акбар» при входе в намаз. "
        "Открывает установленную формулу без создания нового арабского текста."
    ),
    "tg": (
        "Такбири оғози намоз — гуфтани «Аллоҳу акбар» ҳангоми даромадан ба намоз. "
        "Формулаи собитшударо бидуни матни нави арабӣ мекушояд."
    ),
    "uz": (
        "Namoz ochilish takbiri — namozga kirishda «Allohu akbar» aytilishi. "
        "Yangi arab matn yaratmasdan sobit formulani ochadi."
    ),
    "en": (
        "The opening takbir of prayer — saying “Allahu Akbar” when entering the prayer. "
        "Opens the established formula without creating new Arabic text."
    ),
}

OPENING_SUPPLICATION_NOTES = {
    "ru": (
        "Утверждённый вариант вступительной дуа намаза (субханака). "
        "Не объединяет другие варианты вступительных дуа."
    ),
    "tg": (
        "Варианти тасдиқшудаи дуои оғози намоз (субҳонака). "
        "Вариантҳои дигари дуои оғозро якҷо намекунад."
    ),
    "uz": (
        "Namoz boshidagi duoning tasdiqlangan varianti (subhanaka). "
        "Boshqa ochilish duosi variantlarini birlashtirmaydi."
    ),
    "en": (
        "The approved opening supplication of prayer (Subhanaka). "
        "It does not merge other opening supplication variants."
    ),
}


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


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


def reference_card(
    card_id: str,
    related_id: str,
    context: str,
    notes: str,
    context_source: str | None = None,
    repeat: int | None = None,
) -> dict:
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


def create_items() -> None:
    for locale in LOCALES:
        items_dir = ITEMS / locale / "duas/items"

        write_json(
            items_dir / "adhan_response.json",
            collection_card(
                "adhan_response",
                ["during_adhan"],
                ADHAN_RESPONSE_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "between_adhan_iqamah.json",
            collection_card(
                "between_adhan_iqamah",
                ["after_adhan"],
                BETWEEN_ADHAN_IQAMAH_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "iqamah_started.json",
            reference_card(
                "iqamah_started",
                "during_adhan",
                "iqamah_response",
                IQAMAH_STARTED_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "opening_takbir.json",
            reference_card(
                "opening_takbir",
                "travel_uphill_downhill",
                "opening_takbir",
                OPENING_TAKBIR_NOTES[locale],
                repeat=1,
            ),
        )

        write_json(
            items_dir / "opening_supplication.json",
            reference_card(
                "opening_supplication",
                "prayer_opening_praise",
                "opening_supplication",
                OPENING_SUPPLICATION_NOTES[locale],
            ),
        )


def patch_catalog(path: Path) -> None:
    locale = path.parts[-3]
    data = json.loads(path.read_text(encoding="utf-8"))
    titles = CATALOG_TITLES[locale]

    for section in data["sections"]:
        if section["id"] != "prayer_mosque":
            continue

        existing = {item["id"]: item for item in section.get("items", [])}
        ordered: list[dict] = []
        seen: set[str] = set()

        for item_id in PACK021_ORDER:
            if item_id in existing:
                item = dict(existing[item_id])
            else:
                item = {"id": item_id, "title": titles[item_id], "timeSlots": []}
            item["title"] = titles[item_id]
            ordered.append(item)
            seen.add(item_id)

        for item in section.get("items", []):
            if item["id"] not in seen:
                ordered.append(item)

        section["items"] = ordered
        break

    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    create_items()
    for locale in LOCALES:
        patch_catalog(ITEMS / locale / "duas/catalog.json")
    print("DUA-PACK-021 applied.")


if __name__ == "__main__":
    main()
