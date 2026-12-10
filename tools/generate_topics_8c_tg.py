#!/usr/bin/env python3
"""Generate Topics 8C Tajik catalog (titles only, same IDs/order as Russian)."""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RU_INDEX = ROOT / "assets/content/ru/development_topics/index.json"
TG_OUT = ROOT / "assets/content/tg/development_topics"

# Tajik titles in the same order as tools/generate_topics_8b.py TOPICS_BY_AREA.
TAJIK_TITLES_BY_AREA: dict[str, list[str]] = {
    "faith": [
        "Имон чист?",
        "Шаш рукни имон",
        "Имон ба Аллоҳ",
        "Тавҳид ва аҳамияти он",
        "Номҳо ва сифатҳои зебои Аллоҳ",
        "Имон ба фариштагон",
        "Имон ба китобҳои Аллоҳ",
        "Имон ба паёмбарон ва расулон",
        "Имон ба рӯзи қиёмат",
        "Имон ба тақдир",
        "Чӣ гуна имонро мустаҳкам кунем",
        "Чаро имон зиёд ва кам мешавад",
        "Нишонаҳои дили зинда ва имони устувор",
        "Қуръон чӣ гуна имонро мустаҳкам мекунад",
        "Тафаккур дар нишонаҳои Аллоҳ",
        "Имон дар вақти озмоишҳо",
        "Дуо ҳамчун зуҳури имон",
        "Таваккул ва ба кор гирифтани сабабҳо",
        "Ширк чист ва чаро хатарнок аст",
        "Хурофот ва фолҳои ботил",
        "Фолбинӣ, сеҳру ҷоду ва муроҷиат ба фолбинон",
        "Муносибат бо шубҳаҳои динӣ",
        "Васвасаҳо дар масъалаҳои имон",
        "Хатари бе дониш сухан гуфтан дар бораи дин",
        "Муҳаббат ба Аллоҳ, тарс ва умед",
    ],
    "worship": [
        "Ибодат чист?",
        "Ихлос дар ибодат",
        "Пайравӣ аз Суннат дар ибодат",
        "Ният ва аҳамияти он",
        "Давомнокӣ дар амалҳои неки хурд",
        "Тавозун миёни амалҳои фарзӣ ва иловагӣ",
        "Чаро ибодат инсонро тағйир медиҳад",
        "Сабабҳои қабули амалҳои нек",
        "Чӣ чиз савоби ибодатро кам мекунад",
        "Чӣ гуна бо танбалии рӯҳонӣ мубориза барем",
        "Аҳамияти намоз дар зиндагии мусулмон",
        "Омодагӣ ба намоз",
        "Мунтазам адо кардани панҷ намози ҳаррӯза",
        "Намозро дар вақташ адо кардан",
        "Хушӯъ дар намоз",
        "Намоз дар масҷид",
        "Намози ҷумъа",
        "Витр ва намозҳои шабона",
        "Чӣ гуна намозҳои қазошударо адо кунем",
        "Хатоҳои маъмул дар муносибат ба намоз",
        "Рӯза ва маънои рӯҳонии он",
        "Закот ва поксозии мол",
        "Садақа ва хайрияи пинҳонӣ",
        "Хондани Қуръон ҳамчун ибодат",
        "Зикри Аллоҳ дар давоми рӯз",
        "Дуо: маъно, шартҳо ва сабабҳои қабул",
        "Тавба ҳамчун ибодат",
        "Ҳаҷ ва маъноҳои асосии он",
        "Қурбонӣ ва маънои забҳи қурбонӣ",
        "Истихора: кай ва чӣ гуна анҷом дода мешавад",
    ],
    "heart": [
        "Чаро поксозии дил зарур аст",
        "Тавба: бозгашт ба сӯи Аллоҳ",
        "Ихлос: самимият дар назди Аллоҳ",
        "Муҳосаба: ҳисобрасии нафс",
        "Муроқаба: эҳсоси назорати Аллоҳ",
        "Муҳаббат ба Аллоҳ",
        "Тарс аз Аллоҳ ва умед ба Ӯ",
        "Ҳаё дар назди Аллоҳ",
        "Ризоят ба тақдир",
        "Таваккул",
        "Шукр",
        "Зуҳд",
        "Риё",
        "Худписандӣ",
        "Такаббур",
        "Ҳасад",
        "Кина ва хоҳиши интиқом",
        "Дилбастагӣ ба дунё",
        "Бахилӣ",
        "Дӯст доштани ситоиш",
        "Гумони бад ба Аллоҳ",
        "Ноумедӣ",
        "Ғафлати дил",
        "Сахтии дил",
        "Холигии рӯҳонӣ",
        "Чӣ гуна дилро зинда кунем",
        "Таъсири гуноҳҳо ба дил",
        "Таъсири Қуръон ба дил",
        "Фоидаи тафаккур",
        "Чӣ гуна изтиробро бо имон паси сар кунем",
        "Чӣ гуна пас аз лағзиш ба сӯи Аллоҳ баргардем",
        "Нишонаҳои тавбаи самимӣ",
    ],
    "character": [
        "Сабр",
        "Ростгӯӣ",
        "Нармӣ",
        "Хоксорӣ",
        "Фурӯтанӣ",
        "Раҳмдилӣ",
        "Адолат",
        "Вафо ба ваъда",
        "Амонатдорӣ",
        "Саховатмандӣ",
        "Шуҷоат",
        "Покдоманӣ",
        "Ҳаё",
        "Бахшиш",
        "Сипосгузорӣ ба одамон",
        "Идора кардани хашм",
        "Дуруштӣ",
        "Дурӯғ",
        "Ғайбат",
        "Тӯҳмат",
        "Масхара кардани дигарон",
        "Шодӣ аз мусибати дигарон",
        "Бадгумонӣ",
        "Зудранҷӣ",
        "Якравӣ",
        "Шитобкорӣ",
        "Беҳудагӯӣ",
        "Дурӯягӣ",
        "Беадолатӣ",
        "Ношукрӣ",
        "Одоби сухан гуфтан",
        "Маҳорати гӯш кардан",
        "Чӣ гуна насиҳат кунем",
        "Чӣ гуна танқидро қабул кунем",
        "Чӣ гуна хатои худро эътироф кунем",
        "Рафтор дар вақти муноқиша",
        "Эҳтироми калонсолон",
        "Гумони нек ба одамон",
        "Риояи ҳуқуқи дигарон",
        "Ахлоқи исломӣ дар интернет",
    ],
    "family": [
        "Некӣ ва эҳтиром ба падару модар",
        "Вазифаҳои фарзандон дар назди падару модар",
        "Ғамхорӣ ба падару модари солхӯрда",
        "Пайвандҳои хешовандӣ",
        "Чӣ гуна муносибатҳои вайроншударо барқарор кунем",
        "Ҳудуди итоат ба падару модар",
        "Муносибат бо хешовандони ғайримусулмон",
        "Баҳсҳои оилавӣ бар сари молу мулк",
        "Ҳадафҳои издивоҷ",
        "Интихоби ҳамсар",
        "Омодагӣ ба издивоҷ",
        "Ҳуқуқи зану шавҳар",
        "Эҳтироми мутақобила",
        "Муҳаббат ва раҳмдилӣ",
        "Таъмини моддии оила",
        "Вазифаҳои хонаводагӣ",
        "Рашк",
        "Сирри оила",
        "Муноқишаҳои оилавӣ",
        "Бахшиши ҳамдигар миёни ҳамсарон",
        "Дахолати хешовандон ба зиндагии оилавӣ",
        "Талоқ",
        "Ҳуқуқҳо пас аз талоқ",
        "Фарзандон ҳамчун амонат",
        "Масъулияти падару модар",
        "Тарбияи имон дар фарзандон",
        "Омӯзонидани намоз ба фарзанд",
        "Нармӣ ва интизом",
        "Таҳқири фарзанд",
        "Адолат миёни фарзандон",
        "Намунаи шахсии падару модар",
        "Давраи наврасӣ",
        "Интернет ва фарзандон",
        "Таҳсили фарзандон",
        "Муошират бо фарзанди камгап ва дарунгаро",
        "Дуои падару модар барои фарзандон",
        "Муҳити исломӣ дар хона",
        "Ибодати муштараки оила",
        "Машварати оилавӣ",
        "Меҳмондорӣ",
        "Муносибат бо ҳамсоягон",
        "Буҷети оила",
        "Қарзҳо дар дохили оила",
        "Ғамхорӣ ба хешовандони бемор",
    ],
    "life_responsibility": [
        "Даромади ҳалол",
        "Росткорӣ дар тиҷорат",
        "Кор ҳамчун ибодат",
        "Поквиҷдонӣ дар меҳнат",
        "Фиреб додани харидор",
        "Пинҳон кардани нуқсони мол",
        "Андоза ва вазни одилона",
        "Ришва",
        "Аз худ кардани моли дигарон",
        "Истифодаи вақти корӣ",
        "Масъулияти корфармо",
        "Ҳуқуқи корманд",
        "Ба таъхир андохтани музди меҳнат",
        "Шарикӣ дар тиҷорат",
        "Амонатдорӣ ва ҳисоботдиҳӣ",
        "Рақобати бе зарар",
        "Вафо ба ваъдаҳо",
        "Муносибат ба сарват",
        "Қарз ва масъулияти қарздор",
        "Кай қарз хатарнок мешавад",
        "Баргардонидани қарз",
        "Исрофкорӣ",
        "Бахилӣ",
        "Буҷети оила",
        "Пасандоз",
        "Закоти мол",
        "Садақа",
        "Мерос",
        "Моли дигарон",
        "Рибохорӣ",
        "Қадри вақт",
        "Банақшагирии рӯз",
        "Мубориза бо ба таъхир гузоштани корҳо",
        "Тавозуни оила, кор ва дин",
        "Интизом",
        "Хоб ва тартиби субҳгоҳӣ",
        "Фоидаи барвақт оғоз кардани рӯз",
        "Истироҳат",
        "Интернет ва талафи вақт",
        "Чӣ гуна корро то анҷом расонем",
        "Ҳуқуқи ҳамсоягон",
        "Ғамхорӣ ба ниёзмандон",
        "Масъулияти ҷамъиятӣ",
        "Риояи қонун",
        "Ғамхорӣ ба муҳити зист",
        "Покизагии ҷойҳои ҷамъиятӣ",
        "Масъулият барои сухан дар интернет",
        "Паҳн кардани маълумоти санҷиданашуда",
        "Одоби исломии ихтилоф",
        "Кӯмак ба шахси дар мушкилӣ қарордошта",
        "Адолат нисбат ба ғайримусулмонон",
        "Судманд будан барои ҷомеа",
        "Чӣ гуна қарорҳои душвор қабул кунем",
        "Истихора ва машварат",
        "Муносибат ба муваффақият ва нокомӣ",
        "Аз даст додани молу мулк",
        "Бекорӣ",
        "Беморӣ ва табобат",
        "Вафоти шахси наздик",
        "Омодагӣ ба пиронсолӣ",
    ],
}

