#!/usr/bin/env python3
"""Shared helpers for converting reviewed topic TXT files into app JSON."""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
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
    verse_explanations: tuple[str, ...]
    hadith_explanations: tuple[str, ...]
    companion_explanations: tuple[str, ...]
    summary_intro: str
    life_examples_fallback: tuple[str, str, str]
    quran_intros: tuple[str, ...] | None = None
    skip_title_line: bool = True


@dataclass(frozen=True)
class TopicConfig:
    topic_id: str
    content_file: str
    block_prefix: str
    source_path: Path
    specs: dict[str, LocaleSpec]
    sources: list[dict]
    quran_count: int = 3
    hadith_count: int = 4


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

SKIP_SIMPLE_STARTS = (
    "Представьте",
    "Imagine",
    "Tasavvur",
    "Шахсеро",
    "Picture",
    "One person",
    "Один ",
    "Внешне",
    "Externally",
    "То же",
    "The same",
    "Любой ",
    "Any ",
    "Har ",
    "Ҳар ",
)


def normalize_markdown(line: str) -> str:
    line = line.strip()
    while line.startswith("#"):
        line = line.lstrip("#").strip()
    if line.startswith(">"):
        line = line.lstrip(">").strip()
    line = line.replace("**", "")
    line = re.sub(r"^\*\s+", "", line)
    line = line.removeprefix("•").strip()
    line = re.sub(r"^\*\*(\d+)\.\*\*\s*", r"\1. ", line)
    return line.strip()


def clean_line(line: str) -> str:
    return normalize_markdown(line)


def is_skipped_line(line: str) -> bool:
    stripped = line.strip()
    if not stripped:
        return True
    if stripped == SEPARATOR or stripped == "---":
        return True
    return stripped.startswith("___") and len(stripped) >= 10


def clean_lines(lines: list[str]) -> list[str]:
    return [
        cleaned
        for line in lines
        if not is_skipped_line(line) and (cleaned := clean_line(line))
    ]


def find_line_index(lines: list[str], needle: str, start: int = 0) -> int:
    for index in range(start, len(lines)):
        if clean_line(lines[index]) == needle:
            return index
    raise ValueError(f"Line not found: {needle!r} from position {start}")


def extract_locale(all_lines: list[str], spec: LocaleSpec) -> list[str]:
    start = find_line_index(all_lines, spec.source_title)
    end = (
        find_line_index(all_lines, spec.next_title, start + 1)
        if spec.next_title
        else len(all_lines)
    )
    slice_start = start if not spec.skip_title_line else start + 1
    return clean_lines(all_lines[slice_start:end])


def section_slices(lines: list[str], headings: tuple[str, ...]) -> dict[str, list[str]]:
    positions = [lines.index(heading) for heading in headings]
    result: dict[str, list[str]] = {}
    for index, heading in enumerate(headings):
        end = positions[index + 1] if index + 1 < len(positions) else len(lines)
        result[heading] = lines[positions[index] + 1 : end]
    return result


def find_marker_index(record: list[str], markers: tuple[str, ...]) -> int:
    normalized = {marker.rstrip("?") for marker in markers}
    for index, line in enumerate(record):
        stripped = line.rstrip("?")
        if line in markers or stripped in normalized:
            return index
    raise ValueError(f"Explanation marker not found in: {record[:4]}")


def split_at(lines: list[str], marker: str) -> tuple[list[str], list[str]]:
    index = lines.index(marker)
    return lines[:index], lines[index + 1 :]


def derive_life_examples(
    simple_lines: list[str],
    fallbacks: tuple[str, str, str],
) -> tuple[str, str, str]:
    picks: list[str] = []
    for line in simple_lines:
        if any(line.startswith(prefix) for prefix in SKIP_SIMPLE_STARTS):
            continue
        if len(line) < 50 or line.endswith("?"):
            continue
        picks.append(line)
        if len(picks) == 3:
            return (picks[0], picks[1], picks[2])
    return fallbacks


def narrator_indexes(lines: list[str], locale: str) -> list[int]:
    patterns = {
        "ru": lambda line: (
            (
                line.startswith(("Передал ", "Передала ", "Передали "))
                or line.startswith("Передаётся, что ")
                or line.endswith(" сказал:")
            )
            and ("رضي" in line or "رحمه" in line)
        ),
        "tg": lambda line: (
            (line.startswith("Аз ") and "ривоят шудааст" in line)
            or line.endswith("ривоят мекунад:")
            or (line.startswith("Аз ") and "ривоят шудааст:" in line)
        ),
        "uz": lambda line: (
            "rivoyat qiladilar" in line
            or "rivoyat qilganlar" in line
            or "haqida rivoyat qilinadi" in line
            or (("aytganlar" in line) and ("رضي" in line or "رحمه" in line))
        ),
        "en": lambda line: (
            line.startswith("Narrated by ")
            or (line.endswith(" said:") and ("رضي" in line or "رحمه" in line))
            or (
                line.endswith(":")
                and "narrated" in line.lower()
                and "رحمه" in line
            )
        ),
    }
    return [index for index, line in enumerate(lines) if patterns[locale](line)]


