# Terminology Inventory — Taqwa Academy

> Read-only inventory. No replacements performed. Generated: 2026-07-14.

This document lists **current** variants of key Islamic terms across tg / ru / en / uz.  
**Canonical forms** are recommendations for a future `TERMINOLOGY_GUIDE.md` — not yet enforced.

---

## 1. Centralized dictionary status

| Artifact | Status |
|----------|--------|
| `terminology.json` | **Does not exist** |
| `TERMINOLOGY_GUIDE.md` | **Does not exist** |
| ARB Islamic keys | Partial (`hanafiPosition`, `patience*`, `relatedChapter*`) |
| Embedded glossary | `prayer_daily_overview/content.json` → `terms_list` block per locale |
| Dart constants | None for religious terms |
| Terminology tests | **None** |

---

## 2. Master term table

Legend: **C** = recommended canonical for locale | **V** = variant found | **Ctx** = context-specific variant OK

### 2.1 Divine names & Prophet

| Concept | tg | ru | en | uz | Files (examples) |
|---------|----|----|----|----|------------------|
| **God** | **C:** Аллоҳ | **C:** Аллах | **C:** Allah | **C:** Alloh | ARB: `app_{locale}.arb`; `home.json`; `prayer_daily_overview/content.json`; course lessons |
| God (extended) | V: Аллоҳи Таоло | — | — | V: Alloh taolo | `tg/prayer_daily_overview/content.json`; `uz/prayer_daily_overview/content.json` |
| **Messenger ﷺ** | **C:** Расули Худо ﷺ | **C:** Посланник Аллаха ﷺ | **C:** Messenger of Allah ﷺ | **C:** Rasululloh ﷺ | `*/prayer_daily_overview/content.json` (reviewed 2026-07) |
| Messenger in ARB | — (not in ARB) | — | — | — | Terminology is content-only for overview/course |

### 2.2 Scripture & tradition

| Concept | tg | ru | en | uz | Notes |
|---------|----|----|----|----|-------|
| **Qur'an** | Қуръон | Коран / Qur'an refs | Qur'an / Quran | Qur'on / Quron | Mixed in citations |
| **Sunnah** | Суннат | сунна / Сунна | Sunnah | sunnat / sunna | uz: `sunna` in module summary vs `sunnat` in overview |
| **Hadith** | ҳадис / Ҳадис | хадис | hadith / Hadith | hadis | Citation format varies: `(Саҳеҳи Бухорӣ…)` vs `(Sahih al-Bukhari…)` |

### 2.3 Fiqh categories (Hanafi)

| Concept | tg | ru | en | uz | Divergence |
|---------|----|----|----|----|------------|
| **Fard** | фарз | фард | fard | farz | Consistent concept |
| **Wajib** | **V:** воҷиб / вожиб | ваджиб | wajib | vojib | tg spelling split |
| **Sunnah Mu'akkadah** | суннати муаккада | сунна муаккада | Sunnah Mu'akkadah | sunnati muakkada | — |
| **Sunnah Ghayr Mu'akkadah** | суннати ғайри муаккада | сунна гайр муаккада | Sunnah Ghayr Mu'akkadah | sunnati g'ayri muakkada | — |
| **Nafl** | нафл | нафль | nafl | nafl | — |
| **Witr** | **V:** витр / намози витр | витр / Витр | Witr | Vitr | **Major:** overview = wajib/vojib/воҷиб; course lesson 004 = "lesser obligation" / "вуҷуби камтар" |
| **Hanafi school** | мазҳаби ҳанафӣ | **V:** ханафитский мазхаб / мазхабу ханифи | Hanafi school | hanafiy mazhab | ru metadata vs body inconsistency |

### 2.4 Worship & purity

| Concept | tg | ru | en | uz |
|---------|----|----|----|----|
| Prayer (general) | намоз | намаз / салят | Salah / prayer | namoz |
| **Taharah** | таҳорат | тахарат / омовение context | taharah / purification | tahorat |
| **Wudu** | вузу | омовение / вуду | wudu | tahorat (sometimes) |
| **Ghusl** | ғусл | омовение полное / гусль | ghusl | g'usl |
| **Niyyah** | ният | намерение / ният | niyyah / intention | niyat |
| **Khushu** | хушӯъ / хушуъ | смирение / хушу | khushu / humility in prayer | xushu |
| **Rak'ah** | ракат / ракатҳои фарз | ракаат / фард-ракааты | rak'ah / rak'ahs | rakat |

