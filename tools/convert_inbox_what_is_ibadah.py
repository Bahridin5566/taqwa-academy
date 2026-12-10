#!/usr/bin/env python3
"""Build the four what_is_ibadah topic files from the reviewed TXT source."""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "content_inbox/topics/Что такое поклонение.txt"
TOPIC_ID = "topic_worship_what_is_ibadah"
CONTENT_FILE = "what_is_ibadah"
SEPARATOR = "_" * 20


@dataclass(frozen=True)
class LocaleSpec:
    title: str
    source_title: str
    next_title: str | None
    subtitle: str
    headings: tuple[str, ...]
    objective: str
    quran_intro: str
    verse_explanation: str
    hadith_explanation: str
    summary_intro: str
    life_examples: tuple[str, str, str]
    skip_title_line: bool = True


SPECS = {
    "ru": LocaleSpec(
        title="Что такое поклонение",
        source_title="Что такое поклонение",
        next_title="Ибодат чист?",
        subtitle="Поклонение — цель жизни мусульманина и проявляется во всех делах, совершённых ради Аллаха.",
        headings=(
            "Почему это важно",
            "Основная мысль",
            "Что означает слово «поклонение»",
            "Что говорит Коран",
            "Что сказал Посланник Аллаха ﷺ",
            "Как понимали это сподвижники",
            "Как объясняли учёные",
            "Простое объяснение",
            "Частые ошибки",
            "Проверь себя",
            "Практика на эту неделю",
            "Краткий итог",
        ),
        objective="После изучения этой темы вы узнаете:",
        quran_intro="Аллах сказал:",
        verse_explanation="Что мы понимаем из этого аята",
        hadith_explanation="Что мы понимаем из хадиса",
        summary_intro="Запомните главное:",
        life_examples=(
            "Человек работает дозволенным образом, чтобы обеспечить семью, и делает это ради довольства Аллаха. Такое обычное дело становится поклонением.",
            "Человек отдыхает, чтобы восстановить силы для намаза и других обязанностей. Даже отдых может стать поклонением при правильном намерении.",
            "Перед важным делом человек обновляет намерение и говорит про себя: «Я делаю это ради довольства Аллаха». Так повседневная жизнь превращается в ибаду.",
        ),
    ),
    "tg": LocaleSpec(
        title="Ибодат чист?",
        source_title="Ибодат чист?",
        next_title="Nima uchun bu muhim?",
        subtitle="Ибодат — ҳадафи зиндагии мусалмон ва дар ҳар амале, ки барои ризои Аллоҳ анҷом дода мешавад, зоҳир мегардад.",
        headings=(
            "Чаро ин мавзӯъ муҳим аст?",
            "Андешаи асосӣ",
            "Калимаи «ибодат» чӣ маъно дорад?",
            "Қуръон чӣ мегӯяд?",
            "Паёмбари Аллоҳ ﷺ чӣ фармудааст?",
            "Инро саҳобагони Паёмбар ﷺ чӣ гуна мефаҳмиданд?",
            "Олимон чӣ гуна шарҳ додаанд?",
            "Шарҳи сода",
            "Хатогиҳои маъмул",
            "Худро бисанҷед",
            "Амалиёти ин ҳафта",
            "Хулосаи кӯтоҳ",
        ),
        objective="Пас аз омӯзиши ин мавзӯъ шумо хоҳед донист:",
        quran_intro="Аллоҳи Таъоло мефармояд:",
        verse_explanation="Аз ин оят чӣ меомӯзем?",
        hadith_explanation="Аз ин ҳадис чӣ меомӯзем?",
        summary_intro="Дар хотир нигоҳ доред:",
        life_examples=(
            "Инсон бо роҳи ҳалол кор мекунад, то оилаашро таъмин намояд, ва ин корро барои ризои Аллоҳ анҷом медиҳад. Чунин амали оддӣ ба ибодат табдил мешавад.",
            "Инсон истироҳат мекунад, то барои намоз ва дигар вазифаҳои динӣ қувват гирад. Ҳатто истироҳат низ бо нияти дуруст метавонад ибодат гардад.",
            "Пеш аз кори муҳим инсон нияти худро нав мекунад ва дар дил мегӯяд: «Ин амалро барои ризои Аллоҳ анҷом медиҳам». Ҳамин тавр зиндагии ҳаррӯза ба ибодат мубаддал мегардад.",
        ),
    ),
    "uz": LocaleSpec(
        title="Ibodat nima?",
        source_title="Nima uchun bu muhim?",
        next_title="What Is Worship?",
        subtitle="Ibodat — musulmon hayotining maqsadi va Allohning roziligi uchun qilingan har bir amalda namoyon bo‘ladi.",
        headings=(
            "Nima uchun bu muhim?",
            "Asosiy g'oya",
            '"Ibodat" so\'zi nimani anglatadi?',
            "Qur'on nima deydi?",
            "Rasululloh ﷺ nima dedilar?",
            "Sahobalar buni qanday tushunganlar?",
            "Ulamolar qanday tushuntirganlar?",
            "Oddiy tushuntirish",
            "Keng tarqalgan xatolar",
            "O'zingizni sinab ko'ring",
            "Shu haftadagi amaliy mashq",
            "Qisqacha xulosa",
        ),
        objective="Ushbu mavzuni o'rgangach, siz quyidagilarni bilib olasiz:",
        quran_intro="Alloh taolo marhamat qiladi:",
        verse_explanation="Ushbu oyatdan nimani tushunamiz?",
        hadith_explanation="Ushbu hadisdan nimani tushunamiz?",
        summary_intro="Asosiy fikrlarni yodda tuting:",
        life_examples=(
            "Inson oilasini halol rizq bilan ta'minlash uchun ishlaydi va buni Allohning roziligi uchun qiladi. Bunday oddiy ish ibodatga aylanadi.",
            "Inson namoz va boshqa diniy vazifalar uchun kuch yig'ish maqsadida dam oladi. To'g'ri niyat bilan hatto dam olish ham ibodat bo'lishi mumkin.",
            "Muhim ishni boshlashdan oldin inson niyatini yangilaydi va ichida shunday deydi: «Bu ishni Allohning roziligi uchun qilaman». Shu tariqa kundalik hayot ibodatga aylanadi.",
        ),
        skip_title_line=False,
    ),
    "en": LocaleSpec(
        title="What Is Worship?",
        source_title="What Is Worship?",
        next_title=None,
        subtitle="Worship is the purpose of a Muslim's life and appears in every deed performed for Allah's pleasure.",
        headings=(
            "Why Is This Important?",
            "The Main Idea",
            'What Does the Word "Worship" Mean?',
            "What Does the Qur'an Say?",
            "What Did the Messenger of Allah ﷺ Say?",
            "How Did the Companions Understand This?",
            "How Did the Scholars Explain Worship?",
            "A Simple Explanation",
            "Common Mistakes",
            "Reflect on Yourself",
            "Practice for This Week",
            "Summary",
        ),
        objective="After studying this topic, you will learn:",
        quran_intro="Allah says:",
        verse_explanation="What do we learn from this verse?",
        hadith_explanation="What do we learn from this hadith?",
        summary_intro="Remember these key points:",
        life_examples=(
            "A person works in a lawful way to provide for his family while seeking Allah's pleasure. Such an ordinary deed becomes an act of worship.",
            "A person rests in order to regain strength for prayer and other duties. Even rest can become worship with the right intention.",
            "Before an important task, a person renews his intention and says to himself: \"I am doing this seeking Allah's pleasure.\" In this way, daily life becomes worship.",
        ),
    ),
}