EXPECTED_COUNTS = {
    "faith": 25,
    "worship": 30,
    "heart": 32,
    "character": 40,
    "family": 44,
    "life_responsibility": 60,
}


def load_ru_index() -> dict:
    return json.loads(RU_INDEX.read_text(encoding="utf-8"))


def build_id_title_map() -> dict[str, str]:
    ru = load_ru_index()
    mapping: dict[str, str] = {}
    for area, titles in TAJIK_TITLES_BY_AREA.items():
        expected = EXPECTED_COUNTS[area]
        if len(titles) != expected:
            raise ValueError(f"{area}: expected {expected} tg titles, got {len(titles)}")
    area_topics: dict[str, list[tuple[str, str]]] = {}
    for topic in ru["topics"]:
        area = topic["area"]
        area_topics.setdefault(area, []).append((topic["id"], topic["title"]))
    for area, expected in EXPECTED_COUNTS.items():
        if len(area_topics.get(area, [])) != expected:
            raise ValueError(f"{area}: ru has {len(area_topics.get(area, []))}, expected {expected}")
    for area, ru_pairs in area_topics.items():
        tg_titles = TAJIK_TITLES_BY_AREA[area]
        if len(tg_titles) != len(ru_pairs):
            raise ValueError(f"{area}: ru/tg count mismatch")
        for (topic_id, _ru_title), tg_title in zip(ru_pairs, tg_titles, strict=True):
            mapping[topic_id] = tg_title
    if len(mapping) != 231:
        raise ValueError(f"Expected 231 mappings, got {len(mapping)}")
    return mapping