### 2.5 Character & spirituality

| Concept | tg | ru | en | uz | Divergence |
|---------|----|----|----|----|------------|
| **Tawbah** | тавба | покаяние / тавба | repentance / tawbah | tavba | — |
| **Ikhlas** | ихлос | искренность / ихлас | sincerity / ikhlas | ixlos | — |
| **Sabr** | Сабр / сабр | сабр / Сабр | sabr (translit) | Sabr | ARB + content; patience path fully in ARB |
| **Shukr** | шукр / Шукр | благодарность / шукр | gratitude / shukr | shukr | `relatedChapterShukr` |
| **Tawakkul** | таваккул | таваккуль | tawakkul | tawakkul | `relatedChapterTawakkul` |
| **Rida** | Ризо | довольство / ризо | rida / contentment | rizo | `relatedChapterRizo` |
| **Hilm** | Ҳилм / ҳилм | кротость / хильм | hilm / forbearance | hilm | `relatedChapterHilm` |
| **Riya** | риё | рийа / показуха | showing off / riya | riyo | ARB `devGoalFightShowingOff*` |
| **Taqwa** | такво (rare in content) | таква | taqwa | taqvo | Brand: Taqwa Academy |
| **Akhlaq / Character** | **V:** ахлоқ / хулқ | характер / ахлоқ | character / ethics | **V:** axloq / xulq | UI vs encyclopedia subtitle split |

### 2.6 Five daily prayers — display names

| Prayer | tg (canonical) | ru (current) | en (current) | uz (current) | Policy gap |
|--------|----------------|--------------|--------------|--------------|------------|
| Fajr | **Бомдод** | **V:** Фаджр | Fajr | **Bomdod** | ru uses transliteration; tg/uz native |
| Dhuhr | **Пешин** | **V:** Зухр | Dhuhr | **Peshin** | same |
| Asr | **Аср** | Аср | Asr | Asr | OK |
| Maghrib | **Шом** | **V:** Магриб | Maghrib | **Shom** | tg/uz native vs ru/en transliteration |
| Isha | **Хуфтан** | **V:** Иша | Isha | **Xufton** | tg/uz native |

**Sources:**

- `assets/content/{locale}/home/home.json` — prayer card names
- `assets/content/{locale}/prayer_daily_overview/content.json` — full names in body
- `assets/content/{locale}/prayer_step_by_step/lessons/004_five_daily_prayers.json` — mixed (uz uses Fajr/Zuhr in some lessons)

---

## 3. Term inventory by file type

### 3.1 ARB (`lib/l10n/app_{tg,ru,en,uz}.arb`)

| Term domain | Key count (approx.) | tg canonical direction |
|-------------|---------------------|------------------------|
| Allah | 16–20 hits/locale | Аллоҳ |
| Sabr / patience | 35+ in tg | Literary tg (post-editorial 2026-07) |
| Hanafi | 1 (`hanafiPosition`) | Мавқеи мазҳаби ҳанафӣ (tg) |
| Prayer names | 0 in ARB | In JSON only |
| Messenger ﷺ | 0 in ARB | In JSON only |
| Witr | 0 in ARB | In JSON only |
| Akhlaq/character | Mixed `ахлоқ`/`хулқ` in tg | Needs single UI policy |

**Known leakage:** `app_tg.arb` → `sectionHubTitle: "Раздел"` (Russian in Tajik ARB).

### 3.2 `prayer_daily_overview/content.json` (embedded glossary)

Each locale has `terms_list` / terminology section defining:

- fard / farz
- wajib / vojib / воҷиб
- sunnah mu'akkadah
- sunnah ghayr mu'akkadah
- nafl
- witr (explicit Hanafi ruling in overview — **differs from course lesson 004**)

Paths: `assets/content/{tg,ru,en,uz}/prayer_daily_overview/content.json`

### 3.3 Prayer course lessons

Hanafi terminology in `fiqhHanafi` blocks and `mainText`:

- `assets/content/{locale}/prayer_step_by_step/lessons/*.json`
- `assets/content/{locale}/prayer_step_by_step/modules/*_summary.json`

**Known cross-file conflict:** Witr classification in `004_five_daily_prayers.json` vs overview.

### 3.4 Encyclopedia legacy (`assets/book/chapters/`)