SECTION_TITLES = {
    "ru": (
        "Почему важно изучить эту тему",
        "Основная мысль",
        "Что говорит Коран",
        "Что сказал Посланник Аллаха ﷺ",
        "Как понимали это сподвижники",
        "Как объяснили учёные",
        "Простое объяснение",
        "Жизненные примеры",
        "Частые ошибки",
        "Проверь себя",
        "Практика недели",
        "Краткий итог",
    ),
    "tg": (
        "Чаро омӯхтани ин мавзӯъ муҳим аст?",
        "Андешаи асосӣ",
        "Қуръон чӣ мегӯяд?",
        "Паёмбари Аллоҳ ﷺ чӣ фармудааст?",
        "Саҳобагон инро чӣ гуна мефаҳмиданд?",
        "Уламо чӣ гуна шарҳ додаанд?",
        "Шарҳи сода",
        "Мисолҳои зиндагӣ",
        "Хатоҳои маъмул",
        "Худро бисанҷ",
        "Машқи ҳафта",
        "Хулосаи кӯтоҳ",
    ),
    "uz": (
        "Bu mavzuni o‘rganish nega muhim?",
        "Asosiy g‘oya",
        "Qur'on nima deydi?",
        "Allohning Rasuli ﷺ nima deganlar?",
        "Sahobalar buni qanday tushunganlar?",
        "Ulamolar qanday tushuntirganlar?",
        "Oddiy tushuntirish",
        "Hayotiy misollar",
        "Keng tarqalgan xatolar",
        "O‘zingizni sinab ko‘ring",
        "Haftalik amaliyot",
        "Qisqacha xulosa",
    ),
    "en": (
        "Why This Topic Matters",
        "The Main Idea",
        "What the Qur'an Says",
        "What the Messenger of Allah ﷺ Said",
        "How the Companions Understood It",
        "How the Scholars Explained It",
        "A Simple Explanation",
        "Everyday Examples",
        "Common Mistakes",
        "Reflect on Yourself",
        "Practice for the Week",
        "Brief Summary",
    ),
}