def quran_intro_markers(spec: LocaleSpec) -> tuple[str, ...]:
    return spec.quran_intros or (spec.quran_intro,)


def line_has_quran_intro(line: str, intros: tuple[str, ...]) -> bool:
    return any(line == intro or line.startswith(intro) or intro in line for intro in intros)


def find_quran_intro(lines: list[str], cursor: int, intros: tuple[str, ...]) -> int:
    for index in range(cursor, len(lines)):
        if line_has_quran_intro(lines[index], intros):
            return index
    raise ValueError(f"Quran intro not found: {intros!r} from position {cursor}")


def parse_quran(lines: list[str], spec: LocaleSpec, block_prefix: str) -> list[dict]:
    result: list[dict] = []
    cursor = 0
    number = 1
    intros = quran_intro_markers(spec)
    while cursor < len(lines):
        start = find_quran_intro(lines, cursor, intros)
        region = lines[start + 1 :]
        explanation_offset = find_marker_index(region, spec.verse_explanations)
        explanation = start + 1 + explanation_offset
        next_start = len(lines)
        for index in range(explanation + 1, len(lines)):
            if line_has_quran_intro(lines[index], intros):
                next_start = index
                break
        evidence = "\n".join(lines[start:explanation])
        marker = lines[explanation]
        explanation_text = " ".join(lines[explanation + 1 : next_start])
        result.extend(
            (
                block(block_prefix, f"quran_{number}", "quranEvidence", text=evidence),
                block(
                    block_prefix,
                    f"quran_{number}_explanation",
                    "mainText",
                    text=f"{marker}\n\n{explanation_text}",
                ),
            )
        )
        cursor = next_start
        number += 1
    return result


def parse_hadith(
    lines: list[str],
    explanations: tuple[str, ...],
    locale: str,
    block_prefix: str,
    id_prefix: str = "hadith",
) -> list[dict]:
    result: list[dict] = []
    starts = narrator_indexes(lines, locale)
    for number, start in enumerate(starts, 1):
        end = starts[number] if number < len(starts) else len(lines)
        record = lines[start:end]
        marker_index = find_marker_index(record, explanations)
        marker = record[marker_index]
        evidence = "\n".join(record[:marker_index])
        explanation = " ".join(record[marker_index + 1 :])
        result.extend(
            (
                block(block_prefix, f"{id_prefix}_{number}", "hadithEvidence", text=evidence),
                block(
                    block_prefix,
                    f"{id_prefix}_{number}_explanation",
                    "mainText",
                    text=f"{marker}\n\n{explanation}",
                ),
            )
        )
    return result


def parse_scholars(lines: list[str], block_prefix: str) -> list[dict]:
    result: list[dict] = []
    for number, line in enumerate(lines, 1):
        if line.startswith(("«", "“", '"')):
            kind = "quote"
        elif line.startswith(("Источник:", "Манбаъ:", "Манба:", "Source:")):
            kind = "importantNote"
        else:
            kind = "mainText"
        result.append(block(block_prefix, f"scholars_{number}", kind, text=line))
    return result


def parse_mistakes(lines: list[str], block_prefix: str) -> list[dict]:
    starts = [index for index, line in enumerate(lines) if line.startswith("❌")]
    result: list[dict] = []
    for number, start in enumerate(starts, 1):
        end = starts[number] if number < len(starts) else len(lines)
        text = " ".join(lines[start:end]).removeprefix("❌").strip()
        result.append(block(block_prefix, f"mistake_{number}", "commonMistake", text=text))
    return result


def clean_practice_item(text: str) -> str:
    text = text.replace("\t", " ").strip()
    text = re.sub(r"^[✔✓]\s*", "", text)
    return re.sub(r"^\d+\.\s*", "", text)


def parse_practice_items(lines: list[str]) -> list[str]:
    items: list[str] = []
    current: list[str] = []
    for raw in lines:
        line = raw.replace("\t", " ").strip()
        if not line:
            continue
        if re.match(r"^\d+\.", line) or line.startswith(("✔", "✓")):
            if current:
                items.append(" ".join(current))
            current = [clean_practice_item(line)]
        else:
            current.append(line)
    if current:
        items.append(" ".join(current))
    return items


def block(block_prefix: str, block_id: str, block_type: str, **values) -> dict:
    return {"id": f"{block_prefix}_{block_id}", "type": block_type, **values}


