#!/usr/bin/env python3
"""Generate duas catalog and item JSON for ru, tg, uz, en."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")

# Section id -> emoji + item ids (stable across locales)
SECTIONS = [
    ("favorites", "⭐", []),
    (
        "morning_evening",
        "🌅",
        [
            "morning_adhkar",
            "evening_adhkar",
            "ayat_al_kursi",
            "three_quls",
            "last_two_ayahs_baqarah",
            "daily_essential_duas",
        ],
    ),
    (
        "after_prayer",
        "🤲",
        [
            "istighfar_3",
            "allahumma_antas_salam",
            "subhanallah_33",
            "alhamdulillah_33",
            "allahu_akbar_34",
            "la_ilaha_illallah_wahdahu",
            "other_after_prayer_adhkar",
        ],
    ),
    (
        "before_sleep",
        "🌙",
        [
            "before_sleep_dua",
            "sleep_ayat_al_kursi",
            "sleep_three_quls",
            "sleep_last_ayahs_baqarah",
            "waking_at_night_dua",
        ],
    ),
    (
        "after_waking",
        "☀",
        [
            "after_sleep_dua",
            "gratitude_new_life",
            "after_waking_adhkar",
        ],
    ),
    (
        "prayer_mosque",
        "🕌",
        [
            "before_wudu",
            "after_wudu",
            "going_to_prayer",
            "entering_mosque",
            "leaving_mosque",
            "during_adhan",
            "after_adhan",
        ],
    ),
    (
        "food_drink",
        "🍽",
        [
            "before_eating",
            "after_eating",
            "forgot_bismillah",
            "breaking_fast",
            "visiting_guests",
            "after_meal_treat",
        ],
    ),
    (
        "home_travel",
        "🚶",
        [
            "leaving_home",
            "entering_home",
            "before_travel",
            "traveler_dua",
            "returning_home",
            "new_home",
        ],
    ),
    (
        "family",
        "👨‍👩‍👧",
        [
            "for_parents",
            "for_children",
            "for_spouse",
            "newborn",
            "for_family",
            "for_relatives",
        ],
    ),
    (
        "work_study",
        "💼",
        [
            "before_work",
            "before_exam",
            "rabbi_zidni_ilma",
            "useful_knowledge",
            "halal_rizq_work",
            "ease_in_affairs",
        ],
    ),
    (
        "trials",
        "❤️",
        [
            "anxiety",
            "grief",
            "fear",
            "illness",
            "distress",
            "poverty",
            "debts",
            "misfortune",
        ],
    ),
    (
        "nature",
        "🌧",
        [
            "during_rain",
            "after_rain",
            "strong_wind",
            "thunder_lightning",
            "new_moon",
        ],
    ),
    (
        "protection",
        "🛡",
        [
            "from_shaytan",
            "from_evil_eye",
            "from_sorcery",
            "from_harm",
            "protect_children",
            "protect_property",
        ],
    ),
    (
        "repentance",
        "🤲",
        [
            "sayyidul_istighfar",
            "istighfar",
            "yunus_dua",
            "forgiveness_sins",
            "repentance_after_mistake",
        ],
    ),
    (
        "rizq",
        "💰",
        [
            "halal_rizq",
            "barakah",
            "ease_debts",
            "success_trade",
            "blessing_work",
        ],
    ),
    (
        "quranic_duas",
        "📖",
        [
            "rabbana_atina",
            "rabbana_ghfir_lana",
            "rabbi_zidni_ilma_quran",
            "rabbighfir_li",
            "rabbishrahli_sadri",
            "rabbi_inni_lima_anzalta",
            "rabbana_la_tuzigh",
            "rabbana_hablana",
            "other_quranic_duas",
        ],
    ),
    (
        "prophets_duas",
        "👤",
        [
            "dua_adam",
            "dua_nuh",
            "dua_ibrahim",
            "dua_musa",
            "dua_yunus",
            "dua_ayyub",
            "dua_zakariya",
            "dua_isa",
            "dua_muhammad",
        ],
    ),
]

TITLES: dict[str, dict[str, str]] = {
    "ru": {
        "favorites": "Избранные",
        "morning_evening": "Утренние и вечерние азкары",
        "after_prayer": "После намаза",
        "before_sleep": "Перед сном",
        "after_waking": "После пробуждения",
        "prayer_mosque": "Намаз и мечеть",
        "food_drink": "Еда и питьё",
        "home_travel": "Дом и дорога",
        "family": "Семья",
        "work_study": "Работа и учёба",
        "trials": "Испытания",
        "nature": "Природные явления",
        "protection": "Защита",
        "repentance": "Покаяние",
        "rizq": "Ризк и благодать",
        "quranic_duas": "Дуа из Корана",
        "prophets_duas": "Дуа пророков",
        "morning_adhkar": "Утренние азкары",
        "evening_adhkar": "Вечерние азкары",
        "ayat_al_kursi": "Аят аль-Курси",
        "three_quls": "Три последние суры Корана",
        "last_two_ayahs_baqarah": "Последние два аята суры Аль-Бакара",
        "daily_essential_duas": "Основные ежедневные дуа",
        "istighfar_3": "Истигфар (3 раза)",
        "allahumma_antas_salam": "Аллахумма антас-Салям…",
        "subhanallah_33": "Субханаллах (33)",
        "alhamdulillah_33": "Альхамдулиллях (33)",
        "allahu_akbar_34": "Аллаху Акбар (34)",
        "la_ilaha_illallah_wahdahu": "Ля иляха илля Ллах…",
        "other_after_prayer_adhkar": "Другие азкары после намаза",
        "before_sleep_dua": "Дуа перед сном",
        "sleep_ayat_al_kursi": "Аят аль-Курси",
        "sleep_three_quls": "Три последние суры",
        "sleep_last_ayahs_baqarah": "Последние аяты Аль-Бакара",
        "waking_at_night_dua": "Дуа при пробуждении ночью",
        "after_sleep_dua": "Дуа после сна",
        "gratitude_new_life": "Благодарность за новую жизнь",
        "after_waking_adhkar": "Азкары после пробуждения",
        "before_wudu": "Дуа перед омовением",
        "after_wudu": "После омовения",
        "going_to_prayer": "При выходе на намаз",
        "entering_mosque": "При входе в мечеть",
        "leaving_mosque": "При выходе из мечети",
        "during_adhan": "Во время азана",
        "after_adhan": "После азана",
        "before_eating": "Перед едой",
        "after_eating": "После еды",
        "forgot_bismillah": "Если забыл сказать Бисмиллях",
        "breaking_fast": "При разговении",
        "visiting_guests": "При посещении гостей",
        "after_meal_treat": "После угощения",
        "leaving_home": "Перед выходом из дома",
        "entering_home": "При входе домой",
        "before_travel": "Перед поездкой",
        "traveler_dua": "Дуа путешественника",
        "returning_home": "При возвращении домой",
        "new_home": "При заселении в новое место",
        "for_parents": "За родителей",
        "for_children": "За детей",
        "for_spouse": "За супругов",
        "newborn": "При рождении ребёнка",
        "for_family": "За семью",
        "for_relatives": "За родственников",
        "before_work": "Перед работой",
        "before_exam": "Перед экзаменом",
        "rabbi_zidni_ilma": "Просьба о знаниях",
        "useful_knowledge": "Просьба о полезном знании",
        "halal_rizq_work": "Просьба о халяльном уделе",
        "ease_in_affairs": "Просьба об облегчении дел",
        "anxiety": "При тревоге",
        "grief": "При печали",
        "fear": "При страхе",
        "illness": "При болезни",
        "distress": "При сильном переживании",
        "poverty": "При бедности",
        "debts": "При долгах",
        "misfortune": "При несчастье",
        "during_rain": "Во время дождя",
        "after_rain": "После дождя",
        "strong_wind": "При сильном ветре",
        "thunder_lightning": "При громе и молнии",
        "new_moon": "При новолунии",
        "from_shaytan": "Защита от шайтана",
        "from_evil_eye": "Защита от сглаза",
        "from_sorcery": "Защита от колдовства",
        "from_harm": "Защита от вреда",
        "protect_children": "Защита детей",
        "protect_property": "Защита имущества",
        "sayyidul_istighfar": "Сайидуль-истигфар",
        "istighfar": "Истигфар",
        "yunus_dua": "Дуа пророка Юнуса",
        "forgiveness_sins": "Просьба о прощении грехов",
        "repentance_after_mistake": "Покаяние после ошибок",
        "halal_rizq": "Просьба о халяльном уделе",
        "barakah": "Просьба о баракате",
        "ease_debts": "Просьба об облегчении долгов",
        "success_trade": "Просьба об успехе в торговле",
        "blessing_work": "Просьба о благословении в работе",
        "rabbana_atina": "Rabbana atina fid-dunya…",
        "rabbana_ghfir_lana": "Rabbana ghfir lana…",
        "rabbi_zidni_ilma_quran": "Rabbi zidni ilma",
        "rabbighfir_li": "Rabbighfir li",
        "rabbishrahli_sadri": "Rabbishrah li sadri",
        "rabbi_inni_lima_anzalta": "Rabbi inni lima anzalta…",
        "rabbana_la_tuzigh": "Rabbana la tuzigh qulubana…",
        "rabbana_hablana": "Rabbana hablana…",
        "other_quranic_duas": "Другие коранические дуа",
        "dua_adam": "Дуа Адама",
        "dua_nuh": "Дуа Нуха",
        "dua_ibrahim": "Дуа Ибрахима",
        "dua_musa": "Дуа Мусы",
        "dua_yunus": "Дуа Юнуса",
        "dua_ayyub": "Дуа Айюба",
        "dua_zakariya": "Дуа Закарии",
        "dua_isa": "Дуа Исы",
        "dua_muhammad": "Дуа Мухаммада ﷺ",
    },
    "en": {
        "favorites": "Favorites",
        "morning_evening": "Morning and evening adhkar",
        "after_prayer": "After prayer",
        "before_sleep": "Before sleep",
        "after_waking": "After waking",
        "prayer_mosque": "Prayer and mosque",
        "food_drink": "Food and drink",
        "home_travel": "Home and travel",
        "family": "Family",
        "work_study": "Work and study",
        "trials": "Trials",
        "nature": "Natural events",
        "protection": "Protection",
        "repentance": "Repentance",
        "rizq": "Provision and blessings",
        "quranic_duas": "Duas from the Qur'an",
        "prophets_duas": "Duas of the prophets",
        "morning_adhkar": "Morning adhkar",
        "evening_adhkar": "Evening adhkar",
        "ayat_al_kursi": "Ayat al-Kursi",
        "three_quls": "The three last surahs",
        "last_two_ayahs_baqarah": "Last two verses of Al-Baqarah",
        "daily_essential_duas": "Essential daily duas",
        "istighfar_3": "Istighfar (3 times)",
        "allahumma_antas_salam": "Allahumma antas-Salam…",
        "subhanallah_33": "SubhanAllah (33)",
        "alhamdulillah_33": "Alhamdulillah (33)",
        "allahu_akbar_34": "Allahu Akbar (34)",
        "la_ilaha_illallah_wahdahu": "La ilaha illallah…",
        "other_after_prayer_adhkar": "Other adhkar after prayer",
        "before_sleep_dua": "Du'a before sleep",
        "sleep_ayat_al_kursi": "Ayat al-Kursi",
        "sleep_three_quls": "The three last surahs",
        "sleep_last_ayahs_baqarah": "Last verses of Al-Baqarah",
        "waking_at_night_dua": "Du'a when waking at night",
        "after_sleep_dua": "Du'a after sleep",
        "gratitude_new_life": "Gratitude for a new day",
        "after_waking_adhkar": "Adhkar after waking",
        "before_wudu": "Before wudu",
        "after_wudu": "After wudu",
        "going_to_prayer": "Going to prayer",
        "entering_mosque": "Entering the mosque",
        "leaving_mosque": "Leaving the mosque",
        "during_adhan": "During the adhan",
        "after_adhan": "After the adhan",
        "before_eating": "Before eating",
        "after_eating": "After eating",
        "forgot_bismillah": "If you forgot Bismillah",
        "breaking_fast": "When breaking the fast",
        "visiting_guests": "Visiting guests",
        "after_meal_treat": "After being hosted",
        "leaving_home": "Leaving home",
        "entering_home": "Entering home",
        "before_travel": "Before travel",
        "traveler_dua": "Traveler's du'a",
        "returning_home": "Returning home",
        "new_home": "Moving to a new home",
        "for_parents": "For parents",
        "for_children": "For children",
        "for_spouse": "For spouse",
        "newborn": "At the birth of a child",
        "for_family": "For the family",
        "for_relatives": "For relatives",
        "before_work": "Before work",
        "before_exam": "Before an exam",
        "rabbi_zidni_ilma": "Asking for knowledge",
        "useful_knowledge": "Useful knowledge",
        "halal_rizq_work": "Halal provision",
        "ease_in_affairs": "Ease in affairs",
        "anxiety": "When anxious",
        "grief": "When grieving",
        "fear": "When afraid",
        "illness": "When ill",
        "distress": "In distress",
        "poverty": "In poverty",
        "debts": "When in debt",
        "misfortune": "In misfortune",
        "during_rain": "During rain",
        "after_rain": "After rain",
        "strong_wind": "Strong wind",
        "thunder_lightning": "Thunder and lightning",
        "new_moon": "New moon",
        "from_shaytan": "Protection from Shaytan",
        "from_evil_eye": "Protection from evil eye",
        "from_sorcery": "Protection from sorcery",
        "from_harm": "Protection from harm",
        "protect_children": "Protecting children",
        "protect_property": "Protecting property",
        "sayyidul_istighfar": "Sayyidul istighfar",
        "istighfar": "Istighfar",
        "yunus_dua": "Du'a of Prophet Yunus",
        "forgiveness_sins": "Seeking forgiveness",
        "repentance_after_mistake": "Repentance after mistakes",
        "halal_rizq": "Halal provision",
        "barakah": "Blessings (barakah)",
        "ease_debts": "Relief from debt",
        "success_trade": "Success in trade",
        "blessing_work": "Blessings in work",
        "rabbana_atina": "Rabbana atina fid-dunya…",
        "rabbana_ghfir_lana": "Rabbana ghfir lana…",
        "rabbi_zidni_ilma_quran": "Rabbi zidni ilma",
        "rabbighfir_li": "Rabbighfir li",
        "rabbishrahli_sadri": "Rabbishrah li sadri",
        "rabbi_inni_lima_anzalta": "Rabbi inni lima anzalta…",
        "rabbana_la_tuzigh": "Rabbana la tuzigh qulubana…",
        "rabbana_hablana": "Rabbana hablana…",
        "other_quranic_duas": "Other Qur'anic duas",
        "dua_adam": "Du'a of Adam",
        "dua_nuh": "Du'a of Nuh",
        "dua_ibrahim": "Du'a of Ibrahim",
        "dua_musa": "Du'a of Musa",
        "dua_yunus": "Du'a of Yunus",
        "dua_ayyub": "Du'a of Ayyub",
        "dua_zakariya": "Du'a of Zakariya",
        "dua_isa": "Du'a of Isa",
        "dua_muhammad": "Du'a of Muhammad ﷺ",
    },
}

# Tajik and Uzbek titles — natural translations
TITLES["tg"] = {
    **{k: v for k, v in TITLES["ru"].items()},
    "favorites": "Интихобшуда",
    "morning_evening": "Зикрҳои субҳ ва шом",
    "after_prayer": "Баъд аз намоз",
    "before_sleep": "Пеш аз хоб",
    "after_waking": "Баъд аз бедоршавӣ",
    "prayer_mosque": "Намоз ва масjid",
    "food_drink": "Таом ва нӯшиданӣ",
    "home_travel": "Хона ва сафар",
    "family": "Оила",
    "work_study": "Кор ва таҳсил",
    "trials": "Озмоишҳо",
    "nature": "Офатҳои табиӣ",
    "protection": "Муҳофизат",
    "repentance": "Тавба",
    "rizq": "Ризқ ва баркат",
    "quranic_duas": "Дуоҳои Қуръон",
    "prophets_duas": "Дуоҳои анбиё",
}
TITLES["uz"] = {
    **{k: v for k, v in TITLES["ru"].items()},
    "favorites": "Tanlanganlar",
    "morning_evening": "Ertalabki va kechki zikrlar",
    "after_prayer": "Namozdan keyin",
    "before_sleep": "Uxlashdan oldin",
    "after_waking": "Uyg'ongandan keyin",
    "prayer_mosque": "Namoz va masjid",
    "food_drink": "Ovqat va ichimlik",
    "home_travel": "Uy va safar",
    "family": "Oila",
    "work_study": "Ish va o'qish",
    "trials": "Sinovlar",
    "nature": "Tabiiy hodisalar",
    "protection": "Himoya",
    "repentance": "Tavba",
    "rizq": "Rizq va baraka",
    "quranic_duas": "Qur'ondan duolar",
    "prophets_duas": "Payg'ambarlar duolari",
}

# timeSlots per item for recommendations
TIME_SLOTS: dict[str, list[str]] = {
    "morning_adhkar": ["morning"],
    "evening_adhkar": ["evening"],
    "before_sleep_dua": ["night"],
    "sleep_ayat_al_kursi": ["night"],
    "istighfar_3": ["after_prayer"],
    "subhanallah_33": ["after_prayer"],
    "after_sleep_dua": ["after_waking"],
    "traveler_dua": ["travel"],
    "entering_mosque": ["mosque"],
    "leaving_home": ["travel"],
    "before_travel": ["travel"],
}

# Full item bodies (translation varies by locale; arabic shared)
ITEM_BODIES: dict[str, dict] = {
    "istighfar_3": {
        "repeat": 3,
        "sourceKey": "hadith",
        "arabic": "أَسْتَغْفِرُ اللَّهَ",
        "transliteration": "Astaghfirullah",
        "translations": {
            "ru": "Прошу прощения у Аллаха.",
            "en": "I seek forgiveness from Allah.",
            "tg": "Аз Аллоҳ омӯшиш мепурсам.",
            "uz": "Allohdan magfirat so'rayman.",
        },
    },
    "sayyidul_istighfar": {
        "sourceKey": "hadith_bukhari_muslim",
        "arabic": "اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
        "transliteration": "Allahumma anta Rabbi la ilaha illa anta, khalaqtani wa ana 'abduka…",
        "translations": {
            "ru": "О Аллаh, Ты мой Господь, нет божества кроме Тебя… прости меня, ибо никто не прощает грехи, кроме Тебя.",
            "en": "O Allah, You are my Lord, there is no deity except You… forgive me, for none forgives sins except You.",
            "tg": "Худованди ман, ғайри Ту iloh нест… маро биёбур, зеро ғайри Ту касе гуноҳро намебахшад.",
            "uz": "Ey Alloh, Sen mening Robbimsan, Sendan boshqa iloh yo'q… meni kechir, chunki gunohlarni Sendan boshqa kechiradigan yo'q.",
        },
    },
    "subhanallah_33": {
        "repeat": 33,
        "sourceKey": "hadith_muslim",
        "arabic": "سُبْحَانَ اللَّهِ",
        "transliteration": "SubhanAllah",
        "translations": {
            "ru": "Пречист Аллаh.",
            "en": "Glory be to Allah.",
            "tg": "Аллоҳ пок аст.",
            "uz": "Alloh pokdir.",
        },
    },
    "alhamdulillah_33": {
        "repeat": 33,
        "sourceKey": "hadith_muslim",
        "arabic": "الْحَمْدُ لِلَّهِ",
        "transliteration": "Alhamdulillah",
        "translations": {
            "ru": "Хвала Аллаhу.",
            "en": "All praise is for Allah.",
            "tg": "Ҳамду Аллоҳ.",
            "uz": "Alhamdulillah.",
        },
    },
    "allahu_akbar_34": {
        "repeat": 34,
        "sourceKey": "hadith_muslim",
        "arabic": "اللَّهُ أَكْبَرُ",
        "transliteration": "Allahu Akbar",
        "translations": {
            "ru": "Аллаh Велик.",
            "en": "Allah is the Greatest.",
            "tg": "Аллоҳ бузург аст.",
            "uz": "Alloh buyukdir.",
        },
    },
    "rabbi_zidni_ilma": {
        "sourceKey": "quran_20_114",
        "arabic": "رَبِّ زِدْنِي عِلْمًا",
        "transliteration": "Rabbi zidni 'ilma",
        "translations": {
            "ru": "Господи, приумножь мне знание!",
            "en": "My Lord, increase me in knowledge.",
            "tg": "Парвардигорам, иlmамро афзун кун!",
            "uz": "Robbim, ilmimni ziyoda qil.",
        },
    },
    "before_eating": {
        "sourceKey": "hadith",
        "arabic": "بِسْمِ اللَّهِ",
        "transliteration": "Bismillah",
        "translations": {
            "ru": "Сo именем Аллаhа.",
            "en": "In the name of Allah.",
            "tg": "Бо номи Аллоҳ.",
            "uz": "Alloh nomi bilan.",
        },
    },
    "after_eating": {
        "sourceKey": "hadith",
        "arabic": "الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ",
        "transliteration": "Alhamdu lillahil-ladhi at'amani hadha wa razaqanihi min ghayri hawlin minni wa la quwwah",
        "translations": {
            "ru": "Хвала Аллаhу, Который накормил меня этим и наделил меня без моей силы и могущества.",
            "en": "Praise be to Allah Who fed me this and provided it without any power or strength from me.",
            "tg": "Ҳамду Аллоҳ, ки маро ин таъом дод ва бе қувваи ман рузӣ кард.",
            "uz": "Meni bu taom bilan to'ydirgan va quvvatimsiz rizq qilgan Allohga hamd.",
        },
    },
    "before_sleep_dua": {
        "sourceKey": "hadith_bukhari",
        "arabic": "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا",
        "transliteration": "Bismika Allahumma amutu wa ahya",
        "translations": {
            "ru": "С Твоим именем, о Аллаh, я умираю и живу.",
            "en": "In Your name, O Allah, I die and I live.",
            "tg": "Бо номи Ту, эй Аллоҳ, мемираму зинда мешавам.",
            "uz": "Ey Alloh, Sening isming bilan o'laman va tirilaman.",
        },
    },
    "yunus_dua": {
        "sourceKey": "quran_21_87",
        "arabic": "لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ",
        "transliteration": "La ilaha illa anta subhanaka inni kuntu minaz-zalimin",
        "translations": {
            "ru": "Нет божества, кроме Тебя! Пречист Ты! Поистине, я был among wrongdoers.",
            "en": "There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.",
            "tg": "Ғайри Ту iloh нест, Ту покӣ! Ман ситамкор будам.",
            "uz": "Sendan boshqa iloh yo'q, Sen poksan! Men zolimlardan edim.",
        },
    },
}

SOURCE_LABELS = {
    "hadith": {"ru": "Хадис", "en": "Hadith", "tg": "Ҳадис", "uz": "Hadis"},
    "hadith_muslim": {
        "ru": "Хадис, Муслим",
        "en": "Hadith, Muslim",
        "tg": "Ҳадис, Муслим",
        "uz": "Hadis, Muslim",
    },
    "hadith_bukhari": {
        "ru": "Хадис, аль-Бухари",
        "en": "Hadith, al-Bukhari",
        "tg": "Ҳадис, Бухорӣ",
        "uz": "Hadis, Buxoriy",
    },
    "hadith_bukhari_muslim": {
        "ru": "Хадис, аль-Бухари и Муслим",
        "en": "Hadith, al-Bukhari and Muslim",
        "tg": "Ҳадис, Бухорӣ ва Муслим",
        "uz": "Hadis, Buxoriy va Muslim",
    },
    "quran_20_114": {
        "ru": "Коран, 20:114",
        "en": "Qur'an, 20:114",
        "tg": "Қуръон, 20:114",
        "uz": "Qur'on, 20:114",
    },
    "quran_21_87": {
        "ru": "Коран, 21:87",
        "en": "Qur'an, 21:87",
        "tg": "Қуръон, 21:87",
        "uz": "Qur'on, 21:87",
    },
}

DUA_OF_DAY_PRIORITY = [
    ("after_prayer", "istighfar_3"),
    ("evening", "evening_adhkar"),
    ("night", "before_sleep_dua"),
    ("morning", "morning_adhkar"),
    ("after_waking", "after_sleep_dua"),
    ("travel", "traveler_dua"),
    ("mosque", "entering_mosque"),
]


def build_catalog(locale: str) -> dict:
    titles = TITLES[locale]
    sections = []
    for section_id, emoji, item_ids in SECTIONS:
        if section_id == "favorites":
            sections.append(
                {
                    "id": section_id,
                    "emoji": emoji,
                    "title": titles[section_id],
                    "kind": "favorites",
                    "items": [],
                }
            )
            continue
        items = []
        for item_id in item_ids:
            items.append(
                {
                    "id": item_id,
                    "title": titles.get(item_id, item_id),
                    "timeSlots": TIME_SLOTS.get(item_id, []),
                }
            )
        sections.append(
            {
                "id": section_id,
                "emoji": emoji,
                "title": titles[section_id],
                "items": items,
            }
        )
    return {
        "version": 1,
        "duaOfDayPriority": [
            {"slot": slot, "itemId": item_id}
            for slot, item_id in DUA_OF_DAY_PRIORITY
        ],
        "sections": sections,
    }


def build_item(locale: str, item_id: str) -> dict | None:
    body = ITEM_BODIES.get(item_id)
    if not body:
        return None
    source_key = body.get("sourceKey", "hadith")
    return {
        "id": item_id,
        "status": "available",
        "repeat": body.get("repeat"),
        "source": SOURCE_LABELS.get(source_key, SOURCE_LABELS["hadith"])[locale],
        "entries": [
            {
                "arabic": body["arabic"],
                "transliteration": body["transliteration"],
                "translation": body["translations"][locale],
            }
        ],
    }


def main() -> None:
    for locale in LOCALES:
        base = ROOT / "assets" / "content" / locale / "duas"
        items_dir = base / "items"
        items_dir.mkdir(parents=True, exist_ok=True)
        catalog = build_catalog(locale)
        (base / "catalog.json").write_text(
            json.dumps(catalog, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        all_ids = {
            item_id
            for _, _, ids in SECTIONS
            for item_id in ids
            if item_id
        }
        for item_id in sorted(all_ids):
            item = build_item(locale, item_id)
            if item:
                (items_dir / f"{item_id}.json").write_text(
                    json.dumps(item, ensure_ascii=False, indent=2) + "\n",
                    encoding="utf-8",
                )
    print(f"Generated duas catalog for {', '.join(LOCALES)}")


if __name__ == "__main__":
    main()