def clean_lines(lines: list[str]) -> list[str]:
    return [
        line.strip().removeprefix("•").strip()
        for line in lines
        if line.strip() and not line.strip().startswith(SEPARATOR)
    ]


def extract_locale(all_lines: list[str], spec: LocaleSpec) -> list[str]:
    start = all_lines.index(spec.source_title)
    end = all_lines.index(spec.next_title, start + 1) if spec.next_title else len(all_lines)
    slice_start = start if not spec.skip_title_line else start + 1
    return clean_lines(all_lines[slice_start:end])


def section_slices(lines: list[str], headings: tuple[str, ...]) -> dict[str, list[str]]:
    positions = [lines.index(heading) for heading in headings]
    result = {}
    for index, heading in enumerate(headings):
        end = positions[index + 1] if index + 1 < len(positions) else len(lines)
        result[heading] = lines[positions[index] + 1 : end]
    return result


def block(block_id: str, block_type: str, **values) -> dict:
    return {"id": f"ibadah_{block_id}", "type": block_type, **values}


def split_at(lines: list[str], marker: str) -> tuple[list[str], list[str]]:
    index = lines.index(marker)
    return lines[:index], lines[index + 1 :]


def parse_quran(lines: list[str], spec: LocaleSpec) -> list[dict]:
    result = []
    cursor = 0
    number = 1
    while cursor < len(lines):
        start = lines.index(spec.quran_intro, cursor)
        explanation = lines.index(spec.verse_explanation, start + 1)
        next_start = (
            lines.index(spec.quran_intro, explanation + 1)
            if spec.quran_intro in lines[explanation + 1 :]
            else len(lines)
        )
        evidence = "\n".join(lines[start:explanation])
        explanation_text = " ".join(lines[explanation + 1 : next_start])
        result.extend(
            (
                block(f"quran_{number}", "quranEvidence", text=evidence),
                block(
                    f"quran_{number}_explanation",
                    "mainText",
                    text=f"{spec.verse_explanation}\n\n{explanation_text}",
                ),
            )
        )
        cursor = next_start
        number += 1
    return result


def narrator_indexes(lines: list[str], locale: str) -> list[int]:
    patterns = {
        "ru": lambda line: line.startswith("Передал "),
        "tg": lambda line: line.startswith("Аз ") and "ривоят шудааст" in line,
        "uz": lambda line: "rivoyat qiladilar:" in line,
        "en": lambda line: line.startswith("Narrated by "),
    }
    return [index for index, line in enumerate(lines) if patterns[locale](line)]


