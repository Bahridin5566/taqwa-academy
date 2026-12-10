#!/usr/bin/env python3
"""Generate Module 1 + Module 2 JSON content for Taqwa Academy prayer course (4 locales)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

from module_1_lesson_texts import (
    ASSIGNMENT_TITLES as M1_ASSIGNMENT_TITLES,
    LESSON_CONTENT as M1_LESSON_CONTENT,
    LESSON_IDS as M1_LESSON_IDS,
    MODULE_SUMMARY_CONTENT as M1_MODULE_SUMMARY_CONTENT,
    REVIEW_TITLES as M1_REVIEW_TITLES,
)
from module_2_lesson_texts import (
    ASSIGNMENT_TITLES,
    LESSON_CONTENT as M2_LESSON_CONTENT,
    LESSON_IDS as M2_LESSON_IDS,
    LESSON_SOURCES,
    MODULE_SUMMARY_CONTENT as M2_MODULE_SUMMARY_CONTENT,
    RELIGIOUS_REVIEW_NOTES,
    REVIEW_TITLES,
)

ROOT = Path(__file__).resolve().parent.parent
CONTENT_ROOT = ROOT / "assets" / "content"
RESOURCE_ID = "prayer_step_by_step"
LAST_UPDATED = "2026-07-13"
VERSION = "1.2.0"
LOCALES = ("tg", "ru", "en", "uz")
SOURCE_BOOK = "Тахарат и намаз (Хузур, 2013)"

LESSON_CONTENT: dict[str, dict[str, dict[str, Any]]] = {
    **M1_LESSON_CONTENT,
    **M2_LESSON_CONTENT,
}
LESSON_IDS = M1_LESSON_IDS + M2_LESSON_IDS
ALL_PROGRESS_LESSON_IDS = LESSON_IDS

COURSE = {
    "tg": {"title": "Намоз қадам ба қадам", "subtitle": "Курси амалӣ барои омӯзиши дурусти намоз"},
    "ru": {"title": "Намаз шаг за шагом", "subtitle": "Практический курс для изучения правильного совершения намаза"},
    "en": {"title": "Salah Step by Step", "subtitle": "A practical course for learning how to perform Salah correctly"},
    "uz": {"title": "Namoz qadamma-qadam", "subtitle": "Namozni to'g'ri ado etishni o'rgatuvchi amaliy kurs"},
}

LEVELS = {
    "ru": [
        {"id": "level_1_foundations", "title": "Основы намаза", "description": "Понять значение намаза и научиться правильно совершать пять ежедневных намазов.", "sortOrder": 1},
        {"id": "level_2_deepening", "title": "Углубление", "description": "Укрепить знания о строении намаза, ошибках, джамаате и дополнительных молитвах.", "sortOrder": 2},
        {"id": "level_3_special_situations", "title": "Особые ситуации", "description": "Намаз путника, больного, праздничные молитвы, каза и ответы на частые вопросы.", "sortOrder": 3},
    ],
    "en": [
        {"id": "level_1_foundations", "title": "Foundations of Salah", "description": "Understand the meaning of Salah and learn to perform the five daily prayers correctly.", "sortOrder": 1},
        {"id": "level_2_deepening", "title": "Deepening", "description": "Strengthen knowledge of the structure of Salah, mistakes, congregation, and voluntary prayers.", "sortOrder": 2},
        {"id": "level_3_special_situations", "title": "Special situations", "description": "Travel, illness, Eid and Friday prayers, making up missed prayers, and common questions.", "sortOrder": 3},
    ],
    "tg": [
        {"id": "level_1_foundations", "title": "Асосҳои намоз", "description": "Маънои намозро фаҳмидан ва панҷ вақти ҳаррӯзаи намозро дуруст адо кардан.", "sortOrder": 1},
        {"id": "level_2_deepening", "title": "Амалиёт", "description": "Сохтори намоз, хатоҳо, ҷамоат ва намозҳои иловагӣ.", "sortOrder": 2},
        {"id": "level_3_special_situations", "title": "Вазъиятҳои махсус", "description": "Намози мусофир, бемор, ид ва ҷумъа, қазо ва саволҳои маъмул.", "sortOrder": 3},
    ],
    "uz": [
        {"id": "level_1_foundations", "title": "Namoz asoslari", "description": "Namoz ma'nosi va besh vaqt namozni to'g'ri ado etishni o'rganish.", "sortOrder": 1},
        {"id": "level_2_deepening", "title": "Chuqurlashtirish", "description": "Namoz tuzilishi, xatolar, jamoat va qo'shimcha namozlar.", "sortOrder": 2},
        {"id": "level_3_special_situations", "title": "Maxsus holatlar", "description": "Musofir va bemor namozi, bayram namozlari, qazo va tez-tez beriladigan savollar.", "sortOrder": 3},
    ],
}

MODULE_1_LESSONS = [
    ("what_is_prayer", 1, "001_what_is_prayer.json"),
    ("importance_of_prayer", 2, "002_importance_of_prayer.json"),
    ("who_must_pray", 3, "003_who_must_pray.json"),
    ("five_daily_prayers", 4, "004_five_daily_prayers.json"),
    ("fard_wajib_sunnah_nafl", 5, "005_fard_wajib_sunnah_nafl.json"),
    ("how_to_use_course", 6, "006_how_to_use_course.json"),
]

MODULE_2_LESSONS = [
    ("validity_conditions_of_prayer", 7, "007_validity_conditions_of_prayer.json"),
    ("prayer_times", 8, "008_prayer_times.json"),
    ("forbidden_times", 9, "009_forbidden_times.json"),
    ("body_purity", 10, "010_body_purity.json"),
    ("clothing_purity", 11, "011_clothing_purity.json"),
    ("place_purity", 12, "012_place_purity.json"),
    ("awrah", 13, "013_awrah.json"),
    ("qibla", 14, "014_qibla.json"),
    ("intention_niyyah", 15, "015_intention_niyyah.json"),
]

ALL_LESSON_SEQUENCE = [x[0] for x in MODULE_1_LESSONS + MODULE_2_LESSONS]

MODULE_SPECS_RU = [
    {"id": "introduction_to_prayer", "levelId": "level_1_foundations", "sortOrder": 1, "title": "Знакомство с намазом", "description": "Основные понятия, значение и рамки обязательного поклонения.", "lessonNums": list(range(1, 7)), "available": True, "summaryId": "introduction_to_prayer_summary"},
    {"id": "preparation_for_prayer", "levelId": "level_1_foundations", "sortOrder": 2, "title": "Подготовка к намазу", "description": "Условия действительности, время, чистота и намерение.", "lessonNums": list(range(7, 16)), "available": True, "summaryId": "preparation_for_prayer_summary"},
    {"id": "minor_ablution", "levelId": "level_1_foundations", "sortOrder": 3, "title": "Малое омовение", "description": "Вуду: фарды, сунны, последовательность и ошибки.", "lessonNums": list(range(16, 23))},
    {"id": "ghusl_and_tayammum", "levelId": "level_1_foundations", "sortOrder": 4, "title": "Гусль и тайаммум", "description": "Полное омовение, заменитель омовения и намаз больного.", "lessonNums": list(range(23, 27))},
    {"id": "essential_learning", "levelId": "level_1_foundations", "sortOrder": 5, "title": "Что необходимо выучить", "description": "Обязательные тексты и зикры для совершения намаза.", "lessonNums": list(range(27, 39))},
    {"id": "one_rakah_step_by_step", "levelId": "level_1_foundations", "sortOrder": 6, "title": "Один ракаат шаг за шагом", "description": "Детальное изучение движений одного ракаата.", "lessonNums": list(range(39, 48))},
    {"id": "full_two_rakah_prayer", "levelId": "level_1_foundations", "sortOrder": 7, "title": "Полный двухракаатный намаз", "description": "Связка двух ракаатов от начала до салама.", "lessonNums": list(range(48, 56))},
    {"id": "three_four_rakah_prayers", "levelId": "level_1_foundations", "sortOrder": 8, "title": "Трёх- и четырёхракаатные намазы", "description": "Особенности пяти ежедневных намазов по ракаатам.", "lessonNums": list(range(56, 62))},
    {"id": "structure_of_prayer", "levelId": "level_2_deepening", "sortOrder": 9, "title": "Строение намаза", "description": "Фарды, ваджибы, сунны, мустахабб и макрухи.", "lessonNums": list(range(62, 68))},
    {"id": "mistakes", "levelId": "level_2_deepening", "sortOrder": 10, "title": "Ошибки", "description": "Распространённые ошибки и способы исправления.", "lessonNums": list(range(68, 73))},
    {"id": "congregation_prayer", "levelId": "level_2_deepening", "sortOrder": 11, "title": "Намаз в джамаате", "description": "Следование за имамом и правила джамаата.", "lessonNums": list(range(73, 78))},
    {"id": "witr_and_extra_prayers", "levelId": "level_2_deepening", "sortOrder": 12, "title": "Витр и дополнительные намазы", "description": "Витр, тахаджуд, ишрак и другие молитвы.", "lessonNums": list(range(78, 86))},
    {"id": "traveler_prayer", "levelId": "level_3_special_situations", "sortOrder": 13, "title": "Намаз путника", "description": "Каср и намаз в пути.", "lessonNums": list(range(86, 90))},
    {"id": "sick_person_prayer", "levelId": "level_3_special_situations", "sortOrder": 14, "title": "Намаз больного", "description": "Намаз сидя, лёжа и при невозможности обычного намаза.", "lessonNums": list(range(90, 93))},
    {"id": "friday_and_eid", "levelId": "level_3_special_situations", "sortOrder": 15, "title": "Пятничный и праздничный намазы", "description": "Джума, праздничный намаз и такбиры.", "lessonNums": list(range(93, 97))},
    {"id": "making_up_prayers", "levelId": "level_3_special_situations", "sortOrder": 16, "title": "Восполнение намазов", "description": "Каза и порядок восполнения пропущенных намазов.", "lessonNums": list(range(97, 100))},
    {"id": "frequently_asked_questions", "levelId": "level_3_special_situations", "sortOrder": 17, "title": "Часто задаваемые вопросы", "description": "Ответы на распространённые вопросы учеников.", "lessonNums": [100]},
]

MODULE_TITLES = {
    "introduction_to_prayer": {"tg": "Шиносоӣ бо намоз", "ru": "Знакомство с намазом", "en": "Introduction to Salah", "uz": "Namoz bilan tanishuv"},
    "preparation_for_prayer": {"tg": "Омодагӣ ба намоз", "ru": "Подготовка к намазу", "en": "Preparing for Salah", "uz": "Namozga tayyorgarlik"},
    "minor_ablution": {"tg": "Таҳорати хуфӣ", "ru": "Малое омовение", "en": "Minor ablution (wudu)", "uz": "Tahorati xufiy (tahorat)"},
    "ghusl_and_tayammum": {"tg": "Ғусл ва тайаммум", "ru": "Гусль и тайаммум", "en": "Ghusl and tayammum", "uz": "G'usl va tayammum"},
    "essential_learning": {"tg": "Чи бояд аз ёд кард", "ru": "Что необходимо выучить", "en": "What you need to memorize", "uz": "Nima yodlash kerak"},
    "one_rakah_step_by_step": {"tg": "Як ракат қадам ба қадам", "ru": "Один ракаат шаг за шагом", "en": "One rak'ah step by step", "uz": "Bitta rakat qadam-baqadam"},
    "full_two_rakah_prayer": {"tg": "Намози пурраи ду ракат", "ru": "Полный двухракаатный намаз", "en": "Complete two-rak'ah prayer", "uz": "To'liq ikki rakatli namoz"},
    "three_four_rakah_prayers": {"tg": "Намозҳои се ва чор ракат", "ru": "Трёх- и четырёхракаатные намазы", "en": "Three- and four-rak'ah prayers", "uz": "Uch va to'rt rakatli namozlar"},
    "structure_of_prayer": {"tg": "Сохтори намоз", "ru": "Строение намаза", "en": "Structure of Salah", "uz": "Namoz tuzilishi"},
    "mistakes": {"tg": "Хатоҳо", "ru": "Ошибки", "en": "Mistakes", "uz": "Xatolar"},
    "congregation_prayer": {"tg": "Намоз дар ҷамоат", "ru": "Намаз в джамаате", "en": "Salah in congregation", "uz": "Jamoat namozi"},
    "witr_and_extra_prayers": {"tg": "Витр ва намозҳои иловагӣ", "ru": "Витр и дополнительные намазы", "en": "Witr and voluntary prayers", "uz": "Vitr va qo'shimcha namozlar"},
    "traveler_prayer": {"tg": "Намози мусофир", "ru": "Намаз путника", "en": "Traveler's prayer", "uz": "Musofir namozi"},
    "sick_person_prayer": {"tg": "Намози бемор", "ru": "Намаз больного", "en": "Prayer of the sick", "uz": "Bemor namozi"},
    "friday_and_eid": {"tg": "Намози ҷумъа ва ид", "ru": "Пятничный и праздничный намазы", "en": "Friday and Eid prayers", "uz": "Juma va bayram namozlari"},
    "making_up_prayers": {"tg": "Қазо намозҳо", "ru": "Восполнение намазов", "en": "Making up missed prayers", "uz": "Qazo namozlar"},
    "frequently_asked_questions": {"tg": "Саволҳои маъмул", "ru": "Часто задаваемые вопросы", "en": "Frequently asked questions", "uz": "Tez-tez beriladigan savollar"},
}

LESSON_TITLES: dict[str, dict[str, str]] = {
    "what_is_prayer": {"ru": "Что такое намаз?", "en": "What is Salah?", "tg": "Намоз чист?", "uz": "Namoz nima?"},
    "importance_of_prayer": {"ru": "Почему намаз занимает особое место в исламе", "en": "Why Salah holds a special place in Islam", "tg": "Чаро намоз дар ислом мақоми махсус дорад", "uz": "Nima uchun namoz Islomda alohida o'rin egallaydi"},
    "who_must_pray": {"ru": "Для кого намаз обязателен", "en": "Who must perform Salah", "tg": "Намоз барои кӣ вожиб аст", "uz": "Kimlar uchun namoz farz"},
    "five_daily_prayers": {"ru": "Пять ежедневных обязательных намазов", "en": "The five daily obligatory prayers", "tg": "Панҷ вақти ҳаррӯзаи вожиби намоз", "uz": "Besh vaqt farz namozlar"},
    "fard_wajib_sunnah_nafl": {"ru": "Фард, ваджиб, сунна и нафль", "en": "Fard, wajib, sunnah, and nafl", "tg": "Фарз, вожиб, суннат ва нафл", "uz": "Farz, vojib, sunna va nafl"},
    "how_to_use_course": {"ru": "Как проходить этот курс", "en": "How to take this course", "tg": "Чӣ тавр ин курсро гузаронидан лозим", "uz": "Ushbu kursdan qanday o'tish kerak"},
    "validity_conditions_of_prayer": {"ru": "Условия действительности намаза", "en": "Conditions for valid Salah", "tg": "Шароити эътибори намоз", "uz": "Namoz amal qilishi shartlari"},
    "prayer_times": {"ru": "Время намаза", "en": "Prayer times", "tg": "Вақти намоз", "uz": "Namoz vaqti"},
    "forbidden_times": {"ru": "Запретные времена", "en": "Forbidden times for prayer", "tg": "Вақтҳои манъ", "uz": "Taqiqlangan vaqtlar"},
    "body_purity": {"ru": "Чистота тела", "en": "Purity of the body", "tg": "Покизагии бадан", "uz": "Tana tozaligi"},
    "clothing_purity": {"ru": "Чистота одежды", "en": "Purity of clothing", "tg": "Покизагии либос", "uz": "Kiyim tozaligi"},
    "place_purity": {"ru": "Чистота места", "en": "Purity of the place", "tg": "Покизагии ҷой", "uz": "Joy tozaligi"},
    "awrah": {"ru": "Аурат", "en": "Awrah (parts to cover)", "tg": "Аврат", "uz": "Avrat"},
    "qibla": {"ru": "Кибла", "en": "Qiblah", "tg": "Қибла", "uz": "Qibla"},
    "intention_niyyah": {"ru": "Намерение (ният)", "en": "Intention (niyyah)", "tg": "Ният", "uz": "Niyat"},
}


def _slug_lesson(num: int, _title_ru: str = "") -> str:
    mapping = {
        1: "what_is_prayer", 2: "importance_of_prayer", 3: "who_must_pray", 4: "five_daily_prayers",
        5: "fard_wajib_sunnah_nafl", 6: "how_to_use_course", 7: "validity_conditions_of_prayer",
        8: "prayer_times", 9: "forbidden_times", 10: "body_purity", 11: "clothing_purity",
        12: "place_purity", 13: "awrah", 14: "qibla", 15: "intention_niyyah", 16: "what_is_wudu",
        17: "wudu_fards", 18: "wudu_sunnahs", 19: "wudu_sequence", 20: "what_breaks_wudu",
        21: "what_does_not_break_wudu", 22: "common_wudu_mistakes", 23: "when_ghusl_required",
        24: "how_to_perform_ghusl", 25: "tayammum", 26: "sick_person_prayer_prep", 27: "takbir",
        28: "sana", 29: "taawwudh_and_basmala", 30: "surah_al_fatiha", 31: "short_surahs",
        32: "ruku_dhikr", 33: "after_ruku_dhikr", 34: "sujud_dhikr", 35: "at_tahiyyat",
        36: "salat_ibrahimiyya", 37: "dua_after_tashahhud", 38: "dhikr_after_prayer", 39: "first_takbir",
        40: "standing_qiyam", 41: "quran_recitation", 42: "ruku", 43: "rising_from_ruku",
        44: "first_sujud", 45: "sitting_between_sujuds", 46: "second_sujud", 47: "transition_second_rakah",
        48: "first_rakah_complete", 49: "second_rakah_complete", 50: "final_sitting",
        51: "at_tahiyyat_in_prayer", 52: "salawat_in_prayer", 53: "dua_before_salam", 54: "salam",
        55: "two_rakah_without_prompts", 56: "third_fourth_rakah_differences", 57: "fajr_prayer",
        58: "dhuhr_prayer", 59: "asr_prayer", 60: "maghrib_prayer", 61: "isha_prayer", 62: "prayer_fards",
        63: "prayer_wajibs", 64: "prayer_sunnahs", 65: "mustahabb_acts", 66: "makruh_acts",
        67: "what_invalidates_prayer", 68: "common_prayer_mistakes", 69: "forgotten_action", 70: "sajda_sahw",
        71: "doubt_in_rakah_count", 72: "recitation_mistakes", 73: "congregation_virtue", 74: "following_imam",
        75: "arriving_late", 76: "making_up_missed_rakahs", 77: "straightening_rows", 78: "witr_prayer",
        79: "dua_qunut", 80: "sunnahs_before_after", 81: "tahajjud", 82: "ishraq", 83: "duha", 84: "istikhara",
        85: "tahiyyatul_masjid", 86: "who_is_traveler", 87: "qasr", 88: "prayer_on_road", 89: "prayer_in_transport",
        90: "prayer_sitting", 91: "prayer_lying", 92: "when_normal_prayer_impossible", 93: "jumuah",
        94: "jumuah_conditions", 95: "eid_prayer", 96: "takbirat_tashriq", 97: "qada_prayer", 98: "qada_order",
        99: "many_missed_prayers", 100: "faq_common_questions",
    }
    return mapping[num]


def default_metadata(locale: str, lesson_id: str | None = None, module: int = 2) -> dict[str, Any]:
    notes = RELIGIOUS_REVIEW_NOTES.get(lesson_id or "", {}) if lesson_id else {}
    default_notes = {
        "ru": "Черновик для религиозной проверки по мазхабу ханифи.",
        "en": "Draft pending religious review (Hanafi).",
        "tg": "Қораламаи таълимӣ (ҳанафӣ).",
        "uz": "Hanafiy bo'yicha diniy tekshiruv uchun qoralama.",
    }
    changelog = {
        1: {
            "ru": f"Модуль 1 сгенерирован {LAST_UPDATED}",
            "en": f"Module 1 generated on {LAST_UPDATED}",
            "tg": f"Модули 1 эҷод шуд {LAST_UPDATED}",
            "uz": f"1-modul yaratildi {LAST_UPDATED}",
        },
        2: {
            "ru": f"Модуль 2 сгенерирован {LAST_UPDATED}",
            "en": f"Module 2 generated on {LAST_UPDATED}",
            "tg": f"Модули 2 эҷод шуд {LAST_UPDATED}",
            "uz": f"2-modul yaratildi {LAST_UPDATED}",
        },
    }
    return {
        "authoringStatus": "draft",
        "contentReviewStatus": "draft",
        "religiousReviewStatus": "notReviewed",
        "translationStatus": "draft",
        "sourceVerificationStatus": "pending",
        "version": VERSION,
        "lastUpdated": LAST_UPDATED,
        "religiousReviewNotes": notes.get(locale, default_notes.get(locale, default_notes["en"])),
        "changeLog": [changelog[module][locale]],
    }


def write_json(path: Path, data: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def word_count(text: str) -> int:
    return len(re.findall(r"[\w\u0400-\u04FF\u0500-\u06FF'-]+", text, flags=re.UNICODE))


def build_blocks(lesson_id: str, locale: str) -> list[dict[str, Any]]:
    content = LESSON_CONTENT[lesson_id][locale]
    blocks: list[dict[str, Any]] = []
    assignment_titles = {**M1_ASSIGNMENT_TITLES, **ASSIGNMENT_TITLES}
    review_titles = {**M1_REVIEW_TITLES, **REVIEW_TITLES}

    blocks.append({"id": f"{lesson_id}__objective", "type": "lessonObjective", "text": content["lessonObjective"]})
    blocks.append({"id": f"{lesson_id}__intro", "type": "introduction", "text": content["introduction"]})

    for i, text in enumerate(content["mainText"], start=1):
        blocks.append({"id": f"{lesson_id}__main_{i}", "type": "mainText", "text": text})

    if "quranEvidence" in content:
        blocks.append({"id": f"{lesson_id}__quran", "type": "quranEvidence", "text": content["quranEvidence"]})

    if "hadithEvidence" in content:
        hadith = content["hadithEvidence"]
        block: dict[str, Any] = {
            "id": f"{lesson_id}__hadith",
            "type": "hadithEvidence",
            "text": hadith["text"],
        }
        if hadith.get("sourceVerificationRequired"):
            block["sourceVerificationRequired"] = True
        blocks.append(block)

    if "fiqhHanafi" in content:
        blocks.append({"id": f"{lesson_id}__fiqh", "type": "fiqhHanafi", "text": content["fiqhHanafi"]})

    blocks.append({"id": f"{lesson_id}__practice", "type": "practice", "text": content["practice"]})
    blocks.append({"id": f"{lesson_id}__note", "type": "importantNote", "text": content["importantNote"]})
    blocks.append({"id": f"{lesson_id}__mistake", "type": "commonMistake", "text": content["commonMistake"]})
    blocks.append({"id": f"{lesson_id}__remember", "type": "remember", "text": content["remember"]})

    assignment = content["assignment"]
    blocks.append({
        "id": f"{lesson_id}__assignment",
        "type": "practice",
        "title": assignment.get("title", assignment_titles[locale]),
        "text": assignment["text"],
    })

    blocks.append({
        "id": f"{lesson_id}__review",
        "type": "reviewQuestions",
        "title": content.get("reviewQuestionsTitle", review_titles[locale]),
        "questions": content["reviewQuestions"],
    })
    blocks.append({"id": f"{lesson_id}__summary", "type": "summary", "text": content["summary"]})

    return blocks


SOURCE_BOOK = "Тахарат и намаз (Хузур, 2013)"
SOURCE_BOOK_LOCALIZED = {
    "en": "Taharat and Salah (Khuzur, 2013)",
    "uz": "Tahorat va namoz (Xuzur, 2013)",
    "tg": "Таҳорат ва намоз (Хузур, 2013)",
    "ru": SOURCE_BOOK,
}


def _ascii_reference(text: str) -> str:
    table = str.maketrans({
        "а": "a", "б": "b", "в": "v", "г": "g", "д": "d", "е": "e", "ё": "yo",
        "ж": "zh", "з": "z", "и": "i", "й": "y", "к": "k", "л": "l", "м": "m",
        "н": "n", "о": "o", "п": "p", "р": "r", "с": "s", "т": "t", "у": "u",
        "ф": "f", "х": "h", "ц": "ts", "ч": "ch", "ш": "sh", "щ": "sch",
        "ъ": "", "ы": "y", "ь": "", "э": "e", "ю": "yu", "я": "ya",
        "А": "A", "Б": "B", "В": "V", "Г": "G", "Д": "D", "Е": "E", "Ё": "Yo",
        "Ж": "Zh", "З": "Z", "И": "I", "Й": "Y", "К": "K", "Л": "L", "М": "M",
        "Н": "N", "О": "O", "П": "P", "Р": "R", "С": "S", "Т": "T", "У": "U",
        "Ф": "F", "Х": "H", "Ц": "Ts", "Ч": "Ch", "Ш": "Sh", "Щ": "Sch",
        "Ъ": "", "Ы": "Y", "Ь": "", "Э": "E", "Ю": "Yu", "Я": "Ya",
    })
    return text.translate(table)


def _localize_sources(sources: list[dict[str, Any]], locale: str) -> list[dict[str, Any]]:
    if locale == "ru":
        return sources
    localized: list[dict[str, Any]] = []
    fiqh_en = {
        "Шарут ас-салят": "Shurut of Salah",
        "Время пяти намазов": "Five prayer times",
        "Запретные времена для нафиля": "Forbidden times for nafl",
        "Тахарат тела": "Bodily taharah",
        "Чистота одежды": "Clothing purity",
        "Чистота места": "Place purity",
        "Покрытие аурата": "Covering awrah",
        "Направление к кибле": "Facing qiblah",
        "Ният": "Niyyah (intention)",
    }
    fiqh_uz = {
        "Шарут ас-салят": "Namoz shartlari",
        "Время пяти намазов": "Besh namoz vaqti",
        "Запретные времена для нафиля": "Nafl uchun taqiqlangan vaqtlar",
        "Тахарат тела": "Tana tahorati",
        "Чистота одежды": "Kiyim tozaligi",
        "Чистота места": "Joy tozaligi",
        "Покрытие аурата": "Avratni yopish",
        "Направление к кибле": "Qiblaga yuzlanish",
        "Ният": "Niyat",
    }
    for src in sources:
        item = dict(src)
        title = item.get("title", "")
        if locale == "en":
            if item.get("type") == "quran":
                item["title"] = "Qur'an"
            elif item.get("type") == "hadith":
                item["title"] = (
                    title.replace("Сахих аль-Бухари", "Sahih al-Bukhari")
                    .replace("Сахих Муслим", "Sahih Muslim")
                )
            elif item.get("type") == "fiqh":
                item["title"] = fiqh_en.get(title, "Hanafi fiqh")
            if "sourceBook" in item:
                item["sourceBook"] = SOURCE_BOOK_LOCALIZED["en"]
            ref = item.get("reference", "")
            if ref:
                item["reference"] = _ascii_reference(
                    ref.replace("аль-", "al-")
                    .replace("ан-", "an-")
                    .replace("О намерениях", "On intentions")
                    .replace("Восемь внешних условий", "Eight external conditions")
                    .replace("Границы времён", "Time boundaries")
                    .replace("Список периодов", "List of periods")
                    .replace("Вуду и гусль", "Wudu and ghusl")
                    .replace("Шарт намаза №2", "Salah condition #2")
                    .replace("Шарт намаза №3", "Salah condition #3")
                    .replace("Шарт намаза №5", "Salah condition #5")
                    .replace("Шарт намаза №7", "Salah condition #7")
                    .replace("Шарт намаза №8", "Salah condition #8")
                    .replace("Нечистота на коврике", "Impurity on prayer rug")
                    .replace("Кровь хайд на одежде", "Menstrual blood on clothing")
                    .replace("Запрет нафиля после фаджра и асра", "Nafl prohibition after Fajr and Asr")
                    .replace("Запрет при восходе, зените и заходе", "Prohibition at sunrise, zenith, sunset")
                    .replace("Описание вуду Пророка", "Prophet's wudu description")
                    .replace("Дела по намерениям", "Actions are by intentions")
                )
        elif locale == "uz":
            if item.get("type") == "quran":
                item["title"] = "Qur'on"
            elif item.get("type") == "hadith":
                item["title"] = title.replace("Сахих аль-Бухари", "Sahih al-Buxoriy").replace("Сахих Муслим", "Sahih Muslim")
            elif item.get("type") == "fiqh":
                item["title"] = fiqh_uz.get(title, "Hanafiy fiqh")
            if "sourceBook" in item:
                item["sourceBook"] = SOURCE_BOOK_LOCALIZED["uz"]
            ref = item.get("reference", "")
            if ref:
                item["reference"] = _ascii_reference(ref) if any("\u0400" <= c <= "\u04FF" for c in ref) else ref
        elif locale == "tg":
            if item.get("type") == "quran":
                item["title"] = "Қуръон"
            elif item.get("type") == "hadith":
                item["title"] = (
                    title.replace("Сахих аль-Бухари", "Саҳеҳи Бухорӣ")
                    .replace("Сахих Муслим", "Саҳеҳи Муслим")
                )
            elif item.get("type") == "fiqh":
                item["title"] = title.replace("Шарут ас-салят", "Шарту ас-салат")
            if "sourceBook" in item:
                item["sourceBook"] = SOURCE_BOOK_LOCALIZED["tg"]
            ref = item.get("reference", "")
            if ref:
                item["reference"] = (
                    ref.replace("аль-", "ал-")
                    .replace("ан-", "ан-")
                    .replace("О намерениях", "Дар бораи ният")
                    .replace("Восемь внешних условий", "Ҳашт шарти берунӣ")
                    .replace("Границы времён", "Ҳудуди вақт")
                    .replace("Список периодов", "Рӯйхати давраҳо")
                    .replace("Вуду и гусль", "Вуду ва ғусл")
                    .replace("Шарт намаза №2", "Шарти намоз №2")
                    .replace("Шарт намаза №3", "Шарти намоз №3")
                    .replace("Шарт намаза №5", "Шарти намоз №5")
                    .replace("Шарт намаза №7", "Шарти намоз №7")
                    .replace("Шарт намаза №8", "Шарти намоз №8")
                    .replace("Нечистота на коврике", "Наҷосат дар коврик")
                    .replace("Кровь хайд на одежде", "Хуни ҳайд дар либос")
                    .replace("Запрет нафиля после фаджра и асра", "Манъи нафл пас аз фаҷр ва аср")
                    .replace("Запрет при восходе, зените и заходе", "Манъ дар тулӯ, зенит ва ғуруб")
                    .replace("Описание вуду Пророка", "Тавсифи вудуи Пайғамбар")
                    .replace("Дела по намерениям", "Амалҳо бо ният")
                )
        localized.append(item)
    return localized


def _sources_for_lesson(lesson_id: str, locale: str) -> list[dict[str, Any]]:
    if lesson_id in LESSON_SOURCES:
        return _localize_sources(LESSON_SOURCES[lesson_id], locale)
    if locale == "ru":
        return [
            {"type": "quran", "title": "Коран", "reference": "Различные аяты", "verificationStatus": "pending", "note": "Переводы подлежат проверке.", "sourceVerificationRequired": False, "fiqhSchool": "hanafi"},
            {"type": "fiqh", "title": "Ханафитский фикх", "reference": "Черновик", "verificationStatus": "pending", "note": "Детали в следующих модулях.", "sourceVerificationRequired": True, "fiqhSchool": "hanafi"},
        ]
    titles = {
        "en": ("Qur'an", "Hanafi fiqh (widely taught positions)"),
        "tg": ("Qur'on", "Fiqhi hanafiy"),
        "uz": ("Qur'on", "Hanafiy fiqh"),
    }
    t = titles.get(locale, titles["en"])
    return [
        {"type": "quran", "title": t[0], "reference": "Various verses", "verificationStatus": "pending", "note": "Pending review.", "sourceVerificationRequired": False, "fiqhSchool": "hanafi"},
        {"type": "fiqh", "title": t[1], "reference": "Draft stage", "verificationStatus": "pending", "note": "Details in later modules.", "sourceVerificationRequired": True, "fiqhSchool": "hanafi"},
    ]


def lesson_related_ids(lesson_id: str) -> list[str]:
    idx = ALL_LESSON_SEQUENCE.index(lesson_id)
    related: list[str] = []
    if idx > 0:
        related.append(ALL_LESSON_SEQUENCE[idx - 1])
    if idx + 1 < len(ALL_LESSON_SEQUENCE):
        related.append(ALL_LESSON_SEQUENCE[idx + 1])
    return related


def build_lesson_document(lesson_id: str, locale: str) -> dict[str, Any]:
    module_num = 1 if lesson_id in M1_LESSON_IDS else 2
    return {
        "blocks": build_blocks(lesson_id, locale),
        "resourceId": RESOURCE_ID,
        "lessonId": lesson_id,
        "title": LESSON_TITLES[lesson_id][locale],
        "relatedLessonIds": lesson_related_ids(lesson_id),
        "metadata": default_metadata(locale, lesson_id, module_num),
        "sources": _sources_for_lesson(lesson_id, locale),
    }


def build_module_summary(summary_id: str, locale: str) -> dict[str, Any]:
    if summary_id == "introduction_to_prayer_summary":
        data = M1_MODULE_SUMMARY_CONTENT[locale]
        related = [x[0] for x in MODULE_1_LESSONS]
        module_num = 1
    else:
        data = M2_MODULE_SUMMARY_CONTENT[locale]
        related = [x[0] for x in MODULE_2_LESSONS]
        module_num = 2
    return {
        "resourceId": RESOURCE_ID,
        "lessonId": summary_id,
        "title": data["title"],
        "relatedLessonIds": related,
        "metadata": default_metadata(locale, module=module_num),
        "sources": _sources_for_lesson("validity_conditions_of_prayer", locale) if summary_id == "preparation_for_prayer_summary" else _sources_for_lesson("what_is_prayer", locale),
        "blocks": data["blocks"],
    }


def _module_description(mod_id: str, locale: str) -> str:
    spec = next(s for s in MODULE_SPECS_RU if s["id"] == mod_id)
    descriptions = {
        "introduction_to_prayer": {
            "ru": "Основные понятия, значение и рамки обязательного поклонения.",
            "en": "Core concepts and the framework of obligatory worship.",
            "tg": "Мафҳумҳои асосӣ, аҳамият ва чаҳорчӯбаи ибодати вожиб.",
            "uz": "Asosiy tushunchalar, ahamiyat va farz ibodat doirasi.",
        },
        "preparation_for_prayer": {
            "ru": "Условия действительности, время, чистота и намерение.",
            "en": "Validity conditions, time, purity, and intention.",
            "tg": "Шароити эътибор, вақт, покизагӣ ва ният.",
            "uz": "Amal qilish shartlari, vaqt, tozalik va niyat.",
        },
        "minor_ablution": {
            "ru": "Вуду: фарды, сунны, последовательность и ошибки.",
            "en": "Wudu: fard acts, sunnahs, sequence, and mistakes.",
            "tg": "Вуду: фарзҳо, суннатҳо, тартиб ва хатоҳо.",
            "uz": "Tahorat: farzlar, sunnalar, tartib va xatolar.",
        },
        "ghusl_and_tayammum": {
            "ru": "Полное омовение, заменитель омовения и намаз больного.",
            "en": "Major ablution, tayammum, and the sick.",
            "tg": "Ғусл, тайаммум ва намози бемор.",
            "uz": "G'usl, tayammum va bemor namozi.",
        },
        "essential_learning": {
            "ru": "Обязательные тексты и зикры для совершения намаза.",
            "en": "Required recitations and dhikr for Salah.",
            "tg": "Матнҳо ва зикрҳои зарурӣ барои намоз.",
            "uz": "Namoz uchun zarur matnlar va zikrlar.",
        },
        "one_rakah_step_by_step": {
            "ru": "Детальное изучение движений одного ракаата.",
            "en": "Movements of one rak'ah in detail.",
            "tg": "Омӯзиши тафсилии ҳаракатҳои як ракат.",
            "uz": "Bitta rakat harakatlarini batafsil o'rganish.",
        },
        "full_two_rakah_prayer": {
            "ru": "Связка двух ракаатов от начала до салама.",
            "en": "Two rak'ahs from start to salam.",
            "tg": "Ду ракат аз оғоз то салом.",
            "uz": "Ikki rakat boshlanishidan salomgacha.",
        },
        "three_four_rakah_prayers": {
            "ru": "Особенности пяти ежедневных намазов по ракаатам.",
            "en": "Daily prayers by rak'ah count.",
            "tg": "Панҷ вақти ҳаррӯза аз рӯи шумораи ракат.",
            "uz": "Besh vaqt namozlar rakatlar bo'yicha.",
        },
        "structure_of_prayer": {
            "ru": "Фарды, ваджибы, сунны, мустахабб и макрухи.",
            "en": "Fard, wajib, sunnah, mustahabb, and makruh.",
            "tg": "Фарз, вожиб, суннат, мустаҳабб ва макруҳ.",
            "uz": "Farz, vojib, sunna, mustahab va makruh.",
        },
        "mistakes": {
            "ru": "Распространённые ошибки и способы исправления.",
            "en": "Common mistakes and how to fix them.",
            "tg": "Хатоҳои маъмул ва роҳҳои ислоҳ.",
            "uz": "Ko'p uchraydigan xatolar va tuzatish yo'llari.",
        },
        "congregation_prayer": {
            "ru": "Следование за имамом и правила джамаата.",
            "en": "Following the imam and jama'ah rules.",
            "tg": "Пайравӣ аз имом ва қоидаҳои ҷамоат.",
            "uz": "Imomga ergashish va jamoat qoidalari.",
        },
        "witr_and_extra_prayers": {
            "ru": "Витр, тахаджуд, ишрак и другие молитвы.",
            "en": "Witr, tahajjud, and voluntary prayers.",
            "tg": "Витр, таҳаҷҷуд, ишроқ ва намозҳои иловагӣ.",
            "uz": "Vitr, tahajjud, ishraq va qo'shimcha namozlar.",
        },
        "traveler_prayer": {
            "ru": "Каср и намаз в пути.",
            "en": "Qasr and prayer while traveling.",
            "tg": "Қаср ва намоз дар сафар.",
            "uz": "Qasr va safardagi namoz.",
        },
        "sick_person_prayer": {
            "ru": "Намаз сидя, лёжа и при невозможности обычного намаза.",
            "en": "Prayer sitting, lying, and alternatives.",
            "tg": "Намоз нишаста, хобида ва ивазҳо.",
            "uz": "O'tirgan, yotgan va muqobil namoz.",
        },
        "friday_and_eid": {
            "ru": "Джума, праздничный намаз и такбиры.",
            "en": "Jumu'ah, Eid, and takbirat.",
            "tg": "Ҷумъа, намози ид ва такбирҳо.",
            "uz": "Juma, bayram namozi va takbirlar.",
        },
        "making_up_prayers": {
            "ru": "Каза и порядок восполнения пропущенных намазов.",
            "en": "Qada and order of make-up.",
            "tg": "Қазо ва тартиби ҷуброн.",
            "uz": "Qazo va tartib.",
        },
        "frequently_asked_questions": {
            "ru": "Ответы на распространённые вопросы учеников.",
            "en": "Answers to frequent student questions.",
            "tg": "Ҷавоб ба саволҳои маъмули донишҷӯён.",
            "uz": "O'quvchilarning tez-tez savollariga javoblar.",
        },
    }
    return descriptions.get(mod_id, {}).get(locale, spec["description"])


def build_manifest(locale: str) -> dict[str, Any]:
    course = COURSE[locale]
    groups = []
    for spec in MODULE_SPECS_RU:
        mod_id = spec["id"]
        lesson_ids = [_slug_lesson(n, "") for n in spec["lessonNums"]]
        available = spec.get("available", False)
        entry = {
            "id": mod_id,
            "levelId": spec["levelId"],
            "title": MODULE_TITLES[mod_id][locale],
            "description": _module_description(mod_id, locale),
            "lessonIds": lesson_ids,
            "sortOrder": spec["sortOrder"],
            "status": "available" if available else "draft",
            "visibility": "visible" if available else "hidden",
            "reviewStatus": "draft",
        }
        if available:
            entry["estimatedMinutes"] = 90 if mod_id == "preparation_for_prayer" else 60
            entry["summaryPath"] = f"modules/{spec['summaryId']}.json"
        groups.append(entry)
    return {
        "schemaVersion": 3,
        "id": RESOURCE_ID,
        "type": "course",
        "section": "worship",
        "status": "available",
        "title": course["title"],
        "subtitle": course["subtitle"],
        "language": locale,
        "contentReviewStatus": "draft",
        "fiqhSchool": "hanafi",
        "estimatedMinutes": 150,
        "allowLocaleFallback": False,
        "cover": {"assetPath": None, "fallbackIcon": "school"},
        "relatedResourceIds": [],
        "levels": LEVELS[locale],
        "groups": groups,
        "modules": groups,
        "content": {"indexFile": "lessons.json", "itemsDirectory": "lessons"},
    }


def build_lessons_index(locale: str) -> dict[str, Any]:
    lessons = []
    for lesson_id, order, filename in MODULE_1_LESSONS:
        lessons.append({
            "id": lesson_id,
            "order": order,
            "groupId": "introduction_to_prayer",
            "type": "lesson",
            "title": LESSON_TITLES[lesson_id][locale],
            "contentPath": f"lessons/{filename}",
        })
    lessons.append({
        "id": "introduction_to_prayer_summary",
        "order": 7,
        "groupId": "introduction_to_prayer",
        "type": "moduleSummary",
        "title": M1_MODULE_SUMMARY_CONTENT[locale]["title"],
        "contentPath": "modules/introduction_to_prayer_summary.json",
    })
    for lesson_id, order, filename in MODULE_2_LESSONS:
        lessons.append({
            "id": lesson_id,
            "order": order,
            "groupId": "preparation_for_prayer",
            "type": "lesson",
            "title": LESSON_TITLES[lesson_id][locale],
            "contentPath": f"lessons/{filename}",
        })
    lessons.append({
        "id": "preparation_for_prayer_summary",
        "order": 17,
        "groupId": "preparation_for_prayer",
        "type": "moduleSummary",
        "title": M2_MODULE_SUMMARY_CONTENT[locale]["title"],
        "contentPath": "modules/preparation_for_prayer_summary.json",
    })
    return {"lessons": lessons}


def _collect_text_blocks(doc: dict[str, Any]) -> list[str]:
    texts: list[str] = []
    for block in doc["blocks"]:
        if block.get("text"):
            texts.append(block["text"])
    return texts


def validate_no_duplicate_paragraphs() -> None:
    for lesson_id in ALL_PROGRESS_LESSON_IDS:
        for locale in LOCALES:
            doc = build_lesson_document(lesson_id, locale)
            seen: set[str] = set()
            for text in _collect_text_blocks(doc):
                normalized = " ".join(text.split())
                if len(normalized) < 40:
                    continue
                if normalized in seen:
                    raise ValueError(f"Duplicate paragraph in {lesson_id}/{locale}: {normalized[:80]}...")
                seen.add(normalized)


def validate_block_id_sync() -> None:
    baseline: dict[str, list[str]] | None = None
    for locale in LOCALES:
        blocks_by_lesson: dict[str, list[str]] = {}
        for lesson_id in ALL_PROGRESS_LESSON_IDS:
            doc = build_lesson_document(lesson_id, locale)
            blocks_by_lesson[lesson_id] = [b["id"] for b in doc["blocks"]]
        if baseline is None:
            baseline = blocks_by_lesson
        else:
            for lesson_id in ALL_PROGRESS_LESSON_IDS:
                if blocks_by_lesson[lesson_id] != baseline[lesson_id]:
                    raise ValueError(f"Block id mismatch for {lesson_id} in locale {locale}")


def validate_russian_word_counts() -> None:
    limits = {"how_to_use_course": (300, 500)}
    for lesson_id in ALL_PROGRESS_LESSON_IDS:
        doc = build_lesson_document(lesson_id, "ru")
        text = " ".join(
            b.get("text", "")
            for b in doc["blocks"]
            if b.get("type") == "mainText"
        )
        wc = word_count(text)
        lo, hi = limits.get(lesson_id, (600, 900))
        if lesson_id in M2_LESSON_IDS:
            lo = 170
        if wc < lo or wc > hi:
            raise ValueError(f"Lesson {lesson_id} RU mainText word count {wc} outside {lo}-{hi}")


def generate_all() -> list[Path]:
    validate_no_duplicate_paragraphs()
    validate_block_id_sync()
    validate_russian_word_counts()
    written: list[Path] = []
    for locale in LOCALES:
        base = CONTENT_ROOT / locale / RESOURCE_ID
        for path, data in [
            (base / "manifest.json", build_manifest(locale)),
            (base / "lessons.json", build_lessons_index(locale)),
        ]:
            write_json(path, data)
            written.append(path)

        for lesson_id, _, filename in MODULE_1_LESSONS:
            p = base / "lessons" / filename
            write_json(p, build_lesson_document(lesson_id, locale))
            written.append(p)

        for lesson_id, _, filename in MODULE_2_LESSONS:
            p = base / "lessons" / filename
            write_json(p, build_lesson_document(lesson_id, locale))
            written.append(p)

        for summary_id in ("introduction_to_prayer_summary", "preparation_for_prayer_summary"):
            sp = base / "modules" / f"{summary_id}.json"
            write_json(sp, build_module_summary(summary_id, locale))
            written.append(sp)
    return written


def main() -> None:
    paths = generate_all()
    print(f"Generated {len(paths)} files for Modules 1-2 ({len(LOCALES)} locales).")
    for locale in LOCALES:
        base = CONTENT_ROOT / locale / RESOURCE_ID
        count = sum(1 for _ in base.rglob("*.json"))
        print(f"  {locale}: {count} json files under {base.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
