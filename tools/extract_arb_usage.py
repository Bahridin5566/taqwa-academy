import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ARB_PATH = ROOT / "lib/l10n/app_tg.arb"

arb = json.loads(ARB_PATH.read_text(encoding="utf-8"))
keys = {k: v for k, v in arb.items() if not k.startswith("@")}

used = set()
pat = re.compile(r"l10n\.([a-zA-Z][a-zA-Z0-9_]*)")
for root in ["lib", "test"]:
    for p in (ROOT / root).rglob("*.dart"):
        used.update(pat.findall(p.read_text(encoding="utf-8", errors="ignore")))

unused = sorted(set(keys) - used)


def flatten(text: str) -> str:
    return text.replace("\n", " / ")


def cat(k: str) -> str:
    if k.startswith("nav"):
        return "nav"
    if k.startswith(("home", "welcome", "section")):
        return "home"
    if k.startswith(("my", "settings", "language")):
        return "profile"
    if k.startswith(("learning", "lesson", "book", "course")):
        return "learning"
    if k.startswith(
        (
            "dev",
            "patience",
            "path",
            "practice",
            "reflection",
            "goal",
            "encyclopedia",
            "development",
            "topics",
        )
    ):
        return "development"
    if k.startswith(("fiveDaily", "prayer")):
        return "prayer"
    if k.startswith("favorite"):
        return "favorites"
    return "common"


unused_by: dict[str, list[str]] = defaultdict(list)
for k in unused:
    unused_by[cat(k)].append(k)

book_lesson = sorted(
    k
    for k in used
    if k.startswith(("lesson", "book", "course", "chapter", "encyclopedia"))
    or k
    in (
        "lessonSummary",
        "lessonQuiz",
        "lessonNext",
        "lessonPrevious",
        "lessonComplete",
        "learningContentTitle",
        "learningContentsTitle",
        "nextLesson",
        "previousLesson",
        "lessonLabel",
        "moduleSummaryHint",
        "restartCourse",
        "returnToCourse",
        "startCourse",
        "reviewQuestions",
        "showAnswer",
        "skipQuestion",
        "quranEvidence",
        "sourcesTitle",
        "whatToRemember",
        "whatYouWillLearn",
        "skillsChecklist",
        "bookCompleted",
        "bookCompletedSubtitle",
        "bookToc",
    )
)

patience_path = sorted(
    k
    for k in used
    if k.startswith("patience")
    or k.startswith("relatedChapter")
    or k
    in (
        "choosePractice",
        "choosePracticeSubtitle",
        "daysMarked",
        "deleteNote",
        "deleteReflection",
        "deleteReflectionMessage",
        "editReflection",
        "markPracticeDone",
        "noActivePracticeMessage",
        "noActivePracticeTitle",
        "noReflectionsEmptyMessage",
        "noReflectionsEmptyTitle",
        "noReflectionsYet",
        "openChapter",
        "openFullSabrChapter",
        "openSelfAssessment",
        "optionalNoteLabel",
        "personalConclusionLabel",
        "reflectionDateLabel",
        "reflectionHint",
        "relatedMaterials",
        "relatedMaterialsTitle",
        "repeatPractice",
        "resetPathConfirm",
        "resetPathMessage",
        "resetPathTitle",
        "returnToSabrChapter",
        "saveDraft",
        "saveReflections",
        "skipReflection",
        "startSevenDayPractice",
        "todayPracticeLabel",
        "viewAllNotes",
        "yourReflections",
    )
)

active = sorted(k for k in used if k not in set(book_lesson))
shell = sorted(k for k in active if k not in set(patience_path))

out = ROOT / "docs/_editor_extract_app_tg_active.txt"
lines: list[str] = []
lines.append("# app_tg.arb — фақат истифодашаванда (актив UI)\n")
lines.append(
    f"# Ҳамагӣ дар ARB: {len(keys)} | Истифода мешавад: {len(used)} | "
    f"Неистифода: {len(unused)} | Барои муҳаррир (бе китоб/дарс): {len(active)}\n"
)