def manifest_for(topic_id: str, area: str, title: str, sort_order: int) -> dict:
    return {
        "schemaVersion": 1,
        "id": topic_id,
        "type": "topic",
        "area": area,
        "title": title,
        "sourceLocale": "ru",
        "locale": "tg",
        "language": "tg",
        "authoringStatus": "preparing",
        "contentReviewStatus": "notStarted",
        "religiousReviewStatus": "notStarted",
        "translationStatus": "reviewed",
        "publicationStatus": "preparing",
        "fiqhSchool": "hanafi",
        "sortOrder": sort_order,
        "contentFile": None,
        "lessons": [],
        "quizzes": [],
        "practices": [],
        "relatedResourceIds": [],
        "metadata": {
            "encyclopediaChapterId": None,
            "readingTimeMinutes": None,
        },
    }


def main() -> None:
    ru = load_ru_index()
    tg_titles = build_id_title_map()
    ru_ids = [t["id"] for t in ru["topics"]]

    index_entries = []
    for topic in ru["topics"]:
        topic_id = topic["id"]
        tg_title = tg_titles[topic_id]
        index_entries.append(
            {
                "id": topic_id,
                "area": topic["area"],
                "title": tg_title,
                "sortOrder": topic["sortOrder"],
                "globalSortOrder": topic["globalSortOrder"],
            }
        )

    manifests_dir = TG_OUT / "manifests"
    manifests_dir.mkdir(parents=True, exist_ok=True)
    for entry in index_entries:
        path = manifests_dir / f"{entry['id']}.json"
        manifest = manifest_for(
            entry["id"], entry["area"], entry["title"], entry["sortOrder"]
        )
        path.write_text(
            json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )

    index = {
        "schemaVersion": 1,
        "language": "tg",
        "sourceLocale": "ru",
        "topicCount": len(index_entries),
        "areas": ru["areas"],
        "topics": index_entries,
    }
    TG_OUT.mkdir(parents=True, exist_ok=True)
    (TG_OUT / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    print(f"Generated {len(index_entries)} Tajik topics in {TG_OUT}")
    for area in ru["areas"]:
        count = sum(1 for t in index_entries if t["area"] == area)
        print(f"  {area}: {count}")
    print(f"Manifests: {len(list(manifests_dir.glob('*.json')))}")

    # Write mapping doc appendix
    doc_path = ROOT / "docs/TOPICS_TAJIK_LOCALIZATION_8C.md"
    if doc_path.exists():
        lines = ["\n## Full ID mapping (auto-generated)\n\n"]
        lines.append("| resourceId | RU | TG |\n|---|---|---|\n")
        ru_by_id = {t["id"]: t["title"] for t in ru["topics"]}
        for topic_id in ru_ids:
            lines.append(
                f"| `{topic_id}` | {ru_by_id[topic_id]} | {tg_titles[topic_id]} |\n"
            )
        content = doc_path.read_text(encoding="utf-8")
        marker = "## Full ID mapping"
        if marker in content:
            content = content.split(marker)[0].rstrip() + "\n"
        doc_path.write_text(content + "".join(lines), encoding="utf-8")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        sys.exit(1)