def build_topic(config: TopicConfig, locale: str, all_lines: list[str]) -> dict:
    spec = config.specs[locale]
    sections = section_slices(extract_locale(all_lines, spec), spec.headings)
    titles = SECTION_TITLES[locale]
    source = {heading: sections[heading] for heading in spec.headings}
    why_intro, objectives = split_at(source[spec.headings[0]], spec.objective)
    questions_intro, questions = source[spec.headings[9]][:1], source[spec.headings[9]][1:]
    practice_intro, practice_lines = source[spec.headings[10]][:1], source[spec.headings[10]][1:]
    _, summary_items = split_at(source[spec.headings[11]], spec.summary_intro)
    practice_items = parse_practice_items(practice_lines)
    life_examples = derive_life_examples(
        source[spec.headings[7]],
        spec.life_examples_fallback,
    )
    prefix = config.block_prefix

    blocks: list[dict] = [block(prefix, "section_why", "section", title=titles[0])]
    blocks.extend(
        block(prefix, f"why_{number}", "introduction", text=text)
        for number, text in enumerate(why_intro, 1)
    )
    blocks.append(block(prefix, "objectives", "lessonObjective", title=spec.objective, items=objectives))
    blocks.append(block(prefix, "section_main", "section", title=titles[1]))
    blocks.extend(
        block(prefix, f"main_{number}", "mainText", text=text)
        for number, text in enumerate(source[spec.headings[1]], 1)
    )
    blocks.append(block(prefix, "section_quran", "section", title=titles[2]))
    blocks.extend(parse_quran(source[spec.headings[3]], spec, prefix))
    blocks.append(block(prefix, "section_hadith", "section", title=titles[3]))
    blocks.extend(
        parse_hadith(source[spec.headings[4]], spec.hadith_explanations, locale, prefix)
    )
    blocks.append(block(prefix, "section_companions", "section", title=titles[4]))
    blocks.extend(
        parse_hadith(
            source[spec.headings[5]],
            spec.companion_explanations,
            locale,
            prefix,
            id_prefix="companion",
        )
    )
    blocks.append(block(prefix, "section_scholars", "section", title=titles[5]))
    blocks.extend(parse_scholars(source[spec.headings[6]], prefix))
    blocks.append(block(prefix, "section_simple", "section", title=titles[6]))
    simple_lines = source[spec.headings[2]] + source[spec.headings[7]]
    blocks.extend(
        block(prefix, f"simple_{number}", "mainText", text=text)
        for number, text in enumerate(simple_lines, 1)
    )
    blocks.append(block(prefix, "section_examples", "section", title=titles[7]))
    blocks.append(block(prefix, "life_examples", "list", items=list(life_examples)))
    blocks.append(block(prefix, "section_mistakes", "section", title=titles[8]))
    blocks.extend(parse_mistakes(source[spec.headings[8]], prefix))
    blocks.append(block(prefix, "section_reflect", "section", title=titles[9]))
    blocks.append(
        block(
            prefix,
            "reflection",
            "questions",
            title=titles[9],
            text=" ".join(questions_intro),
            items=questions,
        )
    )
    blocks.append(block(prefix, "section_practice", "section", title=titles[10]))
    blocks.append(
        block(
            prefix,
            "practice",
            "practice",
            title=titles[10],
            text=" ".join(practice_intro),
            items=practice_items,
        )
    )
    blocks.append(block(prefix, "section_summary", "section", title=titles[11]))
    blocks.append(
        block(
            prefix,
            "summary",
            "summary",
            title=titles[11],
            text=spec.summary_intro,
            items=summary_items,
        )
    )

    return {
        "lessonId": config.topic_id,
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
        "sources": config.sources,
        "blocks": blocks,
    }


def validate(data: dict, locale: str, config: TopicConfig) -> None:
    blocks = data["blocks"]
    ids = [item["id"] for item in blocks]
    assert len(ids) == len(set(ids)), f"{config.content_file}/{locale}: duplicate block ids"
    assert sum(item["type"] == "section" for item in blocks) == 12
    assert sum(item["type"] == "quranEvidence" for item in blocks) == config.quran_count
    assert sum(item["type"] == "hadithEvidence" for item in blocks) == config.hadith_count
    summaries = [item for item in blocks if item["type"] == "summary"]
    assert len(summaries) == 1
    assert 5 <= len(summaries[0]["items"]) <= 10
    assert summaries[0].get("text")
    assert all(item.get("text") for item in blocks if item["type"] == "hadithEvidence")


def normalize_uz_apostrophes(text: str) -> str:
    return re.sub(r"(?<=[ogGO])'", "\u2018", text)


def update_manifest(path: Path, title: str, locale: str, content_file: str) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    data["title"] = title
    data["contentFile"] = content_file
    data["authoringStatus"] = "reviewed"
    data["contentReviewStatus"] = "reviewed"
    data["religiousReviewStatus"] = "pending"
    data["translationStatus"] = "reviewed"
    data["publicationStatus"] = "published"
    data["locale"] = locale
    data["sourceLocale"] = "ru"
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def publish_topic(config: TopicConfig) -> None:
    all_lines = config.source_path.read_text(encoding="utf-8-sig").splitlines()
    for locale, spec in config.specs.items():
        data = build_topic(config, locale, all_lines)
        validate(data, locale, config)
        output = ROOT / f"assets/content/{locale}/development_topics/{config.content_file}.json"
        payload = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
        if locale == "uz":
            payload = normalize_uz_apostrophes(payload)
        output.write_text(payload, encoding="utf-8")
        manifest = (
            ROOT / f"assets/content/{locale}/development_topics/manifests/{config.topic_id}.json"
        )
        update_manifest(manifest, spec.title, locale, config.content_file)
        print(
            f"{config.content_file}/{locale}: {len(data['blocks'])} blocks -> "
            f"{output.name}, manifest published"
        )