def parse_hadith(
    lines: list[str],
    spec: LocaleSpec,
    locale: str,
    id_prefix: str = "hadith",
) -> list[dict]:
    result = []
    starts = narrator_indexes(lines, locale)
    for number, start in enumerate(starts, 1):
        end = starts[number] if number < len(starts) else len(lines)
        record = lines[start:end]
        marker = record.index(spec.hadith_explanation)
        evidence = "\n".join(record[:marker])
        explanation = " ".join(record[marker + 1 :])
        result.extend(
            (
                block(f"{id_prefix}_{number}", "hadithEvidence", text=evidence),
                block(
                    f"{id_prefix}_{number}_explanation",
                    "mainText",
                    text=f"{spec.hadith_explanation}\n\n{explanation}",
                ),
            )
        )
    return result


def parse_scholars(lines: list[str]) -> list[dict]:
    result = []
    for number, line in enumerate(lines, 1):
        if line.startswith(("«", "“", '"')):
            kind = "quote"
        elif line.startswith(("Источник:", "Манбаъ:", "Манба:", "Source:")):
            kind = "importantNote"
        else:
            kind = "mainText"
        result.append(block(f"scholars_{number}", kind, text=line))
    return result


def parse_mistakes(lines: list[str]) -> list[dict]:
    starts = [index for index, line in enumerate(lines) if line.startswith("❌")]
    result = []
    for number, start in enumerate(starts, 1):
        end = starts[number] if number < len(starts) else len(lines)
        text = " ".join(lines[start:end]).removeprefix("❌").strip()
        result.append(block(f"mistake_{number}", "commonMistake", text=text))
    return result


def clean_practice_item(text: str) -> str:
    return re.sub(r"^\d+\.\s*", "", text.replace("\t", " ").strip())


def parse_practice_items(lines: list[str]) -> list[str]:
    items: list[str] = []
    current: list[str] = []
    for raw in lines:
        line = raw.replace("\t", " ").strip()
        if not line:
            continue
        if re.match(r"^\d+\.", line):
            if current:
                items.append(" ".join(current))
            current = [clean_practice_item(line)]
        else:
            current.append(line)
    if current:
        items.append(" ".join(current))
    return items


def build_topic(locale: str, all_lines: list[str]) -> dict:
    spec = SPECS[locale]
    sections = section_slices(extract_locale(all_lines, spec), spec.headings)
    titles = SECTION_TITLES[locale]
    source = dict(zip(spec.headings, (sections[h] for h in spec.headings)))
    why_intro, objectives = split_at(source[spec.headings[0]], spec.objective)
    questions_intro, questions = source[spec.headings[9]][:1], source[spec.headings[9]][1:]
    practice_intro, practice_lines = source[spec.headings[10]][:1], source[spec.headings[10]][1:]
    _, summary_items = split_at(source[spec.headings[11]], spec.summary_intro)
    practice_items = parse_practice_items(practice_lines)

    blocks = [block("section_why", "section", title=titles[0])]
    blocks.extend(
        block(f"why_{number}", "introduction", text=text)
        for number, text in enumerate(why_intro, 1)
    )
    blocks.append(
        block("objectives", "lessonObjective", title=spec.objective, items=objectives)
    )
    blocks.append(block("section_main", "section", title=titles[1]))
    blocks.extend(
        block(f"main_{number}", "mainText", text=text)
        for number, text in enumerate(source[spec.headings[1]], 1)
    )
    blocks.append(block("section_quran", "section", title=titles[2]))
    blocks.extend(parse_quran(source[spec.headings[3]], spec))
    blocks.append(block("section_hadith", "section", title=titles[3]))
    blocks.extend(parse_hadith(source[spec.headings[4]], spec, locale))
    blocks.append(block("section_companions", "section", title=titles[4]))
    blocks.extend(parse_hadith(source[spec.headings[5]], spec, locale, id_prefix="companion"))
    blocks.append(block("section_scholars", "section", title=titles[5]))
    blocks.extend(parse_scholars(source[spec.headings[6]]))
    blocks.append(block("section_simple", "section", title=titles[6]))
    simple_lines = source[spec.headings[2]] + source[spec.headings[7]]
    blocks.extend(
        block(f"simple_{number}", "mainText", text=text)
        for number, text in enumerate(simple_lines, 1)
    )
    blocks.append(block("section_examples", "section", title=titles[7]))
    blocks.append(block("life_examples", "list", items=list(spec.life_examples)))
    blocks.append(block("section_mistakes", "section", title=titles[8]))
    blocks.extend(parse_mistakes(source[spec.headings[8]]))
    blocks.append(block("section_reflect", "section", title=titles[9]))
    blocks.append(
        block(
            "reflection",
            "questions",
            title=titles[9],
            text=" ".join(questions_intro),
            items=questions,
        )
    )
    blocks.append(block("section_practice", "section", title=titles[10]))
    blocks.append(
        block(
            "practice",
            "practice",
            title=titles[10],
            text=" ".join(practice_intro),
            items=practice_items,
        )
    )
    blocks.append(block("section_summary", "section", title=titles[11]))
    blocks.append(
        block(
            "summary",
            "summary",
            title=titles[11],
            text=spec.summary_intro,
            items=summary_items,
        )
    )

    return {
        "lessonId": TOPIC_ID,
        "title": spec.title,
        "subtitle": spec.subtitle,
        "metadata": {
            "authoringStatus": "reviewed",
            "contentReviewStatus": "reviewed",
            "religiousReviewStatus": "pending",
            "translationStatus": "reviewed",
            "sourceVerificationStatus": "pending",
            "version": "1.0.0",
            "lastUpdated": "2026-07-14",
        },
        "sources": [
            {
                "type": "quran",
                "title": "Qur'an",
                "reference": "Adh-Dhariyat 51:56; Al-An'am 6:162; Al-Baqarah 2:21",
                "verificationStatus": "pending",
            },
            {
                "type": "hadith",
                "title": "Sahih al-Bukhari, Sahih Muslim, Sunan at-Tirmidhi",
                "reference": "Al-Bukhari 1, 7372; Muslim 19, 1907, 1006; At-Tirmidhi 2516",
                "verificationStatus": "pending",
            },
            {
                "type": "commentary",
                "title": "Ibn Taymiyyah; An-Nawawi",
                "reference": "Sources are stated alongside the relevant passages",
                "verificationStatus": "pending",
            },
        ],
        "blocks": blocks,
    }