prefix_groups = {
    "nav": "НАВИГАЦИЯ (менюи поён)",
    "app": "АСОС / ХОНА",
    "welcome": "АСОС / ХОНА",
    "home": "АСОС / ХОНА",
    "continue": "АСОС / ХОНА",
    "contentLoad": "АСОС / ХОНА",
    "section": "АСОС / ХОНА",
    "fiveDaily": "АСОС / ХОНА",
    "topics": "МАВЗӮҲО / РИВОҶ",
    "development": "МАВЗӮҲО / РИВОҶ",
    "dev": "МАВЗӮҲО / РИВОҶ",
    "encyclopedia": "МАВЗӮҲО / РИВОҶ",
    "patience": "МАВЗӮҲО / РИВОҶ",
    "path": "МАВЗӮҲО / РИВОҶ",
    "practice": "МАВЗӮҲО / РИВОҶ",
    "reflection": "МАВЗӮҲО / РИВОҶ",
    "goal": "МАВЗӮҲО / РИВОҶ",
    "self": "МАВЗӮҲО / РИВОҶ",
    "learning": "ОМӮЗИШ (қабат, на мундариҷа)",
    "material": "ОМӮЗИШ (қабат, на мундариҷа)",
    "my": "Ман",
    "settings": "Танзимот",
    "language": "Танзимот",
}

sections: dict[str, list[str]] = defaultdict(list)
for k in active:
    placed = False
    for prefix, title in prefix_groups.items():
        if k.startswith(prefix):
            sections[title].append(k)
            placed = True
            break
    if not placed:
        sections["УМУМӢ"].append(k)

for title in [
    "НАВИГАЦИЯ (менюи поён)",
    "АСОС / ХОНА",
    "МАВЗӮҲО / РИВОҶ",
    "ОМӮЗИШ (қабат, на мундариҷа)",
    "Ман",
    "Танзимот",
    "УМУМӢ",
]:
    ks = sections.get(title, [])
    if not ks:
        continue
    lines.append(f"\n## {title}\n")
    for k in sorted(ks):
        lines.append(f"{k}\t{flatten(keys[k])}")

out.parent.mkdir(exist_ok=True)
out.write_text("\n".join(lines), encoding="utf-8")

unused_out = ROOT / "docs/_editor_unused_app_tg.txt"
ul: list[str] = [
    f"# Неистифода дар код ({len(unused)} калид) — барои муҳаррир лозим нест\n"
]
for c in sorted(unused_by):
    ul.append(f"\n## {c} ({len(unused_by[c])})\n")
    for k in sorted(unused_by[c]):
        ul.append(f"{k}\t{flatten(keys[k])}")
unused_out.write_text("\n".join(ul), encoding="utf-8")

shell_out = ROOT / "docs/_editor_extract_app_tg_shell.txt"
shell_sections: dict[str, list[str]] = defaultdict(list)
for k in shell:
    placed = False
    for prefix, title in prefix_groups.items():
        if k.startswith(prefix):
            shell_sections[title].append(k)
            placed = True
            break
    if not placed:
        shell_sections["УМУМӢ"].append(k)

sl: list[str] = [
    "# app_tg.arb — оболочка UI (меню, вкладки, кнопки; без сабр-пути и без уроков)\n",
    f"# Ключей: {len(shell)}\n",
]
for title in [
    "НАВИГАЦИЯ (менюи поён)",
    "АСОС / ХОНА",
    "МАВЗӮҲО / РИВОҶ",
    "ОМӮЗИШ (қабат, на мундариҷа)",
    "Ман",
    "Танзимот",
    "УМУМӢ",
]:
    ks = shell_sections.get(title, [])
    if not ks:
        continue
    sl.append(f"\n## {title}\n")
    for k in sorted(ks):
        sl.append(f"{k}\t{flatten(keys[k])}")
shell_out.write_text("\n".join(sl), encoding="utf-8")

print(
    f"TOTAL={len(keys)} USED={len(used)} UNUSED={len(unused)} "
    f"ACTIVE={len(active)} SHELL={len(shell)} "
    f"BOOK_LESSON={len(book_lesson)} PATIENCE={len(patience_path)}"
)
print(f"Wrote {out}")
print(f"Wrote {shell_out}")
print(f"Wrote {unused_out}")