- Single TG corpus; Arabic terms in Cyrillic Tajik
- Chapter `05-sabr.json` — legacy Sabr text (different from RU `development_topics/sabr.json`)

### 3.5 Development topic Sabr

- `assets/content/ru/development_topics/sabr.json` only
- Modern block structure; 131+ «сабр» references
- Linked to encyclopedia via `DevelopmentCatalog.patienceChapterId = '05-sabr'`

---

## 4. Divergence register (priority fixes for future)

| ID | Term / issue | Locales | Example paths | Recommended action |
|----|--------------|---------|---------------|-------------------|
| T-01 | Witr = wajib vs lesser obligation | all | `prayer_daily_overview/content.json` vs `lessons/004_five_daily_prayers.json` | Align Hanafi ruling text across resources |
| T-02 | Pillar of religion vs Islam | tg,ru,en,uz | `lessons/002_importance_of_prayer.json` | Pick one phrase per locale |
| T-03 | Prayer display names | ru vs tg/uz | `home/home.json` | Policy: native names vs transliteration |
| T-04 | ахлоқ vs хулқ | tg, uz | `app_tg.arb`, `encyclopedia_character/manifest.json` | UI glossary entry |
| T-05 | воҷиб vs вожиб | tg | overview vs module summary | Single Tajik spelling |
| T-06 | Allah orthography | all | ARB + content | Document per-locale rule (Аллоҳ/Аллах/Allah/Alloh) |
| T-07 | Messenger title | all | overview content | Already aligned per locale — **use as etalon** |
| T-08 | Sabr dual content | tg legacy + ru topic | `book/chapters/05-sabr.json` vs `development_topics/sabr.json` | Unify or clearly separate scopes |
| T-09 | Encyclopedia TG fallback | en,ru,uz | `LearningContentService` + `assets/book/chapters/` | Locale bodies or explicit policy |
| T-10 | Russian in tg ARB | tg | `app_tg.arb` `sectionHubTitle` | Replace with Тоҷикӣ equivalent |

---

## 5. Recommended canonical forms (proposed — not applied)

For future `TERMINOLOGY_GUIDE.md`:

### Tajik (tg) — etalon after 2026-07 editorial

| Term | Canonical |
|------|-----------|
| God | Аллоҳ |
| Messenger | Расули Худо ﷺ |
| Five prayers | Бомдод, Пешин, Аср, Шом, Хуфтан |
| Fard rak'ahs | ракатҳои фарз |
| Hanafi | мазҳаби ҳанафӣ |
| Character (UI) | Ахлоқ (areas) / хулқ (goals) — **needs single rule** |
| Notes | Ёддошт (not Заметка, not Сабт) |

### Russian (ru)

| Term | Canonical |
|------|-----------|
| God | Аллах |
| Messenger | Посланник Аллаха ﷺ |
| Prayer | намаз (салят in definitions) |
| Hanafi | ханафитский мазхаб |
| Fard rak'ahs | фард-ракааты |

### English (en)

| Term | Canonical |
|------|-----------|
| God | Allah |
| Messenger | Messenger of Allah ﷺ |
| Prayer | Salah (with prayer in beginner contexts) |
| Hanafi | Hanafi school |
| Fard | fard (obligatory rak'ahs) |

### Uzbek (uz)

| Term | Canonical |
|------|-----------|
| God | Alloh |
| Messenger | Rasululloh ﷺ |
| Five prayers | Bomdod, Peshin, Asr, Shom, Xufton |
| Hanafi | hanafiy mazhab |
| Fard | farz |

---

## 6. Search commands used (reproducibility)

```bash
# Allah variants
rg "Аллоҳ|Аллах|Allah|Alloh" assets/content lib/l10n

# Messenger
rg "Messenger of Allah|Посланник|Расули Худо|Rasululloh" assets/content

# Prayer names in home
rg '"name":' assets/content/*/home/home.json

# Witr
rg -i "witr|витр|Vitr" assets/content

# Hanafi
rg -i "hanafi|ҳанаф|ханаф|hanafiy" assets/content lib/l10n
```

---

## 7. Next step (out of scope for this audit)

1. Create `docs/TERMINOLOGY_GUIDE.md` from §5 recommendations.
2. Add `assets/terminology/glossary.json` with concept IDs → locale strings.
3. Add `test/terminology_consistency_test.dart` asserting canonical forms per locale.
4. Resolve T-01 (Witr) and T-03 (prayer names) before uz/ru/en unification pass.
