#!/usr/bin/env python3
"""Convert the Tajik ethics book PDF into structured JSON for the Flutter app."""

from __future__ import annotations

import json
import re
import unicodedata
from pathlib import Path

from pypdf import PdfReader

PDF_PATH = Path(r"c:\Users\user\Downloads\Энсиклопедияи_Ахлоқи_Исломӣ_Китоби_пурра.pdf")
OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "book"

CHAPTERS = [
    ("intro", 0, "Муқаддима", "Муқаддима", "", 0),
    ("01-sidq", 1, "Сидқ", "Боби 1. Сидқ", "الصدق", 1),
    ("02-haya", 2, "Ҳаё", "Боби 2. Ҳаё", "الحياء", 1),
    ("03-muhasaba", 3, "Муҳосаба", "Боби 3. Муҳосаба", "المحاسبة", 1),
    ("04-jihad-nafs", 4, "Ҷиҳодун-нафс", "Боби 4. Ҷиҳодун-нафс", "جهاد النفس", 1),
    ("05-sabr", 5, "Сабр", "Боби 5. Сабр", "الصبر", 1),
    ("06-hifz-vaqt", 6, "Ҳифзул-вақт", "Боби 6. Ҳифзул-вақт", "حفظ الوقت", 2),
    ("07-talab-ilm", 7, "Талабул-илм", "Боби 7. Талабул-илм", "طلب العلم", 2),
    ("08-kasb-halol", 8, "Касбул-ҳалол", "Боби 8. Касбул-ҳалол", "كسب الحلال", 2),
    ("09-amanat", 9, "Амонат", "Боби 9. Амонат", "الأمانة", 3),
    ("10-adl", 10, "Адл", "Боби 10. Адл", "العدل", 3),
    ("11-rahmat", 11, "Раҳмат", "Боби 11. Раҳмат", "الرحمة", 3),
    ("12-hilm", 12, "Ҳилм", "Боби 12. Ҳилм", "الحلم", 3),
    ("13-tavazo", 13, "Тавозӯъ", "Боби 13. Тавозӯъ", "التواضع", 3),
    ("14-afv", 14, "Афв", "Боби 14. Афв", "العفو", 3),
    ("15-isor", 15, "Исор", "Боби 15. Исор", "الإيثار", 3),
    ("16-husnuz-zan", 16, "Ҳуснуз-зан", "Боби 16. Ҳуснуз-зан", "حسن الظن", 3),
    ("17-silatur-rahim", 17, "Силатур-раҳим", "Боби 17. Силатур-раҳим", "صلة الرحم", 3),
    ("18-tavakkul", 18, "Таваккул", "Боби 18. Таваккул", "التوكل", 4),
    ("19-shukr", 19, "Шукр", "Боби 19. Шукр", "الشكر", 4),
    ("20-rizo", 20, "Ризо", "Боби 20. Ризо", "الرضا", 4),
    ("21-muhabbat", 21, "Муҳаббат", "Боби 21. Муҳаббат", "المحبة", 4),
    ("conclusion", 22, "Хотима", "Хотима", "", 0),
]

PARTS = {
    0: {"id": 0, "title": "Муқаддима ва хотима", "subtitle": ""},
    1: {"id": 1, "title": "Қисми I", "subtitle": "Тазкиятун-нафс"},
    2: {"id": 2, "title": "Қисми II", "subtitle": "Идоракунии ҳаёт"},
    3: {"id": 3, "title": "Қисми III", "subtitle": "Ахлоқи нек дар муносибат бо мардум"},
    4: {"id": 4, "title": "Қисми IV", "subtitle": "Мақомҳои олии имон"},
}

PAGE_MARKER = re.compile(r"^\s*--\s*\d+\s+of\s+\d+\s*--\s*$")
ONLY_NUMBER = re.compile(r"^\s*\d+\s*$")
ONLY_BULLET = re.compile(r"^\s*[•·]\s*$")
ARABIC_FIXES = {
    "ملسو هيلع هللا ىلص": "ﷺ",
    "هيلع هللا ىلص": "ﷺ",
    "صلى الله عليه وسلم": "ﷺ",
    " Муҳаммад ﷺаҳли": " Муҳаммад ﷺ, аҳли",
    " Паёмбари Аллоҳ ﷺфармуданд": " Паёмбари Аллоҳ ﷺ фармуданд:",
    " Паёмбар ﷺ.": " Паёмбар ﷺ.",
}
SECTION_PATTERNS = [
    (re.compile(r"^Моҳияти ин сифат$", re.I), "nature"),
    (re.compile(r"^Чаро\b", re.I), "why"),
    (re.compile(r"^Нишона", re.I), "signs"),
    (re.compile(r"^Роҳ", re.I), "ways"),
    (re.compile(r"^Машқ", re.I), "exercise"),
    (re.compile(r"^Савол", re.I), "questions"),
    (re.compile(r"^Хулоса", re.I), "summary"),
    (re.compile(r"^Дар хотир нигоҳ доред$", re.I), "remember"),
    (re.compile(r"^Дар давоми ҳафта", re.I), "weekly"),
]


