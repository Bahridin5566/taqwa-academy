#!/usr/bin/env python3
"""Generate Topics 8D Uzbek catalog (titles only, same IDs/order as Russian)."""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RU_INDEX = ROOT / "assets/content/ru/development_topics/index.json"
TG_INDEX = ROOT / "assets/content/tg/development_topics/index.json"
UZ_OUT = ROOT / "assets/content/uz/development_topics"

# Typographic Uzbek apostrophe (U+2018). Do not use ASCII 0x27 in user-facing titles.
AP = "\u2018"

# Uzbek titles in the same order as tools/generate_topics_8b.py TOPICS_BY_AREA.
UZBEK_TITLES_BY_AREA: dict[str, list[str]] = {
    "faith": [
        "Iymon nima?",
        "Iymonning olti rukni",
        f"Allohga iymon",
        "Tavhid va uning ahamiyati",
        f"Allohning go{AP}zal ismlari va sifatlari",
        "Farishtalarga iymon",
        "Allohning kitoblariga iymon",
        f"Payg{AP}ambarlar va rasullarga iymon",
        "Oxirat kuniga iymon",
        "Taqdirga iymon",
        "Iymonni qanday mustahkamlash mumkin",
        "Nima uchun iymon kuchayadi va zaiflashadi",
        "Tirik qalb va mustahkam iymon belgilari",
        f"Qur{AP}on iymonni qanday mustahkamlaydi",
        "Allohning oyat va alomatlari haqida tafakkur qilish",
        "Sinovlar vaqtida iymon",
        "Duo iymonning namoyoni sifatida",
        f"Tavakkul va sabablarni qo{AP}llash",
        "Shirk nima va u nega xavfli?",
        "Xurofot va botil irimlar",
        f"Folbinlik, sehr-jodu va folbinlarga murojaat qilish",
        "Diniy shubhalarga qanday munosabatda bo{AP}lish kerak",
        "Iymon masalalaridagi vasvasalar",
        "Diniy bilimga ega bo{AP}lmasdan din haqida gapirish xavfi",
        f"Allohga muhabbat, qo{AP}rquv va umid",
    ],
    "worship": [
        "Ibodat nima?",
        "Ibodatdagi ixlos",
        "Ibodatda Sunnatga ergashish",
        "Niyat va uning ahamiyati",
        "Kichik yaxshi amallarda davomiylik",
        f"Farz va qo{AP}shimcha amallar o{AP}rtasidagi muvozanat",
        "Nima uchun ibodat insonni o{AP}zgartiradi",
        "Yaxshi amallarning qabul bo{AP}lish sabablari",
        "Ibodat savobini nima kamaytiradi",
        "Ruhiy sustkashlik bilan qanday kurashish kerak",
        "Namozning musulmon hayotidagi ahamiyati",
        "Namozga tayyorgarlik",
        "Besh vaqt namozni muntazam ado etish",
        f"Namozni o{AP}z vaqtida ado etish",
        f"Namozda xushu{AP}",
        "Masjidda namoz o{AP}qish",
        "Juma namozi",
        "Vitr va tungi namozlar",
        "Qazo namozlarini qanday ado etish kerak",
        "Namozga munosabatdagi keng tarqalgan xatolar",
        f"Ro{AP}za va uning ruhiy ma{AP}nosi",
        "Zakot va molni poklash",
        "Sadaqa va yashirin xayriya",
        f"Qur{AP}on o{AP}qish ibodat sifatida",
        "Kun davomida Allohni zikr qilish",
        f"Duo: ma{AP}nosi, shartlari va qabul bo{AP}lish sabablari",
        "Tavba ibodat sifatida",
        f"Haj va uning asosiy ma{AP}nolari",
        f"Qurbonlik va jonliq so{AP}yishning ma{AP}nosi",
        "Istixora: qachon va qanday ado etiladi",
    ],
    "heart": [
        "Nima uchun qalbni poklash zarur",
        "Tavba: Allohga qaytish",
        "Ixlos: Alloh oldidagi samimiyat",
        "Muhosaba: o{AP}zini hisob-kitob qilish",
        "Muroqaba: Allohning nazoratini his qilish",
        "Allohga muhabbat",
        f"Allohdan qo{AP}rqish va Undan umid qilish",
        "Alloh oldidagi hayo",
        "Taqdirga rozi bo{AP}lish",
        "Tavakkul",
        "Shukr",
        "Zuhd",
        "Riyo",
        f"O{AP}z amallaridan mag{AP}rurlanish",
        "Kibr",
        "Hasad",
        "Gina va qasos olish istagi",
        "Dunyoga haddan tashqari bog{AP}lanish",
        f"Ochko{AP}zlik",
        "Maqtovni yaxshi ko{AP}rish",
        "Alloh haqida yomon gumonda bo{AP}lish",
        "Umidsizlik",
        f"Qalb g{AP}aflati",
        "Qalb qattiqligi",
        f"Ruhiy bo{AP}shliq",
        "Qalbni qanday tiriltirish mumkin",
        f"Gunohlarning qalbga ta{AP}siri",
        f"Qur{AP}onning qalbga ta{AP}siri",
        "Tafakkurning foydasi",
        "Tashvishni iymon bilan qanday yengish mumkin",
        "Xatodan keyin Allohga qanday qaytish mumkin",
        "Samimiy tavbaning belgilari",
    ],
    "character": [
        "Sabr",
        f"Rostgo{AP}ylik",
        "Muloyimlik",
        "Kamtarlik",
        f"Tavoze{AP}",
        "Rahmdillik",
        "Adolat",
        f"Va{AP}daga vafo",
        "Ishonchlilik",
        "Saxiylik",
        "Shijoat",
        "Iffat",
        "Hayo",
        "Kechirimlilik",
        "Odamlarga minnatdorlik",
        f"G{AP}azabni boshqarish",
        f"Qo{AP}pollik",
        f"Yolg{AP}on",
        f"G{AP}iybat",
        "Tuhmat",
        "Boshqalarni masxara qilish",
        "Birovning musibatidan quvonish",
        "Badgumonlik",
        "Tez ranjish",
        f"O{AP}jarlik",
        "Shoshqaloqlik",
        "Behuda gapirish",
        "Ikkiyuzlamachilik",
        "Adolatsizlik",
        "Noshukrlik",
        "Suhbat odobi",
        "Tinglashni bilish",
        "Qanday nasihat qilish kerak",
        "Tanqidni qanday qabul qilish kerak",
        f"O{AP}z xatosini qanday tan olish kerak",
        "Nizo paytidagi xulq",
        "Kattalarga hurmat",
        "Odamlar haqida yaxshi gumonda bo{AP}lish",
        "Boshqalarning huquqlariga rioya qilish",
        "Internetdagi islomiy axloq",
    ],
    "family": [
        "Ota-onaga yaxshilik va hurmat",
        "Farzandlarning ota-ona oldidagi vazifalari",
        f"Keksa ota-onaga g{AP}amxo{AP}rlik",
        "Qarindoshlik aloqalari",
        "Buzilgan munosabatlarni qanday tiklash mumkin",
        "Ota-onaga itoat qilish chegaralari",
        f"Musulmon bo{AP}lmagan qarindoshlarga munosabat",
        "Oiladagi mulkiy nizolar",
        "Nikohning maqsadlari",
        f"Turmush o{AP}rtog{AP}ini tanlash",
        "Nikohga tayyorgarlik",
        "Er va xotinning huquqlari",
        f"O{AP}zaro hurmat",
        "Muhabbat va rahm-shafqat",
        f"Oilani moddiy ta{AP}minlash",
        "Uydagi vazifalar",
        "Rashk",
        "Oila sirlari",
        "Oilaviy nizolar",
        "Er-xotin o{AP}rtasidagi kechirimlilik",
        "Qarindoshlarning oilaviy hayotga aralashuvi",
        "Taloq",
        "Taloqdan keyingi huquqlar",
        "Farzandlar omonat sifatida",
        f"Ota-onaning mas{AP}uliyati",
        "Farzandlarda iymonni tarbiyalash",
        f"Bolaga namozni o{AP}rgatish",
        "Muloyimlik va intizom",
        "Bolani kamsitish",
        "Farzandlar o{AP}rtasida adolat",
        "Ota-onaning shaxsiy namunasi",
        f"O{AP}smirlik davri",
        "Internet va bolalar",
        f"Farzandlarning ta{AP}limi",
        f"Tortinchoq va o{AP}ziga yopiq bola bilan muloqot",
        "Ota-onaning farzandlar uchun duosi",
        "Uydagi islomiy muhit",
        "Oilaning birgalikdagi ibodati",
        "Oilaviy maslahat",
        f"Mehmondo{AP}stlik",
        f"Qo{AP}shnilarga munosabat",
        "Oila byudjeti",
        "Oila ichidagi qarzlar",
        f"Bemor qarindoshlarga g{AP}amxo{AP}rlik",
    ],
    "life_responsibility": [
        "Halol daromad",
        "Savdoda halollik",
        "Mehnat ibodat sifatida",
        "Mehnatda vijdonlilik",
        "Xaridorni aldash",
        "Tovarning nuqsonini yashirish",
        f"Adolatli o{AP}lchov va tarozi",
        "Pora",
        f"O{AP}zganing molini o{AP}zlashtirish",
        "Ish vaqtidan foydalanish",
        f"Ish beruvchining mas{AP}uliyati",
        "Xodimning huquqlari",
        "Ish haqini kechiktirish",
        "Biznesdagi sheriklik",
        "Ishonch va hisobdorlik",
        "Zarar yetkazmaydigan raqobat",
        f"Va{AP}dalarni bajarish",
        "Boylikka munosabat",
        f"Qarz va qarzdorning mas{AP}uliyati",
        "Qachon qarz xavfli bo{AP}lib qoladi",
        "Qarzlarni qaytarish",
        "Isrofgarchilik",
        "Baxillik",
        "Oila byudjeti",
        f"Jamg{AP}arma",
        "Mol zakoti",
        "Sadaqa",
        "Meros",
        f"O{AP}zganing mol-mulki",
        f"Ribo va sudxo{AP}rlik",
        "Vaqtning qadri",
        "Kunni rejalashtirish",
        "Ishlarni ortga surishga qarshi kurash",
        "Oila, ish va din o{AP}rtasidagi muvozanat",
        "Intizom",
        "Uyqu va tonggi tartib",
        "Kunni erta boshlashning foydasi",
        "Dam olish",
        f"Internet va vaqtni yo{AP}qotish",
        "Ishni qanday oxirigacha yetkazish mumkin",
        f"Qo{AP}shnilarning huquqlari",
        f"Muhtojlarga g{AP}amxo{AP}rlik",
        f"Jamiyat oldidagi mas{AP}uliyat",
        "Qonunga rioya qilish",
        f"Atrof-muhitga g{AP}amxo{AP}rlik",
        "Jamoat joylarining tozaligi",
        "Internetdagi so{AP}zlar uchun mas{AP}uliyat",
        f"Tekshirilmagan ma{AP}lumotni tarqatish",
        "Islomiy ixtilof odobi",
        "Qiyinchilikdagi insonga yordam berish",
        f"Musulmon bo{AP}lmaganlarga nisbatan adolat",
        "Jamiyatga foydali bo{AP}lish",
        "Qiyin qarorlarni qanday qabul qilish kerak",
        "Istixora va maslahat",
        "Muvaffaqiyat va muvaffaqiyatsizlikka munosabat",
        "Mol-mulkni yo{AP}qotish",
        "Ishsizlik",
        "Kasallik va davolanish",
        "Yaqin insonning vafoti",
        "Keksalikka tayyorgarlik",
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

ASCII_APOSTROPHE = re.compile(r"(?<=[ogGO])'|(?<=[ogGO])`")


def validate_apostrophes(title: str, context: str) -> None:
    if "'" in title or "`" in title:
        raise ValueError(f"ASCII apostrophe in {context}: {title!r}")
    if "oʻ" in title or "gʻ" in title:
        raise ValueError(f"Wrong apostrophe form in {context}: {title!r}")


def resolve_ap(title: str) -> str:
    resolved = title.replace("{AP}", AP)
    if "{AP}" in resolved:
        raise ValueError(f"Unresolved {{AP}} placeholder in: {title!r}")
    validate_apostrophes(resolved, "resolved")
    return resolved


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def build_id_title_map() -> dict[str, str]:
    ru = load_json(RU_INDEX)
    mapping: dict[str, str] = {}
    for area, titles in UZBEK_TITLES_BY_AREA.items():
        expected = EXPECTED_COUNTS[area]
        if len(titles) != expected:
            raise ValueError(f"{area}: expected {expected} uz titles, got {len(titles)}")
    area_topics: dict[str, list[tuple[str, str]]] = {}
    for topic in ru["topics"]:
        area = topic["area"]
        area_topics.setdefault(area, []).append((topic["id"], topic["title"]))
    for area, expected in EXPECTED_COUNTS.items():
        if len(area_topics.get(area, [])) != expected:
            raise ValueError(f"{area}: ru has {len(area_topics.get(area, []))}, expected {expected}")
    for area, ru_pairs in area_topics.items():
        uz_titles = UZBEK_TITLES_BY_AREA[area]
        if len(uz_titles) != len(ru_pairs):
            raise ValueError(f"{area}: ru/uz count mismatch")
        for (topic_id, _ru_title), uz_title in zip(ru_pairs, uz_titles, strict=True):
            mapping[topic_id] = resolve_ap(uz_title)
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
        "locale": "uz",
        "language": "uz",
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
    ru = load_json(RU_INDEX)
    tg = load_json(TG_INDEX)
    uz_titles = build_id_title_map()
    ru_ids = [t["id"] for t in ru["topics"]]
    tg_ids = [t["id"] for t in tg["topics"]]
    if ru_ids != tg_ids:
        raise ValueError("RU and TG topic order/id mismatch")

    index_entries = []
    for topic in ru["topics"]:
        topic_id = topic["id"]
        uz_title = uz_titles[topic_id]
        index_entries.append(
            {
                "id": topic_id,
                "area": topic["area"],
                "title": uz_title,
                "sortOrder": topic["sortOrder"],
                "globalSortOrder": topic["globalSortOrder"],
            }
        )

    manifests_dir = UZ_OUT / "manifests"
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
        "language": "uz",
        "sourceLocale": "ru",
        "topicCount": len(index_entries),
        "areas": ru["areas"],
        "topics": index_entries,
    }
    UZ_OUT.mkdir(parents=True, exist_ok=True)
    (UZ_OUT / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    print(f"Generated {len(index_entries)} Uzbek topics in {UZ_OUT}")
    for area in ru["areas"]:
        count = sum(1 for t in index_entries if t["area"] == area)
        print(f"  {area}: {count}")
    print(f"Manifests: {len(list(manifests_dir.glob('*.json')))}")

    doc_path = ROOT / "docs/TOPICS_UZBEK_LOCALIZATION_8D.md"
    if doc_path.exists():
        ru_by_id = {t["id"]: t["title"] for t in ru["topics"]}
        tg_by_id = {t["id"]: t["title"] for t in tg["topics"]}
        lines = ["\n## Full ID mapping (auto-generated)\n\n"]
        lines.append("| resourceId | RU | TG | UZ |\n|---|---|---|---|\n")
        for topic_id in ru_ids:
            lines.append(
                f"| `{topic_id}` | {ru_by_id[topic_id]} | {tg_by_id[topic_id]} | {uz_titles[topic_id]} |\n"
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
