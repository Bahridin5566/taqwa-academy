#!/usr/bin/env python3
"""Apply DUA-PACK-022: trials and nature catalog wrappers."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCALES = ("ru", "tg", "uz", "en")
ITEMS = ROOT / "assets/content"

CATALOG_TITLES = {
    "ru": {
        "ease_in_affairs": "Просьба об облегчении дел",
        "anxiety": "При тревоге",
        "grief": "При печали",
        "fear": "При страхе",
        "illness": "При болезни",
        "distress": "При сильном переживании",
        "poverty": "При бедности и нужде",
        "debts": "При долгах",
        "misfortune": "При несчастье",
        "during_rain": "Во время дождя",
    },
    "tg": {
        "ease_in_affairs": "Дархости осонӣ дар корҳо",
        "anxiety": "Ҳангоми изтироб",
        "grief": "Ҳангоми ғамгинӣ",
        "fear": "Ҳангоми тарс",
        "illness": "Ҳангоми беморӣ",
        "distress": "Ҳангоми изтироби сахт",
        "poverty": "Ҳангоми камбизоатӣ ва эҳтиёҷ",
        "debts": "Ҳангоми қарздорӣ",
        "misfortune": "Ҳангоми мусибат",
        "during_rain": "Ҳангоми борон",
    },
    "uz": {
        "ease_in_affairs": "Ishlarni yengillashtirishni so‘rash",
        "anxiety": "Xavotir paytida",
        "grief": "G‘am-qayg‘u paytida",
        "fear": "Qo‘rquv paytida",
        "illness": "Kasallik paytida",
        "distress": "Kuchli tanglik paytida",
        "poverty": "Kambag‘allik va ehtiyoj paytida",
        "debts": "Qarzdorlik paytida",
        "misfortune": "Musibat paytida",
        "during_rain": "Yomg‘ir paytida",
    },
    "en": {
        "ease_in_affairs": "Asking for ease in one’s affairs",
        "anxiety": "During anxiety",
        "grief": "During grief",
        "fear": "During fear",
        "illness": "During illness",
        "distress": "During severe distress",
        "poverty": "During poverty and need",
        "debts": "During debt",
        "misfortune": "During misfortune",
        "during_rain": "During rain",
    },
}

EASE_IN_AFFAIRS_NOTES = {
    "ru": "Контекстный вход к установленной дуа облегчения дозволенного дела. Не объединяет другие формулы облегчения и не обещает обязательного успеха.",
    "tg": "Воридшавии контекстӣ ба дуои собитшудаи осон кардани кори ҳалол. Дигар формулаҳои осониро якҷо намекунад ва муваффақияти ҳатмиро ваъда намедиҳад.",
    "uz": "Ruxsat etilgan ishni yengillashtirish duosiga kontekstli kirish. Boshqa yengillik formulalarini birlashtirmaydi va majburiy muvaffaqiyat va'da qilmaydi.",
    "en": "A contextual entry to the established supplication for ease in lawful affairs. It does not merge other ease formulas or promise compulsory success.",
}

ANXIETY_NOTES = {
    "ru": "Подборка установленных дуа и зикров при тревоге и внутреннем беспокойстве. Дуа и зикр являются частью духовной поддержки. При длительной, тяжёлой тревоге, панических приступах, нарушении сна или повседневной жизни необходимо также обратиться к врачу или специалисту по психическому здоровью.",
    "tg": "Маҷмӯаи дуо ва зикрҳои собитшуда ҳангоми изтироб ва беспокойствии дохилӣ. Дуо ва зикр қисми дастгирии маънавӣ мебошанд. Ҳангоми изтироби тӯлонӣ ё сахт, ҳамлаҳои воҳима, вайроншавии хоб ё зиндагии ҳаррӯза инчунин ба табиб ё мутахассиси солимии равонӣ муроҷиат кардан лозим аст.",
    "uz": "Xavotir va ichki bezovtalikdagi sobit duo va zikrlar to‘plami. Duo va zikr ma’naviy yordamning bir qismidir. Uzoq davom etadigan yoki kuchli xavotir, vahima xurujlari, uyqu yoki kundalik hayot buzilganda shifokor yoki ruhiy salomatlik mutaxassisiga ham murojaat qilish zarur.",
    "en": "A collection of established supplications and remembrances for anxiety and inner unrest. Supplication and remembrance are forms of spiritual support. Persistent or severe anxiety, panic attacks, sleep disruption or impairment of daily life also require consultation with a physician or mental-health professional.",
}

GRIEF_NOTES = {
    "ru": "Подборка установленных дуа при печали и утрате. Дуа не запрещает человеку испытывать естественную печаль. Длительная безнадёжность, потеря интереса к жизни или мысли о самоповреждении требуют срочной профессиональной помощи.",
    "tg": "Маҷмӯаи дуоҳои собитшуда ҳангоми ғамгинӣ ва аз даст додан. Дуо инсонро аз эҳсоси табии ғам боз намедорад. Бенумудии тӯлонӣ, гум кардани шавқи зиндагӣ ё фикрҳои осеб ба худ срочно ба кумаки касбӣ ниёз дорад.",
    "uz": "G‘am va yo‘qotishdagi sobit duolar to‘plami. Duo insonga tabiiy g‘amni his qilishni taqiqlamaydi. Uzoq davom etadigan umidsizlik, hayotga qiziqish yo‘qolishi yoki o‘ziga zarar yetkazish fikrlari shoshilinch kasbiy yordamni talab qiladi.",
    "en": "A collection of established supplications during grief and loss. Supplication does not forbid a person to feel natural sorrow. Prolonged hopelessness, loss of interest in life or thoughts of self-harm require urgent professional help.",
}

FEAR_NOTES = {
    "ru": "Подборка установленных дуа при страхе, опасности и давлении. При реальной опасности необходимо принять меры безопасности; дуа не заменяет обращение в экстренные службы; при насилии следует искать безопасное место.",
    "tg": "Маҷмӯаи дуоҳои собитшуда ҳангоми тарс, хатар ва фишор. Дар хатарҳои воқеӣ чораҳои бехатарӣ зарур аст; дуо ба хизматрасониҳои фаврӣ ҷойгузин намешавад; дар сурти зӯроварӣ бояд ҷои бехатар ёфт.",
    "uz": "Qo‘rquv, xavf va bosimdagi sobit duolar to‘plami. Haqiqiy xavfda xavfsizlik choralarini ko‘rish kerak; duo favqulodda xizmatlarga almashtirilmaydi; zo‘ravonlikda xavfsiz joy topish lozim.",
    "en": "A collection of established supplications during fear, danger and pressure. In real danger, take safety measures; supplication does not replace emergency services; in violence, seek a safe place.",
}

ILLNESS_NOTES = {
    "ru": "Тематический вход в установленные дуа болезни и исцеления из раздела «Болезнь и исцеление». Дуа не заменяет медицинскую помощь, назначенное лечение и срочную помощь при ухудшении состояния.",
    "tg": "Воридшавии мавзӯӣ ба дуоҳои собитшудаи беморӣ ва шифо аз бахши «Беморӣ ва шифо». Дуо ба ёрии табиб, табобати таъиншуда ва кумаки фаврӣ ҷойгузин намешавад.",
    "uz": "«Kasallik va shifo» bo‘limidagi sobit duo va shifoga mavzuli kirish. Duo tibbiy yordam, belgilangan davolash va yomonlashganda shoshilinch yordamning o‘rnini bosmaydi.",
    "en": "A thematic entry into established illness and healing supplications from the illness and healing section. Supplication does not replace medical care, prescribed treatment or urgent help when condition worsens.",
}

DISTRESS_NOTES = {
    "ru": "Контекстный вход к установленной дуа при сильном переживании и стеснении. При кризисном состоянии, мыслях о самоповреждении или потере контроля необходима срочная профессиональная помощь.",
    "tg": "Воридшавии контекстӣ ба дуои собитшудаи изтироби сахт. Дар ҳолати бунёдбар, фикрҳои осеб ба худ ё аз даст додани назорат кумаки касбии срочно лозим аст.",
    "uz": "Kuchli qiynalish duosiga kontekstli kirish. Inqiroz holati, o‘ziga zarar yetkazish fikrlari yoki nazoratni yo‘qotishda shoshilinch kasbiy yordam zarur.",
    "en": "A contextual entry to the established supplication for severe distress. In crisis, thoughts of self-harm or loss of control require urgent professional help.",
}

POVERTY_NOTES = {
    "ru": "Подборка установленных дуа о дозволенном уделе, достаточности и нужде. Дуа не заменяет труд, помощь семьи, закят, социальную поддержку и законные способы заработка; бедность не является доказательством отсутствия достоинства перед Аллахом.",
    "tg": "Маҷмӯаи дуоҳои собитшуда дар бораи ризқи ҳалол, кифоя ва эҳтиёҷ. Дуо меҳнат, ёрии оила, закот, дастгирии иҷтимоӣ ва роҳҳои ҳалоли даромадро ҷойгузин намекунад; камбизоатӣ далили беарзишӣ пеши Аллоҳ нест.",
    "uz": "Halol rizq, kifoya va ehtiyoj haqidagi sobit duolar to‘plami. Duo mehnat, oila yordami, zakot, ijtimoiy yordam va halol daromad yo‘llarining o‘rnini bosmaydi; kambag‘allik Alloh huzurida qadrsizlik dalili emas.",
    "en": "A collection of established supplications for lawful provision, sufficiency and need. Supplication does not replace work, family support, zakat, social assistance or lawful earning; poverty is not proof of worthlessness before Allah.",
}

DEBTS_NOTES = {
    "ru": "Подборка установленных дуа при тяжести долга и давлении. Дуа не отменяет обязанность возвращать долги. Необходимо составить реальный план погашения, связаться с кредиторами и избегать новых необязательных долгов.",
    "tg": "Маҷмӯаи дуоҳои собитшуда ҳангоми сахтии қарз ва фишор. Дуо ӯҳдадории баргардондани қарзро бекор намекунад. Бояд нақшаи воқеии пардохт тартиб дода, бо қарздиҳандагон тамос гирифт ва аз қарзҳои нави нолозим худдорӣ кард.",
    "uz": "Qarz og‘irligi va bosimdagi sobit duolar to‘plami. Duo qarzni qaytarish majburiyatini bekor qilmaydi. Haqiqiy to‘lov rejasi tuzish, qarz beruvchilar bilan bog‘lanish va yangi zarur bo‘lmagan qarzlardan saqlanish kerak.",
    "en": "A collection of established supplications during the burden of debt and pressure. Supplication does not remove the duty to repay debts. A realistic repayment plan, communication with creditors and avoidance of unnecessary new debt are also required.",
}

MISFORTUNE_NOTES = {
    "ru": "Контекстный вход к установленной дуа при постигшей беде. Не сокращает текст до одной истiрджи и не утверждает, что человек не должен скорбеть.",
    "tg": "Воридшавии контекстӣ ба дуои собитшудаи мусибат. Матнро то як истирҷо мухтасар намекунад ва гумон намебарорад, ки инсон наметавонад ғамгин бошад.",
    "uz": "Musibat duosiga kontekstli kirish. Matnni bitta istirojaga qisqartirmaydi va odam qayg‘urmasligi kerak degan fikrni bildirmaydi.",
    "en": "A contextual entry to the established supplication when misfortune strikes. It does not shorten the text to istirja alone or claim that a person must not grieve.",
}

DURING_RAIN_NOTES = {
    "ru": "Контекстный вход к установленной дуа во время дождя. Не смешивается с дуа после дождя; при опасной погоде дуа не заменяет меры безопасности.",
    "tg": "Воридшавии контекстӣ ба дуои собитшудаи ҳангоми борон. Бо дуои баъд аз борон омехта намешавад; дар обуҳавои хатарнок дуо чораҳои бехатариро иваз намекунад.",
    "uz": "Yomg‘ir vaqtidagi sobit duoga kontekstli kirish. Yomg‘irdan keyingi duo bilan aralashtirilmaydi; xavfli ob-havoda duo xavfsizlik choralarining o‘rnini bosmaydi.",
    "en": "A contextual entry to the established supplication during rain. It is not mixed with the after-rain supplication; in dangerous weather, supplication does not replace safety measures.",
}

ANXIETY_ITEMS = ["anxiety_and_debt", "distress_dua", "yunus_dua"]
GRIEF_ITEMS = ["anxiety_and_debt", "calamity_dua", "yunus_dua"]
FEAR_ITEMS = [
    "bismillah_protection",
    "seeking_refuge_from_self",
    "debt_enemy_rejoicing",
    "severe_trials_bad_fate",
]
ILLNESS_ITEMS = [
    "healing_lord_of_mankind",
    "healing_sick",
    "fever_cooling_supplication",
    "pain_in_body",
    "ayyub_affliction_mercy",
]
POVERTY_ITEMS = [
    "lawful_sufficiency_and_grace",
    "need_for_allah_goodness",
    "after_prayer_refuge_disbelief_poverty_grave",
]
DEBTS_ITEMS = [
    "anxiety_and_debt",
    "debt_enemy_rejoicing",
    "before_salam_sin_and_debt",
    "lawful_sufficiency_and_grace",
]


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def reference_card(
    card_id: str,
    related_id: str,
    context: str,
    notes: str,
) -> dict:
    return {
        "id": card_id,
        "type": "reference",
        "status": "available",
        "related_dua_id": related_id,
        "context": context,
        "notes": notes,
    }


def collection_card(card_id: str, item_ids: list[str], notes: str) -> dict:
    return {
        "id": card_id,
        "type": "collection",
        "status": "available",
        "item_ids": item_ids,
        "notes": notes,
    }


def create_items() -> None:
    for locale in LOCALES:
        items_dir = ITEMS / locale / "duas/items"

        write_json(
            items_dir / "ease_in_affairs.json",
            reference_card(
                "ease_in_affairs",
                "make_difficulty_easy",
                "general_affairs",
                EASE_IN_AFFAIRS_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "anxiety.json",
            collection_card("anxiety", ANXIETY_ITEMS, ANXIETY_NOTES[locale]),
        )

        write_json(
            items_dir / "grief.json",
            collection_card("grief", GRIEF_ITEMS, GRIEF_NOTES[locale]),
        )

        write_json(
            items_dir / "fear.json",
            collection_card("fear", FEAR_ITEMS, FEAR_NOTES[locale]),
        )

        write_json(
            items_dir / "illness.json",
            collection_card("illness", ILLNESS_ITEMS, ILLNESS_NOTES[locale]),
        )

        write_json(
            items_dir / "distress.json",
            reference_card(
                "distress",
                "distress_dua",
                "trials",
                DISTRESS_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "poverty.json",
            collection_card("poverty", POVERTY_ITEMS, POVERTY_NOTES[locale]),
        )

        write_json(
            items_dir / "debts.json",
            collection_card("debts", DEBTS_ITEMS, DEBTS_NOTES[locale]),
        )

        write_json(
            items_dir / "misfortune.json",
            reference_card(
                "misfortune",
                "calamity_dua",
                "trials",
                MISFORTUNE_NOTES[locale],
            ),
        )

        write_json(
            items_dir / "during_rain.json",
            reference_card(
                "during_rain",
                "when_raining",
                "nature",
                DURING_RAIN_NOTES[locale],
            ),
        )


def patch_catalog(path: Path) -> None:
    locale = path.parts[-3]
    titles = CATALOG_TITLES[locale]
    data = json.loads(path.read_text(encoding="utf-8"))
    for section in data["sections"]:
        for item in section.get("items", []):
            if item["id"] in titles:
                item["title"] = titles[item["id"]]
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main() -> None:
    create_items()
    for locale in LOCALES:
        patch_catalog(ITEMS / locale / "duas/catalog.json")
    print("DUA-PACK-022 applied.")


if __name__ == "__main__":
    main()