def normalize_line(line: str) -> str:
    line = line.replace("\u00a0", " ").strip()
    for bad, good in ARABIC_FIXES.items():
        line = line.replace(bad, good)
    return re.sub(r"\s+", " ", line)


def extract_full_text() -> str:
    reader = PdfReader(str(PDF_PATH))
    chunks: list[str] = []
    for page in reader.pages:
        text = page.extract_text() or ""
        chunks.append(text)
    return "\n".join(chunks)


def clean_lines(text: str) -> list[str]:
    lines: list[str] = []
    for raw in text.splitlines():
        line = normalize_line(raw)
        if not line:
            continue
        if PAGE_MARKER.match(line):
            continue
        if ONLY_NUMBER.match(line):
            continue
        if ONLY_BULLET.match(line):
            continue
        if line == "Энсиклопедияи Ахлоқи Исломӣ":
            continue
        if line == "Феҳристи китоб":
            continue
        lines.append(line)
    return lines


def find_content_start(lines: list[str]) -> int:
    hits = [i for i, line in enumerate(lines) if line.startswith("Муқаддима")]
    if len(hits) >= 2:
        return hits[1]
    if hits:
        return hits[0]
    return 0


def find_chapter_starts(lines: list[str]) -> dict[str, int]:
    starts: dict[str, int] = {}
    content_start = find_content_start(lines)

    starts["intro"] = content_start

    for chapter_id, number, _, marker, _, _ in CHAPTERS:
        if chapter_id in {"intro", "conclusion"}:
            continue
        pattern = re.compile(rf"^{re.escape(marker.split('(')[0].strip())}")
        for i in range(content_start + 1, len(lines)):
            if pattern.match(lines[i]):
                starts[chapter_id] = i
                break

    # Conclusion begins after the last chapter with the practical summary block.
    last_chapter_start = starts.get("21-muhabbat", 0)
    for i in range(last_chapter_start + 1, len(lines)):
        line = lines[i]
        if line.startswith("Хулоса") and i + 1 < len(lines):
            nxt = lines[i + 1]
            if "татбиқ" in nxt or "ин китобро" in nxt:
                starts["conclusion"] = i
                break
    if "conclusion" not in starts:
        for i in range(last_chapter_start + 1, len(lines)):
            if lines[i].startswith("Дастури татбиқ"):
                starts["conclusion"] = i
                break

    return starts


def is_heading(line: str) -> bool:
    if len(line) > 90:
        return False
    for pattern, _ in SECTION_PATTERNS:
        if pattern.search(line):
            return True
    if line.endswith("?") and len(line) < 80:
        return True
    return False


def is_quote_start(line: str) -> bool:
    if line.startswith("«"):
        return True
    if line.startswith("Эй ") and "!" in line:
        return True
    if line.startswith("(Қуръон"):
        return True
    return False


def is_list_item(line: str) -> bool:
    return bool(re.match(r"^\d+[\.)]\s+", line))


def classify_block_type(heading: str) -> str:
    lower = heading.lower()
    if "муҳосаба" in lower or "савол" in lower:
        return "questions"
    if "машқ" in lower:
        return "exercise"
    if "хулоса" in lower:
        return "summary"
    if "дар хотир" in lower:
        return "remember"
    if "давоми ҳафта" in lower:
        return "weekly"
    return "section"


