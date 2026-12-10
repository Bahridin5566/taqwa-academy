# -*- coding: utf-8 -*-
"""Search PDF extract for module 2 topics."""
import re

EXTRACT = r"c:\Taqwa Academy\scripts\pdf_extract.txt"
OUT = r"c:\Taqwa Academy\scripts\pdf_search_results.txt"

KEYWORDS = [
    # Lesson 7 - validity conditions
    "шарт", "услови", "действительн", "сахих", "шартлар",
    # Lesson 8 - prayer times
    "время намаз", "вакыт", "фаджр", "зухр", "аср", "магриб", "иша",
    "время", "мезгил",
    # Lesson 9 - forbidden times
    "запретн", "харам", "макрух", "запрещ",
    # Lesson 10-12 - purity
    "тахарат", "тахарат", "тахорат", "чистот", "наджас", "нажас", "наджис",
    "истинджа", "истинжа", "омовен", "вуду", "гусль", "тайаммум",
    "вода", "су",
    # Lesson 13 - awrah
    "аурат", "аврат", "сатр",
    # Lesson 14 - qibla
    "кибла", "кыбла", "кыбл",
    # Lesson 15 - niyyah
    "намерен", "ният", "ниет", "наийя",
    # General
    "намаз", "салят", "салат",
    "фард", "ваджиб", "сунна",
    "Коран", "аят", "хадис", "хадис",
]

def split_pages(text):
    parts = re.split(r'={60}\nPAGE (\d+)\n={60}', text)
    pages = {}
    for i in range(1, len(parts), 2):
        page_num = int(parts[i])
        content = parts[i+1] if i+1 < len(parts) else ""
        pages[page_num] = content
    return pages

def main():
    with open(EXTRACT, "r", encoding="utf-8") as f:
        text = f.read()
    
    pages = split_pages(text)
    
    results = []
    for kw in KEYWORDS:
        kw_lower = kw.lower()
        matches = []
        for pnum, content in sorted(pages.items()):
            if kw_lower in content.lower():
                # get context snippet
                idx = content.lower().find(kw_lower)
                start = max(0, idx - 80)
                end = min(len(content), idx + 120)
                snippet = content[start:end].replace('\n', ' ')
                matches.append((pnum, snippet))
        if matches:
            results.append((kw, matches))
    
    with open(OUT, "w", encoding="utf-8") as f:
        for kw, matches in results:
            f.write(f"\n{'#'*50}\nKEYWORD: {kw} ({len(matches)} pages)\n{'#'*50}\n")
            seen_pages = set()
            for pnum, snippet in matches[:15]:
                if pnum not in seen_pages:
                    seen_pages.add(pnum)
                    f.write(f"  p.{pnum}: ...{snippet}...\n")
            if len(matches) > 15:
                f.write(f"  ... and {len(matches)-15} more\n")
    
    print(f"Written {OUT}")
    
    # Also print page ranges for major sections
    section_patterns = [
        ("TAHARAT/TAHORAT", r"тах[ао]р[ао]т"),
        ("NAMAZ conditions", r"шарт|услови"),
        ("Prayer times", r"время|вакыт|мезгил"),
        ("Forbidden times", r"запрет|харам.*врем|макрух.*врем"),
        ("Najasah", r"надж[аи]с|нажас"),
        ("Water types", r"вода|су.*тах"),
        ("Istinja", r"истиндж|истинжа"),
        ("Awrah", r"аурат|аврат|сатр"),
        ("Qibla", r"кибл|кыбл"),
        ("Niyyah", r"ни[ея]т|намерен|наийя"),
    ]
    
    print("\n=== SECTION PAGE RANGES ===")
    for name, pat in section_patterns:
        pnums = [p for p, c in pages.items() if re.search(pat, c, re.I)]
        if pnums:
            print(f"{name}: pp. {min(pnums)}-{max(pnums)} ({len(pnums)} pages)")

if __name__ == "__main__":
    main()
