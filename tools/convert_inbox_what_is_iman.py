#!/usr/bin/env python3
"""Build the four what_is_iman topic files from the reviewed TXT source."""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "content_inbox/topics/Что такое иман.txt"
TOPIC_ID = "topic_faith_what_is_iman"
CONTENT_FILE = "what_is_iman"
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
    companion_explanations: tuple[str, str]
    summary_intro: str
    life_examples: tuple[str, str, str]


SPECS = {
    "ru": LocaleSpec(
        title="Что такое иман",
        source_title="Что такое иман",
        next_title="Имон чист?",
        subtitle="Иман — основа религии: он живёт в сердце и проявляется в словах и делах.",
        headings=(
            "Почему это важно",
            "Основная мысль",
            "Что означает слово «иман»",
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
        companion_explanations=("Что мы понимаем", "Что мы понимаем"),
        summary_intro="Запомните главное:",
        life_examples=(
            "Человек регулярно совершает поклонение. Когда он делает это с крепким иманом и ради Аллаха, даже небольшое добро приобретает для него большую ценность.",
            "Человек замечает на дороге препятствие и убирает его, чтобы оно не навредило людям. Такое простое дело может быть проявлением имана.",
            "Человек читает Коран вдумчиво, и прочитанные аяты меняют его решения и поступки. Так знание становится причиной укрепления имана.",
        ),
    ),
    "tg": LocaleSpec(
        title="Имон чист?",
        source_title="Имон чист?",
        next_title="1-mavzu",
        subtitle="Имон асоси дин аст: он дар қалб ҷой мегирад ва дар сухану амал зоҳир мешавад.",
        headings=(
            "Чаро ин мавзӯъ муҳим аст?",
            "Андешаи асосӣ",
            "Имон чӣ маъно дорад?",
            "Қуръон чӣ мегӯяд?",
            "Паёмбари Аллоҳ ﷺ чӣ фармудааст?",
            "Саҳобагони Паёмбар ﷺ инро чӣ гуна мефаҳмиданд?",
            "Уламо имонро чӣ гуна шарҳ додаанд?",
            "Шарҳи сода",
            "Хатоҳои маъмул",
            "Худро бисанҷ",
            "Машқи амалӣ барои ин ҳафта",
            "Хулосаи кӯтоҳ",
        ),
        objective="Пас аз омӯзиши ин мавзӯъ шумо хоҳед донист:",
        quran_intro="Аллоҳи Таъоло мефармояд:",
        verse_explanation="Аз ин оят чӣ меомӯзем?",
        hadith_explanation="Аз ин ҳадис чӣ меомӯзем?",
        companion_explanations=(
            "Аз ин сухан чӣ меомӯзем?",
            "Аз ин ривоят чӣ меомӯзем?",
        ),
        summary_intro="Муҳимтарин нуктаҳоро дар хотир нигоҳ доред:",
        life_examples=(
            "Инсон пайваста ибодат мекунад. Вақте ӯ ин амалҳоро бо имони қавӣ ва барои ризои Аллоҳ анҷом медиҳад, ҳатто некии хурд назди Аллоҳ арзиши бузург пайдо мекунад.",
            "Инсон дар роҳ монеаеро мебинад ва онро дур мекунад, то ба мардум зарар нарасонад. Чунин амали сода метавонад нишонаи имон бошад.",
            "Инсон Қуръонро бо тадаббур мехонад ва оятҳои хондааш қарору рафтори ӯро дигар мекунанд. Ҳамин гуна дониш сабаби тақвияти имон мегардад.",
        ),
    ),
    "uz": LocaleSpec(
        title="Iymon nima?",
        source_title="Imon nima?",
        next_title="What Is Iman?",
        subtitle="Iymon — dinning asosi: u qalbda yashaydi, so‘z va amallarda namoyon bo‘ladi.",
        headings=(
            "Nima uchun bu muhim?",
            "Asosiy g‘oya",
            "«Imon» so‘zi nimani anglatadi?",
            "Qur'on nima deydi?",
            "Allohning Rasuli ﷺ nima deganlar?",
            "Саҳобалар буни қандай тушунганлар?",
            "Уламолар имонни қандай тушунтирганлар?",
            "Оддий тушунтириш",
            "Кенг тарқалган хатолар",
            "Ўзингизни синаб кўринг",
            "Шу ҳафта учун амалий машқ",
            "Қисқача хулоса",
        ),
        objective="Ushbu mavzuni o‘rganganingizdan so‘ng siz quyidagilarni bilib olasiz:",
        quran_intro="Alloh taolo marhamat qiladi:",
        verse_explanation="Bu oyatdan nimani tushunamiz?",
        hadith_explanation="Bu hadisdan nimani tushunamiz?",
        companion_explanations=(
            "Бу сўздан нимани тушунамиз?",
            "Бу ривоятдан нимани тушунамиз?",
        ),
        summary_intro="Энг муҳим нарсаларни эслаб қолинг:",
        life_examples=(
            "Inson muntazam ibodat qiladi. U bu amallarni mustahkam imon bilan va Allohning roziligi uchun bajarsa, hatto kichik yaxshilik ham Alloh huzurida katta qadr topadi.",
            "Inson yo‘lda to‘siqni ko‘rib, odamlarga zarar bermasligi uchun uni olib tashlaydi. Bunday oddiy amal imonning bir ko‘rinishi bo‘lishi mumkin.",
            "Inson Qur'onni tafakkur bilan o‘qiydi va o‘qigan oyatlari uning qarorlari hamda amallarini o‘zgartiradi. Shu tariqa bilim imonni mustahkamlashga sabab bo‘ladi.",
        ),
    ),
    "en": LocaleSpec(
        title="What Is Iman?",
        source_title="What Is Iman?",
        next_title=None,
        subtitle="Iman is the foundation of religion: it lives in the heart and appears in words and deeds.",
        headings=(
            "Why Is This Important?",
            "The Main Idea",
            "What Does the Word “Iman” Mean?",
            "What Does the Qur’an Say?",
            "What Did the Messenger of Allah ﷺ Say?",
            "How Did the Companions Understand This?",
            "How Did the Scholars Explain Faith?",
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
        companion_explanations=(
            "What do we learn from this statement?",
            "What do we learn from this report?",
        ),
        summary_intro="Remember these key points:",
        life_examples=(
            "A person worships regularly. When those deeds are supported by strong iman and performed for Allah, even a small good deed becomes precious before Him.",
            "A person notices a harmful object on the road and removes it so that it will not hurt others. Such a simple act can be a manifestation of iman.",
            "A person reads the Qur'an thoughtfully, and its verses change that person's decisions and actions. In this way, knowledge becomes a means of strengthening iman.",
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
    lines = clean_lines(all_lines[start + 1 : end])
    if spec.source_title == "Imon nima?" and lines and lines[0] == "1-mavzu":
        lines.pop(0)
    return lines


def section_slices(lines: list[str], headings: tuple[str, ...]) -> dict[str, list[str]]:
    positions = [lines.index(heading) for heading in headings]
    result = {}
    for index, heading in enumerate(headings):
        end = positions[index + 1] if index + 1 < len(positions) else len(lines)
        result[heading] = lines[positions[index] + 1 : end]
    return result


def uzbek_latin(text: str) -> str:
    digraphs = {
        "Ё": "Yo", "ё": "yo", "Ж": "J", "ж": "j", "Ч": "Ch", "ч": "ch",
        "Ш": "Sh", "ш": "sh", "Ю": "Yu", "ю": "yu", "Я": "Ya", "я": "ya",
        "Ц": "Ts", "ц": "ts", "Ў": "O‘", "ў": "o‘", "Ғ": "G‘", "ғ": "g‘",
    }
    singles = {
        "А": "A", "а": "a", "Б": "B", "б": "b", "В": "V", "в": "v",
        "Г": "G", "г": "g", "Д": "D", "д": "d", "Е": "E", "е": "e",
        "З": "Z", "з": "z", "И": "I", "и": "i", "Й": "Y", "й": "y",
        "К": "K", "к": "k", "Қ": "Q", "қ": "q", "Л": "L", "л": "l",
        "М": "M", "м": "m", "Н": "N", "н": "n", "О": "O", "о": "o",
        "П": "P", "п": "p", "Р": "R", "р": "r", "С": "S", "с": "s",
        "Т": "T", "т": "t", "У": "U", "у": "u", "Ф": "F", "ф": "f",
        "Х": "X", "х": "x", "Ҳ": "H", "ҳ": "h", "Э": "E", "э": "e",
        "Ы": "I", "ы": "i", "Ъ": "", "ъ": "", "Ь": "", "ь": "",
    }
    return "".join(digraphs.get(char, singles.get(char, char)) for char in text)


def localize_value(value, locale: str):
    if locale != "uz":
        return value
    if isinstance(value, str):
        return uzbek_latin(value)
    if isinstance(value, list):
        return [localize_value(item, locale) for item in value]
    if isinstance(value, dict):
        return {key: localize_value(item, locale) for key, item in value.items()}
    return value


def block(block_id: str, block_type: str, **values) -> dict:
    return {"id": f"iman_{block_id}", "type": block_type, **values}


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
        evidence = "\n".join(lines[start : explanation])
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
        "ru": lambda line: line.startswith("Передал ") and not line.startswith("Передал Ибн Маджа"),
        "tg": lambda line: line.startswith("Аз ") and "ривоят шудааст" in line,
        "uz": lambda line: (
            "rivoyat qiladilar:" in line or line.endswith("дан ривоят қилинади:")
        ),
        "en": lambda line: line.startswith("Narrated by "),
    }
    return [index for index, line in enumerate(lines) if patterns[locale](line)]


def parse_hadith(lines: list[str], spec: LocaleSpec, locale: str) -> list[dict]:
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
                block(f"hadith_{number}", "hadithEvidence", text=evidence),
                block(
                    f"hadith_{number}_explanation",
                    "mainText",
                    text=f"{spec.hadith_explanation}\n\n{explanation}",
                ),
            )
        )
    return result


def parse_companions(lines: list[str], spec: LocaleSpec, locale: str) -> list[dict]:
    result = []
    starts = narrator_indexes(lines, locale)
    for number, start in enumerate(starts, 1):
        end = starts[number] if number < len(starts) else len(lines)
        record = lines[start:end]
        marker_text = spec.companion_explanations[number - 1]
        source_index = next(
            (
                i
                for i, line in enumerate(record)
                if line.startswith(("Источник:", "Манбаъ:", "Манба:", "Source:"))
            ),
            len(record),
        )
        marker = record.index(marker_text) if marker_text in record else source_index + 1
        statement = record[:marker]
        quote_text = "\n".join(statement[:source_index])
        if quote_text:
            result.append(block(f"companion_{number}", "quote", text=quote_text))
        if source_index < len(statement):
            result.append(
                block(
                    f"companion_{number}_source",
                    "importantNote",
                    text=" ".join(statement[source_index:]),
                )
            )
        result.append(
            block(
                f"companion_{number}_explanation",
                "mainText",
                text=(
                    f"{marker_text}\n\n{' '.join(record[marker + 1 :])}"
                    if marker < len(record) and record[marker] == marker_text
                    else " ".join(record[marker:])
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


def build_topic(locale: str, all_lines: list[str]) -> dict:
    spec = SPECS[locale]
    sections = section_slices(extract_locale(all_lines, spec), spec.headings)
    titles = SECTION_TITLES[locale]
    source = dict(zip(spec.headings, (sections[h] for h in spec.headings)))
    why_intro, objectives = split_at(source[spec.headings[0]], spec.objective)
    questions_intro, questions = source[spec.headings[9]][:1], source[spec.headings[9]][1:]
    practice_intro, practice_items = source[spec.headings[10]][:1], source[spec.headings[10]][1:]
    _, summary_items = split_at(source[spec.headings[11]], spec.summary_intro)
    practice_items = [clean_practice_item(item) for item in practice_items if item.strip()]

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
    blocks.extend(parse_companions(source[spec.headings[5]], spec, locale))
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

    data = {
        "lessonId": TOPIC_ID,
        "title": spec.title,
        "subtitle": spec.subtitle,
        "metadata": {
            "authoringStatus": "reviewed",
            "contentReviewStatus": "reviewed",
            "religiousReviewStatus": "pending",
            "translationStatus": "reviewed",
            "sourceVerificationStatus": "pending",
            "version": "2.0.0",
            "lastUpdated": "2026-07-14",
        },
        "sources": [
            {
                "type": "quran",
                "title": "Qur'an",
                "reference": "Al-Baqarah 2:285; Al-Anfal 8:2; At-Tawbah 9:124",
                "verificationStatus": "pending",
            },
            {
                "type": "hadith",
                "title": "Sahih al-Bukhari and Sahih Muslim",
                "reference": "Al-Bukhari 8, 9; Muslim 16, 35",
                "verificationStatus": "pending",
            },
            {
                "type": "commentary",
                "title": "Reports from Ibn Mas'ud; Abu Hanifah; At-Tahawi",
                "reference": "Sources are stated alongside the relevant passages",
                "verificationStatus": "pending",
            },
        ],
        "blocks": blocks,
    }
    return localize_value(data, locale)


def validate(data: dict, locale: str) -> None:
    blocks = data["blocks"]
    ids = [item["id"] for item in blocks]
    assert len(ids) == len(set(ids)), f"{locale}: duplicate block ids"
    assert sum(item["type"] == "section" for item in blocks) == 12
    assert sum(item["type"] == "quranEvidence" for item in blocks) == 3
    assert sum(item["type"] == "hadithEvidence" for item in blocks) == 2
    summaries = [item for item in blocks if item["type"] == "summary"]
    assert len(summaries) == 1 and len(summaries[0]["items"]) == 6
    assert all(item.get("text") for item in blocks if item["type"] == "hadithEvidence")
    if locale == "uz":
        payload = json.dumps(data, ensure_ascii=False)
        assert not re.search(r"[А-Яа-яЁёЎўҚқҒғҲҳ]", payload), "uz: Cyrillic remains"


def main() -> None:
    all_lines = SOURCE.read_text(encoding="utf-8-sig").splitlines()
    for locale in SPECS:
        data = build_topic(locale, all_lines)
        validate(data, locale)
        output = ROOT / f"assets/content/{locale}/development_topics/{CONTENT_FILE}.json"
        output.write_text(
            json.dumps(data, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        print(f"{locale}: {len(data['blocks'])} clean blocks -> {output}")


if __name__ == "__main__":
    main()