def parse_chapter_body(lines: list[str], subtitle: str | None) -> list[dict]:
    blocks: list[dict] = []
    i = 0

    if subtitle:
        blocks.append({"type": "subtitle", "text": subtitle})

    while i < len(lines):
        line = lines[i]

        # Skip repeated chapter title line
        if line.startswith("Боби ") and "(" in line:
            i += 1
            if (
                i < len(lines)
                and not is_heading(lines[i])
                and len(lines[i]) < 120
                and not (blocks and blocks[-1].get("type") == "subtitle" and blocks[-1].get("text") == lines[i])
            ):
                blocks.append({"type": "subtitle", "text": lines[i]})
                i += 1
            continue

        if line.startswith("Муқаддима") or line.startswith("Хотима"):
            i += 1
            continue

        if is_heading(line):
            block_type = classify_block_type(line)
            blocks.append({"type": block_type, "title": line, "items": []})
            i += 1
            continue

        if is_quote_start(line):
            quote_lines = [line]
            i += 1
            while i < len(lines):
                nxt = lines[i]
                quote_lines.append(nxt)
                if nxt.endswith("»") or nxt.startswith("(Қуръон"):
                    if nxt.startswith("(Қуръон"):
                        i += 1
                    break
                if not nxt.endswith("»") and i + 1 < len(lines) and is_heading(lines[i + 1]):
                    break
                i += 1
            blocks.append({"type": "quote", "text": "\n".join(quote_lines)})
            i += 1
            continue

        if is_list_item(line):
            items = []
            while i < len(lines) and is_list_item(lines[i]):
                items.append(re.sub(r"^\d+[\.)]\s+", "", lines[i]))
                i += 1
            if blocks and blocks[-1]["type"] in {"questions", "exercise", "weekly", "section"}:
                blocks[-1].setdefault("items", []).extend(items)
            else:
                blocks.append({"type": "list", "items": items})
            continue

        if line.startswith("•"):
            items = [line.lstrip("• ").strip()]
            i += 1
            while i < len(lines) and lines[i].startswith("•"):
                items.append(lines[i].lstrip("• ").strip())
                i += 1
            if blocks and blocks[-1]["type"] in {"questions", "exercise", "weekly", "section", "remember"}:
                blocks[-1].setdefault("items", []).extend(items)
            else:
                blocks.append({"type": "list", "items": items})
            continue

        para = [line]
        i += 1
        while i < len(lines):
            nxt = lines[i]
            if is_heading(nxt) or is_quote_start(nxt) or is_list_item(nxt) or nxt.startswith("•"):
                break
            if nxt.startswith("Боби ") or nxt.startswith("Хотима"):
                break
            para.append(nxt)
            i += 1
        blocks.append({"type": "paragraph", "text": " ".join(para)})

    return [b for b in blocks if b.get("text") or b.get("items") or b.get("title")]


def build_chapters(lines: list[str]) -> list[dict]:
    starts = find_chapter_starts(lines)
    ordered = [c for c in CHAPTERS if c[0] in starts]
    ordered.sort(key=lambda c: starts[c[0]])

    chapters: list[dict] = []
    for idx, (chapter_id, number, title, _, arabic, part) in enumerate(ordered):
        start = starts[chapter_id]
        end = starts[ordered[idx + 1][0]] if idx + 1 < len(ordered) else len(lines)
        body_lines = lines[start:end]

        subtitle = None
        if chapter_id not in {"intro", "conclusion"} and len(body_lines) > 1:
            maybe = body_lines[1]
            if len(maybe) < 120 and not is_heading(maybe):
                subtitle = maybe

        blocks = parse_chapter_body(body_lines, subtitle)
        chapters.append(
            {
                "id": chapter_id,
                "number": number,
                "partId": part,
                "title": title,
                "arabicTitle": arabic,
                "blocks": blocks,
            }
        )
    return chapters


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    (OUT_DIR / "chapters").mkdir(exist_ok=True)

    raw = extract_full_text()
    lines = clean_lines(raw)
    chapters = build_chapters(lines)

    meta = {
        "id": "ahloqi-islami",
        "title": "Энсиклопедияи Ахлоқи Исломӣ",
        "subtitle": "Китоби тарбияи ахлоқ ва характери исломӣ",
        "language": "tg",
        "chapterCount": len([c for c in chapters if c["id"] not in {"intro", "conclusion"}]),
        "parts": list(PARTS.values()),
    }

    (OUT_DIR / "meta.json").write_text(
        json.dumps(meta, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    for chapter in chapters:
        path = OUT_DIR / "chapters" / f"{chapter['id']}.json"
        path.write_text(json.dumps(chapter, ensure_ascii=False, indent=2), encoding="utf-8")

    index = {
        "chapters": [
            {
                "id": c["id"],
                "number": c["number"],
                "partId": c["partId"],
                "title": c["title"],
                "arabicTitle": c["arabicTitle"],
            }
            for c in chapters
        ]
    }
    (OUT_DIR / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )

    print(f"Wrote {len(chapters)} chapters to {OUT_DIR}")


if __name__ == "__main__":
    main()
