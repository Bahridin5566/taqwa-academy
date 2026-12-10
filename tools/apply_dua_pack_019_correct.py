#!/usr/bin/env python3
"""Apply corrected DUA-PACK-019: collections/references + revert wrong pack."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

WRONG_IDS = [
    "distress_tawhid_three_names",
    "yunus_distress",
    "sufficient_allah_and_trust",
    "entrust_affair_to_allah",
    "after_unwanted_event_decree",
    "fear_of_people_allah_sufficient",
    "protection_from_enemy",
    "allah_suffice_against_them",
    "fear_and_grief_reliance",
]

MORNING_ADHKAR = [
    "morning_by_allah",
    "morning_by_your_power",
    "morning_dominion_full",
    "morning_blessings_acknowledgment",
    "sayyidul_istighfar",
    "raditu_billahi",
    "bismillah_protection",
    "morning_evening_afiyah",
    "seeking_refuge_from_self",
    "subhanallah_wa_bihamdihi_100",
    "tahlil_100",
    "morning_three_surahs",
    "morning_creation_praise",
    "morning_beneficial_knowledge",
]

EVENING_ADHKAR = [
    "evening_by_allah",
    "evening_by_your_power",
    "evening_dominion_full",
    "evening_blessings_acknowledgment",
    "sayyidul_istighfar",
    "raditu_billahi",
    "bismillah_protection",
    "morning_evening_afiyah",
    "seeking_refuge_from_self",
    "subhanallah_wa_bihamdihi_100",
    "tahlil_100",
    "evening_three_surahs",
    "evening_creation_protection",
]

DAILY_ESSENTIAL = [
    "waking_up",
    "after_wudu",
    "entering_toilet",
    "leaving_toilet",
    "leaving_home",
    "entering_mosque",
    "before_eating",
    "after_eating_provision",
    "sayyidul_istighfar",
    "evening_by_allah",
    "entering_home",
    "before_sleep_dua",
    "sleep_surrender",
]

OTHER_AFTER_PRAYER = [
    "help_in_worship",
    "accept_our_deeds",
    "allahumma_antas_salam",
    "fajr_tahlil_ten",
    "maghrib_tahlil_ten",
    "fajr_beneficial_knowledge_provision_deeds",
]

BAQARAH_ARABIC = (
    "آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ "
    "كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ "
    "وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۗ "
    "لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ "
    "رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ "
    "رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ "
    "أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ"
)

BAQARAH_CONTENT = {
    "ru": {
        "transliteration": (
            "Amana ar-Rasulu bima unzila ilayhi min Rabbihi wal-mu’minun. "
            "Kullun amana billahi wa mala’ikatihi wa kutubihi wa rusulihi la nufarriqu bayna ahadin min rusulihi. "
            "Wa qalu sami‘na wa ata‘na. Ghufranaka Rabbana wa ilaykal-masir. "
            "La yukallifullahu nafsan illa wus‘aha. Laha ma kasabat wa ‘alayha ma iktasabat. "
            "Rabbana la tu’akhidhna in nasina aw akhta’na. Rabbana wa la tahmil ‘alayna isran kama hamaltahu ‘alal-ladhina min qablina. "
            "Rabbana wa la tuhammilna ma la taqata lana bih. Wa‘fu ‘anna waghfir lana warhamna. "
            "Anta Mawlana fansurna ‘alal-qawmil-kafirin."
        ),
        "translation": (
            "Посланник уверовал в то, что ниспослано ему от его Господа, и верующие также. "
            "Все уверовали в Аллаха, Его ангелов, Его Писания и Его посланников. "
            "Они сказали: «Мы не делаем различия между каким-либо из Его посланников. Мы слышим и повинуемся. "
            "Прости нас, Господь наш, и к Тебе предстоит возвращение». "
            "Аллах не возлагает на душу сверх её возможностей. Ей — то, что она заработала, и против неё — то, что она приобрела. "
            "«Господь наш, не взыскивай с нас, если мы забудем или ошибёмся. Господь наш, не возлагай на нас бремени, "
            "подобного тому, что возложил Ты на тех, кто был до нас. Господь наш, не возлагай на нас того, чего нам не по силам. "
            "Прости нас, прости нас и помилуй нас. Ты — наш Покровитель, так помоги нам против неверующего народа»."
        ),
        "source": "Коран, сура «Аль-Бакара», 2:285–286",
        "notes": "Два последних аята суры «Аль-Бакара». Читаются полностью, включая аят о вере и аят с дуа.",
    },
    "en": {
        "transliteration": (
            "Amana ar-Rasulu bima unzila ilayhi min Rabbihi wal-mu'minun. "
            "Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulihi la nufarriqu bayna ahadin min rusulihi. "
            "Wa qalu sami'na wa ata'na. Ghufranaka Rabbana wa ilaykal-masir. "
            "La yukallifullahu nafsan illa wus'aha. Laha ma kasabat wa 'alayha ma iktasabat. "
            "Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. "
            "Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna waghfir lana warhamna. "
            "Anta Mawlana fansurna 'alal-qawmil-kafirin."
        ),
        "translation": (
            "The Messenger has believed in what was revealed to him from his Lord, and so have the believers. "
            "All of them have believed in Allah, His angels, His Books and His messengers, "
            "saying: \"We make no distinction between any of His messengers. We hear and obey. "
            "Your forgiveness, our Lord, and to You is the final return.\" "
            "Allah does not burden a soul beyond its capacity. It will have what it earned, and against it what it acquired. "
            "\"Our Lord, do not impose blame upon us if we forget or make a mistake. Our Lord, do not lay upon us a burden "
            "like that which You laid upon those before us. Our Lord, do not burden us with that which we have no strength to bear. "
            "Pardon us, forgive us and have mercy upon us. You are our Protector, so grant us victory over the disbelieving people.\""
        ),
        "source": "Qur'an, Surah al-Baqarah, 2:285–286",
        "notes": "The final two verses of Surah al-Baqarah. Recite both verses in full, including the verse of faith and the supplication.",
    },
    "tg": {
        "transliteration": (
            "Amana ar-Rasulu bima unzila ilayhi min Rabbihi wal-mu'minun. "
            "Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulihi la nufarriqu bayna ahadin min rusulihi. "
            "Wa qalu sami'na wa ata'na. Ghufranaka Rabbana wa ilaykal-masir. "
            "La yukallifullahu nafsan illa wus'aha. Laha ma kasabat wa 'alayha ma iktasabat. "
            "Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. "
            "Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna waghfir lana warhamna. "
            "Anta Mawlana fansurna 'alal-qawmil-kafirin."
        ),
        "translation": (
            "Паёмбар ба он чи аз ҷониби Парвардигораш бар ӯ нозил шудааст, имон овард ва мӯъминон низ. "
            "Ҳама ба Аллоҳ, фариштагони Ӯ, китобҳои Ӯ ва паёмбарони Ӯ имон оварданд. "
            "Гуфтанд: «Мо миёни ҳеҷ яке аз паёмбарони Ӯ фарқ намегузорем. Мо мешунавем ва итоат мекунем. "
            "Мо ба омӯзиши Ту мегузарем, Парвардигори мо, ва ба Сӯи Ту бозгашт аст». "
            "Аллоҳ бар ҷоне бори аз тавонаш зиёд намегузорад. Барои он чи ба даст овардааст ва бар зидди он чи гирифтааст. "
            "«Парвардигори мо, агар фаромӯш кунем ё хато кунем, моро мазаммат накун. Парвардигори мo, бар мо бори вазнине нагузор, "
            "монанди бори онҳое ки пеш аз мо буданд. Парвардигори мo, бар мо чизе нагузор, ки тавонашро надорем. "
            "Моро биафв кун, моро биомурз ва бар мo раҳм кун. Ту Валии мо ҳастӣ, пас моро бар қавми кофирон ёрӣ де»."
        ),
        "source": "Қуръон, сураи «Бақара», 2:285–286",
        "notes": "Ду ояти охири сураи «Бақара». Ҳар ду оят, аз ҷумла ояти имон ва дуо, пурра хонда мешаванд.",
    },
    "uz": {
        "transliteration": (
            "Amana ar-Rasulu bima unzila ilayhi min Rabbihi wal-mu'minun. "
            "Kullun amana billahi wa mala'ikatihi wa kutubihi wa rusulihi la nufarriqu bayna ahadin min rusulihi. "
            "Wa qalu sami'na wa ata'na. Ghufranaka Rabbana wa ilaykal-masir. "
            "La yukallifullahu nafsan illa wus'aha. Laha ma kasabat wa 'alayha ma iktasabat. "
            "Rabbana la tu'akhidhna in nasina aw akhta'na. Rabbana wa la tahmil 'alayna isran kama hamaltahu 'alal-ladhina min qablina. "
            "Rabbana wa la tuhammilna ma la taqata lana bih. Wa'fu 'anna waghfir lana warhamna. "
            "Anta Mawlana fansurna 'alal-qawmil-kafirin."
        ),
        "translation": (
            "Payg‘ambar Parvardigoridan unga nozil qilingan narsaga iymon keltirdi, mo‘minlar ham. "
            "Ularning barchasi Allohga, Uning farishtalariga, kitoblariga va payg‘ambarlariga iymon keltirdilar. "
            "Ular dedilar: «Biz Uning payg‘ambarlari orasida farq qilmaymiz. Biz eshitdik va itoat qildik. "
            "Kechir, Robbimiz, va Senga qaytish bor». "
            "Alloh hech bir jonga uning quvvatidan ortiq yuk yuklamaydi. U qilgan ishining mukofoti o‘ziga, yomonlikning javobi ham o‘ziga. "
            "«Robbimiz, agar unutgan yoki xato qilgan bo‘lsak, bizni jazolama. Robbimiz, bizdan oldingi kavmlarga yuklaganing kabi "
            "og‘ir yuk yuklama. Robbimiz, bizga quvvatimiz yetmaydigan narsani yuklama. "
            "Bizni kechir, bizni mag‘firat qil va bizga rahm qil. Sen bizning Himoyachimizsan, shu kofir qavmga qarshi bizga yordam ber»."
        ),
        "source": "Qur'on, «Baqara» surasi, 2:285–286",
        "notes": "«Baqara» surasining oxirgi ikki oyati. Ikkala oyat, jumladan iymon oyati va duo, to‘liq o‘qiladi.",
    },
}

SLEEP_KURSI_NOTES = {
    "ru": (
        "Читать перед сном. В хадисе Абу Хурайры رضي الله عنه сообщается о защите Аллаха до утра "
        "и о том, что шайтан не приблизится к читающему."
    ),
    "tg": (
        "Пеш аз хоб хонда мешавад. Дар ҳадиси Абу Ҳурайра رضي الله عنه аз ҳифзи Аллоҳ то саҳар "
        "ва наздик нашудани шайтон хабар дода шудааст."
    ),
    "uz": (
        "Uyqudan oldin o‘qiladi. Abu Hurayra رضي الله عنه hadisida Allohning tonggacha himoyasi "
        "va shaytonning yaqinlashmasligi zikr qilingan."
    ),
    "en": (
        "Recite before sleep. The hadith of Abu Hurayrah رضي الله عنه mentions Allah's protection until morning "
        "and that Satan will not approach the reciter."
    ),
}

SLEEP_KURSI_SOURCE = {
    "ru": "Хадис Абу Хурайры رضي الله عنه, аль-Бухари",
    "tg": "Ҳадиси Абу Ҳурайра رضي الله عنه, ал-Бухорӣ",
    "uz": "Abu Hurayra رضي الله عنه hadisi, al-Buxoriy",
    "en": "Hadith of Abu Hurayrah رضي الله عنه, al-Bukhari",
}

SLEEP_THREE_QULS_NOTES = {
    "ru": (
        "Перед сном соединить ладони, слегка подуть в них, прочитать суры «Аль-Ихляс», «Аль-Фаляк» и «Ан-Нас», "
        "затем протереть доступные части тела. Повторить всю последовательность три раза."
    ),
    "tg": (
        "Пеш аз хоб кафи дастҳоро ба ҳам оварда, ба онҳо сабук дам карда, сураҳои «Ихлос», «Фалақ» ва «Нос»-ро хонед "
        "ва сипас қисмҳои дастраси баданро молед. Тамоми пайдарпайиро се маротиба такрор кунед."
    ),
    "uz": (
        "Uyqudan oldin kaftlarni birlashtirib, ularga yengil dam solib, «Ixlos», «Falaq» va «Nos» suralarini o‘qing, "
        "so‘ng tananing yetadigan qismlarini silang. Butun ketma-ketlikni uch marta takrorlang."
    ),
    "en": (
        "Before sleep, bring the palms together, blow lightly into them, recite Surahs al-Ikhlas, al-Falaq and an-Nas, "
        "then wipe the accessible parts of the body. Repeat the entire sequence three times."
    ),
}

SLEEP_THREE_QULS_SOURCE = {
    "ru": "Хадис ‘Аиши رضي الله عنها, аль-Бухари",
    "tg": "Ҳадиси ‘Оиша رضي الله عنها, ал-Бухорӣ",
    "uz": "Oyisha رضي الله عنها hadisi, al-Buxoriy",
    "en": "Hadith of 'A'ishah رضي الله عنها, al-Bukhari",
}

SLEEP_BAQARAH_NOTES = {
    "ru": (
        "Прочитать ночью последние два аята суры «Аль-Бакара». "
        "В достоверном хадисе сказано, что они будут достаточны прочитавшему их ночью."
    ),
    "tg": (
        "Шабона ду ояти охири сураи «Бақара»-ро хонед. "
        "Дар ҳадиси саҳеҳ омадааст, ки онҳо барои касе, ки шабона мехонад, кофӣ мешаванд."
    ),
    "uz": (
        "Kechasi «Baqara» surasining oxirgi ikki oyatini o‘qing. "
        "Sahih hadisda ularni kechasi o‘qigan kishiga kifoya qilishi aytilgan."
    ),
    "en": (
        "Recite the final two verses of Surah al-Baqarah at night. "
        "An authentic hadith states that they will suffice the person who recites them during the night."
    ),
}

SLEEP_BAQARAH_SOURCE = {
    "ru": "Хадис Абу Мас‘уда аль-Бадри رضي الله عنه, аль-Бухари и Муслим",
    "tg": "Ҳадиси Абу Масъуд ал-Бадрий رضي الله عنه, ал-Бухорӣ ва Муслим",
    "uz": "Abu Mas'ud al-Badriy رضي الله عنه hadisi, al-Buxoriy va Muslim",
    "en": "Hadith of Abu Mas'ud al-Badri رضي الله عنه, al-Bukhari and Muslim",
}


def delete_wrong_files() -> None:
    for locale in LOCALES:
        for item_id in WRONG_IDS:
            path = ITEMS / locale / "duas/items" / f"{item_id}.json"
            if path.exists():
                path.unlink()


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def create_pack_items() -> None:
    for locale in LOCALES:
        items_dir = ITEMS / locale / "duas/items"
        baqarah = BAQARAH_CONTENT[locale]

        write_json(
            items_dir / "last_two_ayahs_baqarah.json",
            {
                "id": "last_two_ayahs_baqarah",
                "status": "available",
                "source": baqarah["source"],
                "notes": baqarah["notes"],
                "entries": [
                    {
                        "arabic": BAQARAH_ARABIC,
                        "transliteration": baqarah["transliteration"],
                        "translation": baqarah["translation"],
                    }
                ],
            },
        )

        write_json(
            items_dir / "morning_adhkar.json",
            {
                "id": "morning_adhkar",
                "type": "collection",
                "status": "available",
                "item_ids": MORNING_ADHKAR,
            },
        )

        write_json(
            items_dir / "evening_adhkar.json",
            {
                "id": "evening_adhkar",
                "type": "collection",
                "status": "available",
                "item_ids": EVENING_ADHKAR,
            },
        )

        write_json(
            items_dir / "ayat_al_kursi.json",
            {
                "id": "ayat_al_kursi",
                "type": "reference",
                "status": "available",
                "related_dua_id": "ayat_al_kursi_after_prayer",
                "context": "morning_evening",
            },
        )

        write_json(
            items_dir / "three_quls.json",
            {
                "id": "three_quls",
                "type": "collection",
                "status": "available",
                "item_ids": ["morning_three_surahs"],
                "context": "morning_evening",
            },
        )

        write_json(
            items_dir / "daily_essential_duas.json",
            {
                "id": "daily_essential_duas",
                "type": "collection",
                "status": "available",
                "item_ids": DAILY_ESSENTIAL,
            },
        )

        write_json(
            items_dir / "other_after_prayer_adhkar.json",
            {
                "id": "other_after_prayer_adhkar",
                "type": "collection",
                "status": "available",
                "item_ids": OTHER_AFTER_PRAYER,
            },
        )

        write_json(
            items_dir / "sleep_ayat_al_kursi.json",
            {
                "id": "sleep_ayat_al_kursi",
                "type": "reference",
                "status": "available",
                "related_dua_id": "ayat_al_kursi_after_prayer",
                "context": "before_sleep",
                "repeat": 1,
                "notes": SLEEP_KURSI_NOTES[locale],
                "context_source": SLEEP_KURSI_SOURCE[locale],
            },
        )

        write_json(
            items_dir / "sleep_three_quls.json",
            {
                "id": "sleep_three_quls",
                "type": "collection_reference",
                "status": "available",
                "related_collection_id": "three_quls",
                "context": "before_sleep",
                "sequence_repeat": 3,
                "notes": SLEEP_THREE_QULS_NOTES[locale],
                "context_source": SLEEP_THREE_QULS_SOURCE[locale],
            },
        )

        write_json(
            items_dir / "sleep_last_ayahs_baqarah.json",
            {
                "id": "sleep_last_ayahs_baqarah",
                "type": "reference",
                "status": "available",
                "related_dua_id": "last_two_ayahs_baqarah",
                "context": "before_sleep",
                "repeat": 1,
                "notes": SLEEP_BAQARAH_NOTES[locale],
                "context_source": SLEEP_BAQARAH_SOURCE[locale],
            },
        )


def patch_catalog(path: Path) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    locale = path.parts[-3]

    title_updates = {
        "ru": {
            "last_two_ayahs_baqarah": "Последние два аята суры «Аль-Бакара»",
            "sleep_ayat_al_kursi": "Аят аль-Курси перед сном",
            "sleep_three_quls": "Три последние суры перед сном",
            "sleep_last_ayahs_baqarah": "Последние аяты «Аль-Бакара» перед сном",
            "three_quls": "Три последние суры Корана",
        },
        "tg": {
            "morning_adhkar": "Азкорҳои саҳар",
            "evening_adhkar": "Азкорҳои шом",
            "ayat_al_kursi": "Оятулкурсӣ",
            "three_quls": "Се сураи охири Қуръон",
            "last_two_ayahs_baqarah": "Ду ояти охири сураи «Бақара»",
            "daily_essential_duas": "Дуоҳои асосии ҳаррӯза",
            "other_after_prayer_adhkar": "Азкорҳои дигари баъд аз намоз",
            "sleep_ayat_al_kursi": "Оятулкурсӣ пеш аз хоб",
            "sleep_three_quls": "Се сураи охир пеш аз хоб",
            "sleep_last_ayahs_baqarah": "Оятҳои охири «Бақара» пеш аз хоб",
        },
        "uz": {
            "morning_adhkar": "Ertalabki zikrlar",
            "evening_adhkar": "Kechki zikrlar",
            "ayat_al_kursi": "Oyatul Kursiy",
            "three_quls": "Qur'onning oxirgi uch surasi",
            "last_two_ayahs_baqarah": "«Baqara» surasining oxirgi ikki oyati",
            "daily_essential_duas": "Asosiy kundalik duolar",
            "other_after_prayer_adhkar": "Namozdan keyingi boshqa zikrlar",
            "sleep_ayat_al_kursi": "Uyqudan oldin Oyatul Kursiy",
            "sleep_three_quls": "Uyqudan oldin oxirgi uch sura",
            "sleep_last_ayahs_baqarah": "Uyqudan oldin «Baqara» surasining oxirgi oyatlari",
        },
        "en": {
            "morning_adhkar": "Morning adhkar",
            "evening_adhkar": "Evening adhkar",
            "ayat_al_kursi": "Ayat al-Kursi",
            "three_quls": "The final three surahs of the Quran",
            "last_two_ayahs_baqarah": "The final two verses of Surah al-Baqarah",
            "daily_essential_duas": "Essential daily duas",
            "other_after_prayer_adhkar": "Other adhkar after prayer",
            "sleep_ayat_al_kursi": "Ayat al-Kursi before sleep",
            "sleep_three_quls": "The final three surahs before sleep",
            "sleep_last_ayahs_baqarah": "The final verses of al-Baqarah before sleep",
        },
    }

    for section in data["sections"]:
        if section["id"] == "trials":
            section["items"] = [
                item
                for item in section["items"]
                if item["id"] not in WRONG_IDS and item["id"] != "anger_refuge"
            ]
            section.pop("disclaimer", None)
        elif section["id"] == "protection":
            section["items"] = [
                item for item in section["items"] if item["id"] not in WRONG_IDS
            ]
            section.pop("disclaimer", None)
        else:
            updates = title_updates.get(locale, {})
            for item in section.get("items", []):
                if item["id"] in updates:
                    item["title"] = updates[item["id"]]

    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    delete_wrong_files()
    create_pack_items()
    for locale in LOCALES:
        patch_catalog(ITEMS / locale / "duas/catalog.json")
    print("DUA-PACK-019 (correct) applied.")


if __name__ == "__main__":
    main()
