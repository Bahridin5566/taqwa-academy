#!/usr/bin/env python3
"""Publish topic_faith_signs_contemplation from inbox TXT."""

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

RU_COMPANION_WORDS = RU_COMPANION_TAWBAH + (
    "Что мы понимаем из этих слов?",
    "Что мы понимаем из этих слов",
)

EN_HADITH_SIGNS = EN_HADITH + (
    "What Do We Learn from This Hadith?",
    "What do we learn from this hadith?",
)
EN_COMPANION_SIGNS = EN_HADITH_SIGNS + (
    "What Do We Learn from This?",
    "What do we learn from this?",
)
EN_VERSE_SIGNS = EN_VERSE + ("What Do We Learn from This Verse?",)


def faith_signs_contemplation_specs() -> dict[str, LocaleSpec]:
    return {
        "ru": LocaleSpec(
            title="Размышление над знамениями Аллаха",
            source_title="Размышление над знамениями Аллаха",
            next_title="Андеша кардан дар бораи нишонаҳои Аллоҳ",
            subtitle=(
                "Размышление над знамениями Аллаха — это внимательное наблюдение "
                "за Его творениями и деяниями, которое приводит человека к познанию "
                "величия Аллаха, укреплению имана и благодарности Ему."
            ),
            headings=(
                "Почему это важно?",
                "Основная мысль",
                "Что относится к знамениям Аллаха?",
                "Что говорит Коран?",
                "Что сказал Посланник Аллаха ﷺ?",
                "Как понимали это сподвижники?",
                "Как объясняли учёные?",
                "Простое объяснение",
                "Частые ошибки",
                "Проверь себя",
                "Практика на эту неделю",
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
            companion_explanations=RU_COMPANION_WORDS,
            summary_intro="Запомните главное:",
            life_examples_fallback=(
                "Порядок творения указывает на мудрость и могущество Аллаха — размышление превращает обычное наблюдение в укрепление веры.",
                "Знамения видны не только в природе, но и в собственной жизни верующего, если он смотрит сердцем, а не только глазами.",
                "Настоящее размышление ведёт к благодарности, смирению и поклонению, а не к пустому любованию.",
            ),
        ),
        "tg": LocaleSpec(
            title="Тафаккур дар нишонаҳои Аллоҳ",
            source_title="Андеша кардан дар бораи нишонаҳои Аллоҳ",
            next_title="Allohning alomatlari haqida tafakkur qilish",
            subtitle=(
                "Андеша кардан дар бораи нишонаҳои Аллоҳ — бо диққат мушоҳида "
                "намудани офаридаҳо ва корҳои Ӯст, ки инсонро ба шинохти бузургии "
                "Аллоҳ, мустаҳкам шудани имон ва шукргузорӣ мерасонад."
            ),
            headings=(
                "Чаро ин муҳим аст?",
                "Андешаи асосӣ",
                "Ба нишонаҳои Аллоҳ чӣ дохил мешавад?",
                "Қуръон чӣ мегӯяд?",
                "Паёмбари Аллоҳ ﷺ чӣ фармуданд?",
                "Саҳобагони Паёмбар ﷺ инро чӣ гуна мефаҳмиданд?",
                "Уламо чӣ гуна шарҳ додаанд?",
                "Шарҳи сода",
                "Хатогиҳои маъмул",
                "Худро бисанҷед",
                "Машқ барои ин ҳафта",
                "Хулосаи кӯтоҳ",
            ),
            objective="Пас аз омӯзиши ин мавзӯъ шумо мефаҳмед:",
            quran_intro="Аллоҳ мефармояд:",
            verse_explanations=TG_VERSE,
            hadith_explanations=TG_HADITH,
            companion_explanations=TG_COMPANION,
            summary_intro="Нуктаҳои асосиро дар хотир нигоҳ доред:",
            life_examples_fallback=(
                "Тартиби офариниш ба ҳикмат ва қудрати Аллоҳ далолат мекунад — андеша мушоҳидаи оддиро ба устувор шудани имон табдил медиҳад.",
                "Нишонаҳо на танҳо дар табиат, балки дар зиндагии мӯъмин низ намоён мешаванд, агар инсон бо дил бингарад.",
                "Андешаи ҳақиқӣ ба шукр, фурӯтанӣ ва ибодат мерасонад, на ба лаззати беҳадаф.",
            ),
        ),
        "uz": LocaleSpec(
            title="Allohning oyat va alomatlari haqida tafakkur qilish",
            source_title="Allohning alomatlari haqida tafakkur qilish",
            next_title="Reflecting on the Signs of Allah",
            subtitle=(
                "Allohning alomatlari haqida tafakkur qilish — Uning yaratganlari "
                "va amallarini diqqat bilan kuzatishdir. Bu insonni Allohning "
                "buyukligini tan olishga, iymonni mustahkamlashga va shukr qilishga olib keladi."
            ),
            headings=(
                "Nima uchun bu muhim?",
                "Asosiy fikr",
                "Allohning alomatlariga nimalar kiradi?",
                "Qur\u2019on nima deydi?",
                "Allohning Rasuli ﷺ nima dedilar?",
                "Sahobalar buni qanday tushunganlar?",
                "Ulamolar buni qanday tushuntirganlar?",
                "Oddiy tushuntirish",
                "Keng tarqalgan xatolar",
                "O\u2018zingizni tekshiring",
                "Ushbu hafta uchun amaliyot",
                "Qisqacha xulosa",
            ),
            objective="Ushbu mavzuni o\u2018rganganingizdan so\u2018ng siz quyidagilarni bilib olasiz:",
            quran_intro="Alloh taolo marhamat qiladi:",
            verse_explanations=UZ_VERSE + ("Bu oyatdan nimani tushunamiz?",),
            hadith_explanations=UZ_HADITH + ("Bu hadisdan nimani tushunamiz?",),
            companion_explanations=UZ_COMPANION_SABR
            + (
                "Bu so'zlardan nimani tushunamiz?",
                "Bu so\u2018zlardan nimani tushunamiz?",
            ),
            summary_intro="Asosiy fikrlarni eslab qoling:",
            life_examples_fallback=(
                "Yaratilishdagi tartib Allohning hikmati va qudratiga dalolat qiladi — tafakkur oddiy kuzatishni iymonni mustahkamlashga aylantiradi.",
                "Alomatlar nafaqat tabiatda, balki mo'minning o'z hayotida ham ko'rinadi, agar u faqat ko'z bilan emas, qalb bilan qarasa.",
                "Haqiqiy tafakkur shukr, kamtarlik va ibodatga olib keladi, behuda hayran qolishga emas.",
            ),
        ),
        "en": LocaleSpec(
            title="Reflecting on the Signs of Allah",
            source_title="Reflecting on the Signs of Allah",
            next_title=None,
            subtitle=(
                "Reflecting on the signs of Allah is careful observation of His "
                "creation and actions, which leads a person to recognize Allah's "
                "greatness, strengthen faith, and grow in gratitude."
            ),
            headings=(
                "Why Is This Important?",
                "Main Idea",
                "What Is Included Among the Signs of Allah?",
                "What Does the Qur\u2019an Say?",
                "What Did the Messenger of Allah ﷺ Say?",
                "How Did the Companions Understand This?",
                "How Did the Scholars Explain This?",
                "A Simple Explanation",
                "Common Mistakes",
                "Check Yourself",
                "Practice for This Week",
                "Brief Conclusion",
            ),
            objective="After studying this lesson, you will understand:",
            quran_intro="Allah says:",
            verse_explanations=EN_VERSE_SIGNS,
            hadith_explanations=EN_HADITH_SIGNS,
            companion_explanations=EN_COMPANION_SIGNS,
            summary_intro="Remember the main points:",
            life_examples_fallback=(
                "The order of creation points to Allah's wisdom and power — reflection turns ordinary observation into stronger faith.",
                "Signs appear not only in nature but also in a believer's own life when he looks with the heart, not only with the eyes.",
                "True reflection leads to gratitude, humility, and worship, not to aimless admiration.",
            ),
        ),
    }


if __name__ == "__main__":
    publish_topic(
        TopicConfig(
            topic_id="topic_faith_signs_contemplation",
            content_file="faith_signs_contemplation",
            block_prefix="faith_signs_contemplation",
            source_path=INBOX / "Размышление над знамениями Аллаха.txt",
            specs=faith_signs_contemplation_specs(),
            sources=[
                {
                    "type": "quran",
                    "title": "Qur'an",
                    "reference": "Ali 'Imran 3:190; Adh-Dhariyat 51:20-21",
                    "verificationStatus": "pending",
                },
                {
                    "type": "hadith",
                    "title": "Sahih al-Bukhari; Sahih Muslim",
                    "reference": "Al-Bukhari 183, 1042; Muslim 763",
                    "verificationStatus": "pending",
                },
                {
                    "type": "commentary",
                    "title": "Ibn al-Qayyim; Ibn Kathir",
                    "reference": "Sources are stated alongside the relevant passages",
                    "verificationStatus": "pending",
                },
            ],
        )
    )
