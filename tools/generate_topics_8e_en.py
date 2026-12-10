#!/usr/bin/env python3
"""Generate Topics 8E English catalog (titles only, same IDs/order as Russian)."""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RU_INDEX = ROOT / "assets/content/ru/development_topics/index.json"
TG_INDEX = ROOT / "assets/content/tg/development_topics/index.json"
UZ_INDEX = ROOT / "assets/content/uz/development_topics/index.json"
EN_OUT = ROOT / "assets/content/en/development_topics"

# English titles in the same order as tools/generate_topics_8b.py TOPICS_BY_AREA.
ENGLISH_TITLES_BY_AREA: dict[str, list[str]] = {
    "faith": [
        "What Is Iman?",
        "The Six Pillars of Iman",
        "Belief in Allah",
        "Tawhid and Its Significance",
        "The Beautiful Names and Attributes of Allah",
        "Belief in the Angels",
        "Belief in the Books of Allah",
        "Belief in the Prophets and Messengers",
        "Belief in the Last Day",
        "Belief in Divine Decree",
        "How to Strengthen Iman",
        "Why Iman Increases and Decreases",
        "Signs of a Living Heart and Strong Faith",
        "How the Qur'an Strengthens Faith",
        "Reflecting on the Signs of Allah",
        "Faith During Trials",
        "Dua as a Manifestation of Faith",
        "Tawakkul and Taking the Means",
        "Shirk: What It Is and Why It Is Dangerous",
        "Superstitions and False Omens",
        "Fortune-Telling, Magic, and Consulting Soothsayers",
        "How to Deal with Religious Doubts",
        "Intrusive Thoughts About Faith",
        "The Danger of Speaking About Religion Without Knowledge",
        "Love of Allah, Fear, and Hope",
    ],
    "worship": [
        "What Is Worship?",
        "Sincerity in Worship",
        "Following the Sunnah in Worship",
        "Intention and Its Importance",
        "Consistency in Small Good Deeds",
        "Balancing Obligatory and Voluntary Acts",
        "Why Worship Changes a Person",
        "Reasons Why Good Deeds Are Accepted",
        "What Reduces the Reward of Worship",
        "Overcoming Spiritual Laziness",
        "The Importance of Salah in a Muslim's Life",
        "Preparing for Salah",
        "Preserving the Five Daily Prayers",
        "Performing Salah on Time",
        "Khushu' in Salah",
        "Salah in the Mosque",
        "Jumu'ah Prayer",
        "Witr and Night Prayers",
        "Making Up Missed Prayers",
        "Common Mistakes Regarding Salah",
        "Fasting and Its Spiritual Meaning",
        "Zakat and Purification of Wealth",
        "Sadaqah and Hidden Charity",
        "Reciting the Qur'an as Worship",
        "Remembering Allah Throughout the Day",
        "Dua: Meaning, Conditions, and Reasons for Acceptance",
        "Repentance as Worship",
        "Hajj and Its Main Meanings",
        "Qurban and the Meaning of Sacrifice",
        "Istikharah: When and How to Perform It",
    ],
    "heart": [
        "Why the Heart Must Be Purified",
        "Tawbah: Returning to Allah",
        "Ikhlas: Sincerity Before Allah",
        "Muhasabah",
        "Muraqabah",
        "Love of Allah",
        "Fear of Allah and Hope in Him",
        "Modesty Before Allah",
        "Contentment with Divine Decree",
        "Tawakkul",
        "Shukr",
        "Zuhd",
        "Riya",
        "Self-Admiration",
        "Arrogance",
        "Envy",
        "Hatred and the Desire for Revenge",
        "Attachment to the World",
        "Greed",
        "Love of Praise",
        "Having Bad Thoughts About Allah",
        "Despair",
        "Heedlessness of the Heart",
        "Hardness of the Heart",
        "Spiritual Emptiness",
        "How to Revive the Heart",
        "The Effect of Sins on the Heart",
        "The Effect of the Qur'an on the Heart",
        "The Benefits of Reflection",
        "Facing Anxiety with Faith",
        "Returning to Allah After Falling into Sin",
        "Signs of Sincere Repentance",
    ],
    "character": [
        "Patience",
        "Truthfulness",
        "Gentleness",
        "Modesty",
        "Humility",
        "Mercy",
        "Justice",
        "Keeping Promises",
        "Trustworthiness",
        "Generosity",
        "Courage",
        "Chastity",
        "Modesty (Haya)",
        "Forgiveness",
        "Gratitude to People",
        "Controlling Anger",
        "Harshness",
        "Lying",
        "Backbiting",
        "Slander",
        "Mockery",
        "Rejoicing at Others' Misfortune",
        "Suspicion",
        "Being Easily Offended",
        "Stubbornness",
        "Hastiness",
        "Idle Talk",
        "Hypocrisy",
        "Injustice",
        "Ingratitude",
        "Etiquette of Speech",
        "Learning to Listen",
        "How to Give Advice",
        "How to Accept Criticism",
        "How to Admit Mistakes",
        "Conduct During Conflict",
        "Respect for Elders",
        "Thinking Well of Others",
        "Respecting the Rights of Others",
        "Islamic Character on the Internet",
    ],
    "family": [
        "Honoring Parents",
        "Children's Duties Toward Their Parents",
        "Caring for Elderly Parents",
        "Maintaining Family Ties",
        "Restoring Broken Relationships",
        "The Limits of Obedience to Parents",
        "Relations with Non-Muslim Relatives",
        "Family Property Disputes",
        "The Purpose of Marriage",
        "Choosing a Spouse",
        "Preparing for Marriage",
        "The Rights of Husband and Wife",
        "Mutual Respect",
        "Love and Mercy",
        "Financial Support of the Family",
        "Household Responsibilities",
        "Jealousy",
        "Family Secrets",
        "Family Conflicts",
        "Forgiveness Between Spouses",
        "Interference of Relatives",
        "Divorce",
        "Rights After Divorce",
        "Children as a Trust",
        "Parents' Responsibilities",
        "Nurturing Faith in Children",
        "Teaching Children Salah",
        "Gentleness and Discipline",
        "Humiliating a Child",
        "Fairness Among Children",
        "Parents as Role Models",
        "Adolescence",
        "The Internet and Children",
        "Children's Education",
        "Communicating with a Reserved Child",
        "Parents' Dua for Their Children",
        "An Islamic Atmosphere at Home",
        "Family Worship",
        "Family Consultation",
        "Hospitality",
        "Relations with Neighbors",
        "Family Budget",
        "Debts Within the Family",
        "Caring for Sick Relatives",
    ],
    "life_responsibility": [
        "Halal Earnings",
        "Honesty in Trade",
        "Work as Worship",
        "Diligence at Work",
        "Deceiving Customers",
        "Concealing Product Defects",
        "Honest Weights and Measures",
        "Bribery",
        "Misappropriating Others' Property",
        "Using Working Time Responsibly",
        "Employer's Responsibility",
        "Employee Rights",
        "Delaying Wages",
        "Business Partnerships",
        "Trust and Accountability",
        "Fair Competition",
        "Fulfilling Promises",
        "Attitude Toward Wealth",
        "Debt and the Debtor's Responsibility",
        "When Debt Becomes Dangerous",
        "Repaying Debts",
        "Wastefulness",
        "Stinginess",
        "Family Budget",
        "Savings",
        "Zakat on Wealth",
        "Sadaqah",
        "Inheritance",
        "Other People's Property",
        "Usury (Riba)",
        "The Value of Time",
        "Planning the Day",
        "Overcoming Procrastination",
        "Balancing Family, Work, and Religion",
        "Discipline",
        "Sleep and Morning Routine",
        "The Benefits of Starting the Day Early",
        "Rest",
        "The Internet and Wasting Time",
        "Finishing What You Start",
        "Neighbors' Rights",
        "Caring for Those in Need",
        "Social Responsibility",
        "Obeying the Law",
        "Caring for the Environment",
        "Cleanliness of Public Places",
        "Responsibility for Words on the Internet",
        "Spreading Unverified Information",
        "Islamic Etiquette of Disagreement",
        "Helping Someone in Difficulty",
        "Justice Toward Non-Muslims",
        "Being Beneficial to Society",
        "Making Difficult Decisions",
        "Istikharah and Consultation",
        "Attitude Toward Success and Failure",
        "Loss of Property",
        "Unemployment",
        "Illness and Treatment",
        "The Death of a Loved One",
        "Preparing for Old Age",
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


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def build_id_title_map() -> dict[str, str]:
    ru = load_json(RU_INDEX)
    mapping: dict[str, str] = {}
    for area, titles in ENGLISH_TITLES_BY_AREA.items():
        expected = EXPECTED_COUNTS[area]
        if len(titles) != expected:
            raise ValueError(f"{area}: expected {expected} en titles, got {len(titles)}")
    area_topics: dict[str, list[tuple[str, str]]] = {}
    for topic in ru["topics"]:
        area = topic["area"]
        area_topics.setdefault(area, []).append((topic["id"], topic["title"]))
    for area, expected in EXPECTED_COUNTS.items():
        if len(area_topics.get(area, [])) != expected:
            raise ValueError(
                f"{area}: ru has {len(area_topics.get(area, []))}, expected {expected}"
            )
    for area, ru_pairs in area_topics.items():
        en_titles = ENGLISH_TITLES_BY_AREA[area]
        if len(en_titles) != len(ru_pairs):
            raise ValueError(f"{area}: ru/en count mismatch")
        for (topic_id, _ru_title), en_title in zip(ru_pairs, en_titles, strict=True):
            mapping[topic_id] = en_title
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
        "locale": "en",
        "language": "en",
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
    uz = load_json(UZ_INDEX)
    en_titles = build_id_title_map()
    ru_ids = [t["id"] for t in ru["topics"]]
    tg_ids = [t["id"] for t in tg["topics"]]
    uz_ids = [t["id"] for t in uz["topics"]]
    if ru_ids != tg_ids or ru_ids != uz_ids:
        raise ValueError("RU/TG/UZ topic order/id mismatch")

    index_entries = []
    for topic in ru["topics"]:
        topic_id = topic["id"]
        en_title = en_titles[topic_id]
        index_entries.append(
            {
                "id": topic_id,
                "area": topic["area"],
                "title": en_title,
                "sortOrder": topic["sortOrder"],
                "globalSortOrder": topic["globalSortOrder"],
            }
        )

    manifests_dir = EN_OUT / "manifests"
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
        "language": "en",
        "sourceLocale": "ru",
        "topicCount": len(index_entries),
        "areas": ru["areas"],
        "topics": index_entries,
    }
    EN_OUT.mkdir(parents=True, exist_ok=True)
    (EN_OUT / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    print(f"Generated {len(index_entries)} English topics in {EN_OUT}")
    for area in ru["areas"]:
        count = sum(1 for t in index_entries if t["area"] == area)
        print(f"  {area}: {count}")
    print(f"Manifests: {len(list(manifests_dir.glob('*.json')))}")

    doc_path = ROOT / "docs/TOPICS_ENGLISH_LOCALIZATION_8E.md"
    if doc_path.exists():
        ru_by_id = {t["id"]: t["title"] for t in ru["topics"]}
        tg_by_id = {t["id"]: t["title"] for t in tg["topics"]}
        uz_by_id = {t["id"]: t["title"] for t in uz["topics"]}
        lines = ["\n## Full ID mapping (auto-generated)\n\n"]
        lines.append("| resourceId | RU | TG | UZ | EN |\n|---|---|---|---|---|\n")
        for topic_id in ru_ids:
            lines.append(
                f"| `{topic_id}` | {ru_by_id[topic_id]} | {tg_by_id[topic_id]} | "
                f"{uz_by_id[topic_id]} | {en_titles[topic_id]} |\n"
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
