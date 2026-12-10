# -*- coding: utf-8 -*-
"""Extract text from taharat i namaz PDF with page numbers."""
import fitz
import re
import json
import sys

PDF_PATH = r"c:\Taqwa Academy\docs\taharat i namaz.pdf"
OUT_PATH = r"c:\Taqwa Academy\scripts\pdf_extract.txt"
TOC_PATH = r"c:\Taqwa Academy\scripts\pdf_toc.json"

def main():
    doc = fitz.open(PDF_PATH)
    print(f"Pages: {doc.page_count}")
    
    # Table of contents
    toc = doc.get_toc()
    with open(TOC_PATH, "w", encoding="utf-8") as f:
        json.dump(toc, f, ensure_ascii=False, indent=2)
    print(f"TOC entries: {len(toc)}")
    for item in toc[:80]:
        print(item)
    
    # Extract all text with page markers
    lines = []
    for i in range(doc.page_count):
        page = doc[i]
        text = page.get_text()
        lines.append(f"\n{'='*60}\nPAGE {i+1}\n{'='*60}\n")
        lines.append(text)
    
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        f.write("".join(lines))
    print(f"Written to {OUT_PATH}")
    doc.close()

if __name__ == "__main__":
    main()