def validate(data: dict, locale: str) -> None:
    blocks = data["blocks"]
    ids = [item["id"] for item in blocks]
    assert len(ids) == len(set(ids)), f"{locale}: duplicate block ids"
    assert sum(item["type"] == "section" for item in blocks) == 12
    assert sum(item["type"] == "quranEvidence" for item in blocks) == 3
    assert sum(item["type"] == "hadithEvidence" for item in blocks) == 4
    summaries = [item for item in blocks if item["type"] == "summary"]
    assert len(summaries) == 1 and len(summaries[0]["items"]) == 6
    assert summaries[0].get("text")
    assert all(item.get("text") for item in blocks if item["type"] == "hadithEvidence")


def normalize_uz_apostrophes(text: str) -> str:
    return re.sub(r"(?<=[ogGO])'", "\u2018", text)


def update_manifest(path: Path, title: str, locale: str) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    data["title"] = title
    data["contentFile"] = CONTENT_FILE
    data["authoringStatus"] = "reviewed"
    data["contentReviewStatus"] = "reviewed"
    data["religiousReviewStatus"] = "pending"
    data["translationStatus"] = "reviewed"
    data["publicationStatus"] = "published"
    data["locale"] = locale
    data["sourceLocale"] = "ru"
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    all_lines = SOURCE.read_text(encoding="utf-8-sig").splitlines()
    for locale in SPECS:
        data = build_topic(locale, all_lines)
        validate(data, locale)
        output = ROOT / f"assets/content/{locale}/development_topics/{CONTENT_FILE}.json"
        payload = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
        if locale == "uz":
            payload = normalize_uz_apostrophes(payload)
        output.write_text(payload, encoding="utf-8")
        manifest = (
            ROOT
            / f"assets/content/{locale}/development_topics/manifests/{TOPIC_ID}.json"
        )
        update_manifest(manifest, SPECS[locale].title, locale)
        print(f"{locale}: {len(data['blocks'])} clean blocks -> {output.name}, manifest published")


if __name__ == "__main__":
    main()
