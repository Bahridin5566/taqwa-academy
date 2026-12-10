#!/usr/bin/env python3
"""Publish topic_faith_in_trials from inbox TXT."""

from convert_inbox_topics_batch import (
    EN_HADITH,
    EN_VERSE,
    INBOX,
    RU_COMPANION_TAWBAH,
    RU_HADITH,
    RU_VERSE,
    TG_COMPANION,
    TG_HADITH,
    TG_VERSE,
    UZ_COMPANION_SABR,
    UZ_HADITH,
    UZ_VERSE,
)
from topic_inbox_converter import LocaleSpec, TopicConfig, publish_topic

EN_VERSE_TRIALS = EN_VERSE + (
    "What do we understand from this verse?",
    "What do we understand from these verses?",
)
EN_COMPANION_TRIALS = EN_HADITH + ("What do we understand from this statement?",)


def faith_in_trials_specs() -> dict[str, LocaleSpec]:
    return {
        "ru": LocaleSpec(
            title="Вера во время испытаний",
            source_title="Вера во время испытаний",
            next_title="Имон ҳангоми озмоишҳо",
            subtitle=(
                "Испытания неизбежны в жизни каждого человека, но крепкая вера "
                "помогает сохранить спокойствие, надежду и покорность Аллаху "
                "в любых обстоятельствах."
            ),
            headings=(
                "Испытания неизбежны в жизни каждого человека.",
                "Основная мысль",
                "Что важно помнить о вере в испытаниях?",
                "Что говорит Коран?",
                "Что сказал Посланник Аллаха ﷺ",
                "Как понимали это сподвижники",
                "Как объясняли учёные",
                "Простое объяснение",
                "Частые ошибки",
                "Проверь себя",
                "Практика недели",
                "Краткий итог",
            ),
            objective="После изучения этой темы вы узнаете:",
            quran_intro="Аллах сказал:",
            verse_explanations=RU_VERSE,
            hadith_explanations=RU_HADITH
            + (
                "Что мы понимаем из этого хадиса?",
                "Что мы понимаем из этого хадиса",
            ),
            companion_explanations=RU_COMPANION_TAWBAH,
            summary_intro="Запомните:",
            life_examples_fallback=(
                "Потеря работы может приблизить человека к Аллаху сильнее, чем годы благополучия.",
                "Болезнь иногда возвращает сердце к поклонению, дуа и благодарности.",
                "Настоящая вера проявляется не в отсутствии трудностей, а в терпении и уповании на Аллаха.",
            ),
        ),
        "tg": LocaleSpec(
            title="Имон дар вақти озмоишҳо",
            source_title="Имон ҳангоми озмоишҳо",
            next_title="Sinovlar vaqtida iymon",
            subtitle=(
                "Озмоишҳо дар зиндагии ҳар як инсон ногузиранд, аммо имони "
                "қавӣ ба инсон кумак мекунад, ки оромӣ, умед ва итоати Аллоҳро "
                "дар ҳар ҳолат нигоҳ дорад."
            ),
            headings=(
                "Озмоишҳо дар зиндагии ҳар як инсон ногузиранд.",
                "Фикри асосӣ",
                "Чӣ бояд дар бораи имон дар озмоиш дар хотир дошт?",
                "Қуръон чӣ мегӯяд?",
                "Расули Аллоҳ ﷺ чӣ фармуданд?",
                "Саҳобагони Паёмбар ﷺ ин мавзӯъро чӣ гуна мефаҳмиданд?",
                "Олимон ин мавзӯъро чӣ гуна шарҳ додаанд?",
                "Шарҳи одӣ",
                "Хатогиҳои маъмул",
                "Худро бисанҷед",
                "Амалиёти ҳафта",
                "Хулосаи кӯтоҳ",
            ),
            objective="Пас аз омӯзиши ин мавзуъ шумо мефаҳмед:",
            quran_intro="Аллоҳ таъоло мефармояд:",
            verse_explanations=TG_VERSE,
            hadith_explanations=TG_HADITH,
            companion_explanations=TG_COMPANION,
            summary_intro="Дар хотир доред:",
            life_examples_fallback=(
                "Аз даст додани кор метавонад инсонро ба Аллоҳ наздиктар кунад.",
                "Беморӣ баъзан дилро ба ибодат, дуо ва шукр бармегардонад.",
                "Имони ҳақиқӣ дар сабр ва таваккул зоҳир мешавад, на дар беозмоишӣ.",
            ),
        ),
        "uz": LocaleSpec(
            title="Sinovlar vaqtida iymon",
            source_title="Sinovlar vaqtida iymon",
            next_title="Faith During Trials",
            subtitle=(
                "Har bir inson hayotida sinovlarga duch keladi, lekin mustahkam "
                "iymon qiyinchilik vaqtida ham xotirjamlik, umid va Allohga "
                "bo\u2018ysunishni saqlab qolishga yordam beradi."
            ),
            headings=(
                "Har bir inson hayotida sinovlarga duch keladi.",
                "Asosiy g'oya",
                "Sinovda iymon haqida nima esda tutish kerak?",
                "Qur'on nima deydi?",
                "Rasululloh \ufdfa nima dedilar?",
                "Sahobalar bu mavzuni qanday tushunganlar?",
                "Olimlar bu mavzuni qanday tushuntirganlar?",
                "Oddiy tushuntirish",
                "Keng tarqalgan xatolar",
                "O'zingizni sinab ko'ring",
                "Ushbu hafta uchun amaliy vazifalar",
                "Qisqacha xulosa",
            ),
            objective="Ushbu mavzuni o'rganganingizdan so'ng siz quyidagilarni bilib olasiz:",
            quran_intro="Alloh taolo marhamat qiladi:",
            verse_explanations=UZ_VERSE,
            hadith_explanations=UZ_HADITH,
            companion_explanations=UZ_COMPANION_SABR
            + (
                "Ushbu so'zdan nimani tushunamiz?",
            ),
            summary_intro="Yodingizda bo'lsin:",
            life_examples_fallback=(
                "Ishni yo'qotish insonni Allohga ko'proq yaqinlashtirishi mumkin.",
                "Kasallik ba'zan qalbni ibodat, duo va shukrga qaytaradi.",
                "Haqiqiy iymon sinovlarsiz emas, sabr va tavakkalda namoyon bo'ladi.",
            ),
        ),
        "en": LocaleSpec(
            title="Faith During Trials",
            source_title="Faith During Trials",
            next_title=None,
            subtitle=(
                "Every person faces trials in life, but strong faith helps preserve "
                "calm, hope, and obedience to Allah in every circumstance."
            ),
            headings=(
                "Every person faces trials in life.",
                "The Main Idea",
                "What Should You Remember About Faith in Trials?",
                "What Does the Qur\u2019an Say?",
                "What Did the Messenger of Allah \ufdfa Say?",
                "How Did the Companions Understand This Topic?",
                "How Did the Scholars Explain This Topic?",
                "A Simple Explanation",
                "Common Mistakes",
                "Examine Yourself",
                "Practice for This Week",
                "Brief Summary",
            ),
            objective="After studying this topic, you will understand:",
            quran_intro="Allah the Exalted says:",
            quran_intros=("Allah the Exalted says:", "Allah says:"),
            verse_explanations=EN_VERSE_TRIALS,
            hadith_explanations=EN_HADITH
            + (
                "What do we understand from this hadith?",
            ),
            companion_explanations=EN_COMPANION_TRIALS,
            summary_intro="Always remember:",
            life_examples_fallback=(
                "Losing a job can sometimes bring a person closer to Allah than years of ease.",
                "Illness can return the heart to worship, dua, and gratitude.",
                "True faith appears in patience and trust in Allah, not in the absence of hardship.",
            ),
        ),
    }


if __name__ == "__main__":
    publish_topic(
        TopicConfig(
            topic_id="topic_faith_in_trials",
            content_file="faith_in_trials",
            block_prefix="faith_in_trials",
            source_path=INBOX / "Вера во время испытаний.txt",
            specs=faith_in_trials_specs(),
            hadith_count=5,
            sources=[
                {
                    "type": "quran",
                    "title": "Qur'an",
                    "reference": "Al-Ankabut 29:2-3; Al-Baqarah 2:155-157",
                    "verificationStatus": "pending",
                },
                {
                    "type": "hadith",
                    "title": "Sahih al-Bukhari; Sahih Muslim",
                    "reference": "Muslim 2999; Al-Bukhari 5641; Muslim 2573",
                    "verificationStatus": "pending",
                },
                {
                    "type": "commentary",
                    "title": "An-Nawawi; Al-Ghazali; Ibn al-Qayyim",
                    "reference": "Sources are stated alongside the relevant passages",
                    "verificationStatus": "pending",
                },
            ],
        )
    )
