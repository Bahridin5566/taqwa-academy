import json
import re
import os
import glob

path = r"c:\Taqwa Academy\assets\content\ru\development_topics\sabr.json"
with open(path, encoding="utf-8") as f:
    doc = json.load(f)
blocks = doc["blocks"]
bridges = {
    "quranEvidence": (
        "Этот аят указывает на место сабра в жизни верующего "
        "и служит опорой для понимания темы."
    ),
    "hadithEvidence": (
        "Слова Пророка, да благословит его Аллах и приветствует, "
        "дополняют коранический смысл сабра практическим наставлением."
    ),
}
new_blocks = []
for i, b in enumerate(blocks):
    new_blocks.append(b)
    if i + 1 < len(blocks):
        t, nt = b.get("type"), blocks[i + 1].get("type")
        if t == nt and t in bridges:
            new_blocks.append(
                {
                    "id": f"{b.get('id', '')}_bridge",
                    "type": "mainText",
                    "text": bridges[t],
                }
            )
doc["blocks"] = new_blocks
with open(path, "w", encoding="utf-8") as f:
    json.dump(doc, f, ensure_ascii=False, indent=2)
print("sabr rhythm updated")

for fp in glob.glob(
    r"c:\Taqwa Academy\assets\content\en\prayer_step_by_step\lessons\*.json"
):
    with open(fp, encoding="utf-8") as f:
        doc = json.load(f)
    changed = False
    for b in doc.get("blocks", []):
        text = b.get("text")
        if not isinstance(text, str):
            continue
        if text.startswith("Draft. "):
            b["text"] = text[7:]
            changed = True
        elif text.startswith("Draft; "):
            b["text"] = text[7:]
            changed = True
        elif "черновик" in text.lower() or "draft stage" in text.lower():
            b["text"] = re.sub(
                r"(?i)(материал.*?черновик.*?\.|draft stage.*?\.)\s*",
                "",
                text,
            ).strip()
            if b["text"] != text:
                changed = True
    if changed:
        with open(fp, "w", encoding="utf-8") as f:
            json.dump(doc, f, ensure_ascii=False, indent=2)
        print("fixed", os.path.basename(fp))
