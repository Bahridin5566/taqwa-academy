# Content Standards Audit — Taqwa Academy

> **Stage:** Pre-unification audit (read-only)  
> **Generated:** 2026-07-14  
> **Scope:** `lib/`, `assets/content/`, `lib/l10n/`, `docs/`, `tools/`, `test/`, `pubspec.yaml`  
> **No project files were modified** except creation of this report and companion docs.

Companion documents:

- [CONTENT_ARCHITECTURE_MAP.md](./CONTENT_ARCHITECTURE_MAP.md)
- [TERMINOLOGY_INVENTORY.md](./TERMINOLOGY_INVENTORY.md)

---

## 1. Executive summary

Taqwa Academy has **mature structural standards** for the prayer course (`prayer_step_by_step`, schema v3, 4-locale sync tests) and **emerging editorial quality** for Tajik UI (post–2026-07 literary pass). However, **no formal editorial handbook** exists. Standards are fragmented across architecture notes, prayer-course reports, Python generators, and implicit code conventions.

**Three content pipelines coexist:**

1. **Universal** — `LearningContentService` (book + course)
2. **Bespoke JSON** — home, daily prayers overview, development topics
3. **ARB-only** — patience path UI (~150 keys)

**Critical gaps:**

- Encyclopedia bodies are **Tajik-only** (`assets/book/chapters/`) while manifests exist in 4 locales
- Development topic **Sabr** exists only in **Russian** JSON; patience UI is in ARB
- **Witr** and **pillar-of-Islam** phrasing differ between overview and course
- **No terminology JSON**, no JSON Schema validators at runtime
- `ARCHITECTURE_PLAN.md` claims Tajik content fallback; prayer course and home use **strict locale**

**Tajik (tg)** is the de facto UI etalon after recent editorial work. **Russian (ru)** is the prayer-course content master. These two roles are **not documented** in a single guide.

---

## 2. Architecture map (summary)

See [CONTENT_ARCHITECTURE_MAP.md](./CONTENT_ARCHITECTURE_MAP.md) for full diagrams.

```text
UI (ARB) ──────────────► AppLocalizations ──► Screens
Home (home.json) ──────► HomeContentService
Overview (3 JSON) ─────► DailyPrayersOverviewService
Course/Book (manifest) ► LearningContentService ──► LearningContentBlockView
Dev topic (1 JSON) ────► DevelopmentTopicService
Patience path ─────────► DevelopmentStrings ──► ARB
Legacy chapters ───────► assets/book/chapters/ (TG fallback)
```

---

## 3. What is already standardized (GREEN areas)

| Area | Evidence |
|------|----------|
| Prayer course block types | `tools/generate_module_*.py`: lessonObjective, mainText, quranEvidence, hadithEvidence, fiqhHanafi, practice, commonMistake, remember, reviewQuestions |
| Prayer course 4-locale sync | `test/multilingual_content_consistency_test.dart`: IDs, block IDs, review questions, script isolation |
| Hanafi tagging | `fiqhSchool: "hanafi"` in manifests and lesson metadata |
| Review metadata fields | `authoringStatus`, `contentReviewStatus`, `translationStatus`, `religiousReviewStatus` in course/topic JSON |
| Universal learning models | `LearningResource`, `LearningLesson`, `LearningContent`, `LearningProgress` |
| Single course loader | `LearningContentService` for book + course |
| Single block renderer | `LearningContentBlockView` (legacy + modern types) |
| ARB key parity | 505 keys × 4 locales (verified 2026-07-14) |
| Tajik prayer names (overview) | Test: `Бомдод/Пешин/Аср/Шом/Хуфтан` in `daily_prayers_overview_test.dart` |
| Messenger ﷺ (overview, 4 locales) | Aligned per locale in `prayer_daily_overview/content.json` (see TERMINOLOGY_INVENTORY) |
| Strict locale (course) | `learning_course_test.dart`: `fr` → unavailable |
| Default app locale | `LocaleService.defaultLocale = tg` |

---

## 4. What is partially standardized (YELLOW areas)

| Area | What exists | Gap |
|------|-------------|-----|
| Editorial style | `PRAYER_COURSE_EDITORIAL_REPORT.md`; tg editor workflow | No `EDITORIAL_GUIDE.md`; no rules for tone, buttons, errors, empty states |
| Topic template | `development_topics/sabr.json` (RU) mirrors course blocks | Only 1 topic; tg/en/uz missing; no manifest |
| Book template | `encyclopedia_character/manifest.json` schema v1 | Bodies not in `content/`; legacy block types; TG-only text |
| Overview template | `content.json` + `quiz.json` | Custom schema; `resourceId` not `id`; not in sync tests |
| Home template | `home.json` | No schema; `verifiedReference` ignored; prayer names differ ru vs tg |
| Patience / Sabr | ARB patience path (4 locales); RU topic JSON | Split across ARB + JSON + legacy chapter; not one template |
| Terminology | Embedded `terms_list` in overview | No central glossary; Witr conflict with course |
| Translation rules | RU master for course (report); tg master for UI (practice) | Undocumented dual-master policy |
| Metadata statuses | Fields exist in JSON | Not enforced; `reviewed` vs `draft` mixed across resources |
| schemaVersion | v1 (book, overview), v3 (course) | Not validated at runtime |
| Tests | 38 tests, strong on course | No terminology, home sync, encyclopedia language, overview structure tests |

---

## 5. What is not standardized (RED areas)

| Area | Issue |
|------|-------|
| Formal style guides | `EDITORIAL_GUIDE.md`, `ISLAMIC_CONTENT_STYLE_GUIDE.md`, `TERMINOLOGY_GUIDE.md`, `CONTRIBUTING.md` — **missing** |
| JSON Schema / validators | No `.schema.json`; no CI schema validation |
| Encyclopedia localization | en/ru/uz users read **Tajik** chapter bodies via fallback |
| `allowLocaleFallback` | Declared but **not implemented** in loader |
| Book legacy files | `assets/book/meta.json`, `index.json` — dead code |
| Duplicate manifest data | `groups` + `modules` duplicated in course manifest |
| Content in Dart | Minimal but present: language labels in `settings_screen.dart` |
| ARB ↔ JSON duplication | Prayer names, Sabr content, five-daily titles split across layers |
| Hardcoded catalog IDs | `LearningCatalog`, `DevelopmentCatalog` require Dart edits for new resources |
| PDF import standard | No schema for PDF → structured chapters |
| Religious review workflow | Status fields exist; no gate in app or CI |

---

## 6. Editorial style audit

### 6.1 Formal documents searched

| Document | Path | Status |
|----------|------|--------|
| EDITORIAL_GUIDE.md | — | **Not found** |
| ISLAMIC_CONTENT_STYLE_GUIDE.md | — | **Not found** |
| TERMINOLOGY_GUIDE.md | — | **Not found** |
| CONTRIBUTING.md | — | **Not found** |
| ARCHITECTURE_PLAN.md | `docs/ARCHITECTURE_PLAN.md` | Architecture only; one fallback note (outdated vs strict loaders) |
| PRAYER_COURSE_EDITORIAL_REPORT.md | `docs/PRAYER_COURSE_EDITORIAL_REPORT.md` | Module 1 editorial notes; RU etalon |
| PRAYER_COURSE_MODULE_2_REPORT.md | `docs/PRAYER_COURSE_MODULE_2_REPORT.md` | Module 2 review |

### 6.2 Style dimensions — status by language

| Rule dimension | tg | ru | en | uz |
|----------------|----|----|----|-----|
| Headline length | Implied (UI cards) | RU word-count in generator | — | — |
| Paragraph length | — | 600–900 words (module 1 RU) | — | — |
| Tone / register | **Literary pass done** (shell + patience ARB) | Scholarly-neutral | Plain instructional | Latin scholarly |
| User address (шумо/you) | Consistent in edited ARB | Mixed | you | siz |
| Imperative buttons | Partial (`Сабт кунед`, `Иҷро шуд`) | Mixed | Mixed | Mixed |
| Error / empty states | Partially edited tg | Machine-translated feel | OK | OK |
| Qur'an citation format | `(Саҳеҳи Бухорӣ…)` in overview | `(Сахих аль-Бухари…)` | `(Sahih al-Bukhari…)` | `(Sahih al-Buxoriy…)` |
| Hadith citation | Same blocks as Qur'an evidence | — | — | — |
| Scholar names | Not standardized | — | — | — |
| ﷺ symbol | Used in overview content | Used | Used | Used |
| Capitalization | tg: sentence case | ru: standard | en: title case in UI | uz: mixed |
| Quotes | «» in tg overview | «» in ru | " in en | ' in uz |
| Numbers / dates | `{count}`, `{date}` in ARB | — | — | — |
| Time units | дақиқа / minutes | минут | minutes | daqiqa |

### 6.3 Contradictions — examples (≥5 per language)

#### Tajik (tg)

1. `lib/l10n/app_tg.arb` — `sectionHubTitle: "Раздел"` (Russian leakage)
2. `app_tg.arb` — `ахлоқ` vs `хулқ` in section/goal strings
3. `assets/content/tg/prayer_step_by_step/lessons/002_importance_of_prayer.json` — «рукни дин» vs «рукни Ислом» in same lesson
4. `assets/content/tg/prayer_daily_overview/content.json` (Witr = воҷиб) vs `lessons/004_five_daily_prayers.json` (вуҷуби камтар)
5. `assets/content/tg/encyclopedia_character/manifest.json` — «характери исломӣ» vs UI «Ахлоқ»
6. `assets/content/tg/home/home.json` — native names (Бомдод) vs `app_tg.arb` unused `fiveDailyPrayersTitle`

#### Russian (ru)

1. `lessons/002_importance_of_prayer.json` — столп религии vs столп Ислама
2. Overview Witr = ваджиб vs lesson 004 «меньшей обязанностью»
3. `modules/introduction_to_prayer_summary.json` — «мазхабу ханифи» vs overview «ханафитского мазхаба»
4. `home/home.json` — Фаджр/Зухр transliteration vs native policy in tg/uz
5. `prayer_daily_overview` (`reviewed`) vs `prayer_step_by_step/manifest.json` (`draft`)

#### English (en)

1. `lessons/002_importance_of_prayer.json` — pillar of religion vs pillar of Islam
2. Overview Witr = wajib vs lesson 004 «lesser obligation»
3. `prayer_daily_overview` — Salah vs «prayers» in same resource
4. `encyclopedia_character/manifest.json` — «Islamic Character» vs ARB «character»
5. Patience ARB — «sabr» transliteration vs translated virtue names in goals

#### Uzbek (uz)

1. `lessons/002_importance_of_prayer.json` — din ustuni vs Islom ustuni
2. `home/home.json` Bomdod vs `lessons/004` / `015` using Fajr
3. `modules/introduction_to_prayer_summary.json` — sunna vs overview sunnat
4. Overview explicit Vitr hukmi vs abbreviated lesson 004
5. `app_uz.arb` — axloq vs xulq in section strings

### 6.4 Rules to formalize officially

1. **EDITORIAL_GUIDE.md** — tone, length, buttons, errors, empty states, notes terminology (Ёддошт)
2. **ISLAMIC_CONTENT_STYLE_GUIDE.md** — Qur'an/hadith citation, ﷺ, scholar names, Hanafi disclaimers
3. **TERMINOLOGY_GUIDE.md** — per-locale canonical forms (see TERMINOLOGY_INVENTORY §5)
4. **CONTRIBUTING.md** — master language per resource type; review statuses; 4-locale checklist
5. **Prayer naming policy** — native (tg/uz) vs transliteration (ru) vs English (en)
6. **Dual-master policy** — tg = UI etalon; ru = course content etalon (document explicitly)

---

## 7. Topic structure audit

### 7.1 Topic-like materials found

| Material | Path | Loader |
|----------|------|--------|
| Development topic Sabr | `assets/content/ru/development_topics/sabr.json` | `DevelopmentTopicService` |
| Patience path UI | `lib/l10n/app_*.arb` (patience*, practice*) | `DevelopmentStrings` |
| Legacy encyclopedia ch. 5 | `assets/book/chapters/05-sabr.json` | Fallback via encyclopedia |
| Prayer overview | `prayer_daily_overview/content.json` | Not a «topic» but worship educational page |

### 7.2 Standard topic fields — comparison

| Field | sabr.json (RU) | patience ARB | 05-sabr.json (legacy) |
|-------|----------------|--------------|----------------------|
| manifest | ✗ | ✗ | ✗ |
| title / subtitle | ✓ | partial (titles in ARB) | title only |
| introduction | ✓ block | ✓ `patienceWhatIsSabrBody` | paragraph blocks |
| sections | ✓ blocks | ✓ life examples, mistakes | section blocks |
| Quran evidence | ✓ | ✗ in ARB path | quote blocks |
| Hadith evidence | ✓ | ✗ | ✗ |
| examples | ✓ | ✓ `patienceLifeEx*` | ✓ |
| common mistakes | ✓ | ✓ `patienceMistake*` | ✗ |
| summary | ✓ | ✓ path completion | remember |
| quiz | ✓ reviewQuestions | ✓ final questions in ARB | questions (legacy format) |
| sources | ✓ | ✗ | ✗ |
| related materials | catalog link | ✓ `relatedChapter*` | ✗ |
| progress | TopicStudyRepository | DevelopmentPathRepository | LearningProgress (encyclopedia) |
| metadata / review | ✓ | ✗ | ✗ |
| schemaVersion | ✗ | ✗ | ✗ |

### 7.3 Topic table

| Material | File | Type | Structure | Standard? | Deviations |
|----------|------|------|-----------|-------------|------------|
| Sabr topic | `ru/development_topics/sabr.json` | development topic | Course-like blocks + metadata | **Partial** | RU only; no manifest; hardcoded in `DevelopmentCatalog` |
| Patience path | `lib/l10n/app_*.arb` | UI topic | ARB-driven screens | **Partial** | Not JSON; no sources block; no religious review metadata |
| Encyclopedia Sabr | `assets/book/chapters/05-sabr.json` | legacy chapter | Old block types | **No** | TG only; no metadata; loaded only via fallback |
| Prayer overview | `prayer_daily_overview/content.json` | worship page | Custom prayers[] schema | **Partial** | Different from topic template; has quiz file |

### 7.4 Sabr as «etalon»

**Current state:** Sabr is **not** a single etalon. Three representations coexist:

1. **Patience path (ARB)** — most complete **UI** flow; tg literary standard applied
2. **RU development topic** — most complete **JSON** educational article
3. **TG legacy chapter** — original encyclopedia text

**Recommendation:** Declare **patience ARB (tg)** as UI etalon and **sabr.json structure** as JSON etalon; migrate legacy `05-sabr.json` into `content/{locale}/encyclopedia_character/lessons/05-sabr.json`.

### 7.5 New topic without Dart changes?

**No.** Adding a topic requires:

- Entry in `DevelopmentCatalog.topics`
- Optional `DevelopmentStrings` mappings
- New route if different from existing screens

---

## 8. Book structure audit

### 8.1 Books found

| Book | Path | Type |
|------|------|------|
| Encyclopedia of Islamic Character | `assets/content/{locale}/encyclopedia_character/` | `book` in manifest |
| Legacy book assets | `assets/book/chapters/*.json` | Pre-architecture |

### 8.2 Book standard fields

| Field | encyclopedia manifest | Legacy chapters |
|-------|----------------------|-----------------|
| schemaVersion | 1 | ✗ |
| id, type, section, status | ✓ | ✗ |
| title, subtitle, language | ✓ (4 locales) | ✗ |
| cover | ✓ | ✗ |
| groups / parts | ✓ (5 parts) | in meta.json (unused) |
| content.indexFile | lessons.json | ✗ |
| content.itemsDirectory | `lessons` (empty) | ✗ |
| content.fallbackItemsDirectory | `assets/book/chapters` | N/A |
| author / publisher / year | ✗ | ✗ |
| relatedResourceIds | `[]` | ✗ |
| review metadata | ✗ | ✗ |
| notes / bookmarks | via `LearningNote` | ✓ |
| TOC | lessons.json | index.json (unused) |

### 8.3 Book table

| Material | File | Type | Structure | Standard? | Deviations |
|----------|------|------|-----------|-------------|------------|
| Encyclopedia | `{locale}/encyclopedia_character/manifest.json` | book manifest | schema v1 | **Partial** | No per-locale bodies |
| Encyclopedia index | `{locale}/encyclopedia_character/lessons.json` | index | 23 lessons | **Yes** (4 locales) | No contentPath |
| Legacy chapter | `assets/book/chapters/05-sabr.json` | chapter body | id, blocks[] | **No** | Legacy block types; TG only |
| Dead meta | `assets/book/meta.json`, `index.json` | — | — | **No** | Not loaded |

### 8.4 Key findings

- **Not a universal book-resource yet** — requires TG fallback for all locales
- **Legacy fallback active** — `LearningContentService` line 116 area
- **New book without Dart?** — Partially: add manifest + index + lesson files to `assets/content/` and register in `LearningCatalog` (Dart edit required for catalog)
- **PDF import** — No standard; `docs/taharat i namaz.pdf` exists but no pipeline
- **4-locale body check** — **Not tested**; en/ru/uz likely show Tajik text
- **Special code:** legacy progress migration, note position ID, chapter fallback

---

## 9. Course structure audit

### 9.1 Courses found

| Course | Path | Status |
|--------|------|--------|
| Prayer step by step | `assets/content/{locale}/prayer_step_by_step/` | Modules 1–2 published (15 lessons + 2 summaries) |

### 9.2 Course standard (schema v3)

| Field | Present | Notes |
|-------|---------|-------|
| schemaVersion | 3 | Test-validated |
| levels + groups + modules | ✓ | **Duplicate** groups/modules |
| lessons.json index | ✓ | 17 entries |
| lesson contentPath | ✓ | Numbered filenames |
| moduleSummary | ✓ | Excluded from progress |
| metadata per lesson | ✓ | review statuses |
| sources per lesson | ✓ | |
| fiqhHanafi blocks | ✓ | |
| estimatedMinutes | ✓ | 150 in manifest |
| allowLocaleFallback | false | **Unused in code** |
| translationStatus | in metadata | Not enforced |

### 9.3 Course table (representative)

| Material | File | Type | Structure | Standard? | Deviations |
|----------|------|------|-----------|-------------|------------|
| Course manifest | `prayer_step_by_step/manifest.json` | course | schema v3 | **Yes** | Duplicate modules; 75+ lessons still draft/hidden |
| Lesson | `lessons/001_what_is_prayer.json` | lesson | blocks + metadata | **Yes** | — |
| Module summary | `modules/introduction_to_prayer_summary.json` | summary | checklist + review | **Yes** | — |
| Witr lesson | `lessons/004_five_daily_prayers.json` | lesson | **Conflict** with overview | **Partial** | Terminology divergence |

### 9.4 New course without Dart?

**Partially.** Need:

1. `assets/content/{locale}/{course_id}/` files
2. `LearningCatalog.register(...)` in Dart
3. Optional `pubspec.yaml` asset paths (explicit list today)

### 9.5 Old format usage

- Legacy block types only in `assets/book/chapters/` (encyclopedia fallback)
- Course uses modern block types exclusively

---

## 10. Terminology audit (summary)

Full inventory: [TERMINOLOGY_INVENTORY.md](./TERMINOLOGY_INVENTORY.md)

| Finding | Severity |
|---------|----------|
| No centralized glossary | HIGH |
| Witr wajib vs lesser obligation | HIGH |
| Prayer names: ru transliteration vs tg/uz native | MEDIUM |
| ахлоқ / хулқ / character split | MEDIUM |
| Allah: Аллоҳ / Аллах / Allah / Alloh (per-locale OK but undocumented) | LOW if documented |
| Messenger forms aligned in overview | GREEN |

---

## 11. Translation audit (4 languages)

### 11.1 Master language policy (actual, not documented)

| Resource | Effective master | Evidence |
|----------|------------------|----------|
| Prayer course modules 1–2 | **Russian** | `PRAYER_COURSE_EDITORIAL_REPORT.md`; RU word-count validation |
| App UI (ARB) | **Tajik** (etalon after edit) | Editor workflow; default locale tg |
| prayer_daily_overview | Parallel edit (4 locales) | No single master declared |
| home.json | Parallel | No sync test |
| Encyclopedia bodies | **Tajik** (only language) | Fallback directory |
| development_topics/sabr | **Russian only** | Only `ru/sabr.json` exists |

### 11.2 Fallback behavior

| Layer | Fallback? |
|-------|-----------|
| ARB app strings | No cross-locale fallback |
| Material widgets (tg/uz) | → Russian |
| LearningContentService | Only `fallbackItemsDirectory` (missing file → TG chapters) |
| prayer_step_by_step | Strict per locale |
| home, overview, dev topics | Strict — error/unavailable |

**ARCHITECTURE_PLAN.md line 57** says content falls back to Tajik — **partially true** (encyclopedia only).

### 11.3 ID / block sync

| Resource | ID sync tested? | Block order tested? |
|----------|-----------------|---------------------|
| prayer_step_by_step | ✓ | ✓ (vs RU baseline) |
| prayer_daily_overview | ✗ | ✗ |
| home.json | ✗ | ✗ |
| encyclopedia index | ✗ | ✗ |
| ARB patience keys | ✗ (parity only in multilingual test for 26 keys) | — |

### 11.4 Placeholders & plurals

- ARB: `{count}`, `{percent}`, `{date}`, plural `moduleCount` — no automated validation
- Uzbek apostrophe: `O'zbekcha` in settings — no lint
- Tajik letters ӣ/ӯ/ҳ/қ — no lint (manual editor pass)

### 11.5 Review statuses in content

Fields present: `authoringStatus`, `contentReviewStatus`, `translationStatus`, `religiousReviewStatus`

**Not enforced** in app UI or CI gates (except draft modules hidden via `visibility: hidden`).

### 11.6 Text in Dart (not ARB/JSON)

| Location | Content |
|----------|---------|
| `settings_screen.dart` | Language display names: Тоҷикӣ, Русский, English, O'zbekcha |
| `DevelopmentStrings` | ID → ARB mapping only (no hardcoded user prose) |
| `DevelopmentCatalog` | Goal/topic IDs (not user-visible sentences) |

---

## 12. Test audit

### 12.1 Existing tests (7 files, 38 tests)

| Test file | What it checks | What it does NOT check |
|-----------|----------------|------------------------|
| `multilingual_content_consistency_test.dart` | Course modules 1–2: manifest, lesson IDs, block IDs, review Q parity, script rules, 26 ARB keys | Overview, home, terminology, encyclopedia language |
| `learning_course_test.dart` | Strict locale, progress migration, locale reload, catalog filters | Terminology, book fallback language |
| `daily_prayers_overview_test.dart` | Loads 4 locales; TG prayer names; anti-таяг | Messenger, Allah, Witr, cross-locale structure |
| `topic_study_test.dart` | Sabr RU loads; EN unavailable | tg/en/uz topic files |
| `development_test.dart` | Catalog goals, paths, persistence | Localization |
| `learning_models_test.dart` | Model fields | Content |
| `widget_test.dart` | Note JSON roundtrip | — |

### 12.2 Recommended future tests (not implemented)

1. `terminology_consistency_test.dart` — canonical terms per locale
2. `home_json_sync_test.dart` — prayer IDs, quote structure across 4 locales
3. `prayer_overview_sync_test.dart` — extend multilingual test pattern
4. `encyclopedia_locale_policy_test.dart` — fail or warn if body language ≠ UI locale
5. `arb_patience_parity_test.dart` — all patience* keys non-empty, 4-locale sync
6. `development_strings_coverage_test.dart` — every catalog ID maps to ARB
7. `json_schema_validation_test.dart` — validate manifests against schema
8. `review_status_gate_test.dart` — draft content not visible in production builds

---

## 13. Legacy & technical debt

| Item | Path / code | Impact |
|------|-------------|--------|
| Legacy book chapters | `assets/book/chapters/` | TG bodies for all encyclopedia locales |
| Dead book index/meta | `assets/book/index.json`, `meta.json` | Confusion |
| Legacy progress prefs | `LearningProgressRepository` | Migration complexity |
| Unused ARB keys | ~115 keys (per `tools/extract_arb_usage.py`) | Editor noise |
| `fiveDailyPrayersTitle` in ARB | unused; title from manifest | Duplication |
| `allowLocaleFallback` | model field unused | False sense of safety |
| Duplicate `modules` in manifest | `prayer_step_by_step/manifest.json` | Maintenance |
| `sectionHubTitle` Russian in tg ARB | `app_tg.arb` | UI leakage |
| ARCHITECTURE_PLAN fallback claim | docs vs code | Documentation drift |
| Python editor scripts | `tools/apply_tg_*.py` | Non-repeatable without CONTRIBUTING doc |
| NDK version warning | android build | Non-blocking |

---

## 14. GREEN / YELLOW / RED classification

| # | Area | Rating | Rationale |
|---|------|--------|-----------|
| 1 | Editorial style | **YELLOW** | tg pass done; no formal guide; 4-locale inconsistency |
| 2 | Topic template | **RED** | 3 Sabr representations; 1 locale; no schema |
| 3 | Book template | **YELLOW** | Manifest OK; bodies legacy TG-only |
| 4 | Course template | **GREEN** | schema v3 + tests; minor Witr terminology drift |
| 5 | Terminology dictionary | **RED** | No central glossary; known conflicts |
| 6 | 4-language translation | **YELLOW** | Course synced; overview/home/encyclopedia not |
| 7 | Automated checks | **YELLOW** | Strong course tests; gaps elsewhere |
| 8 | Content/code separation | **YELLOW** | Mostly separated; catalog IDs + ARB/JSON overlap |

---

## 15. Risks

| Risk | Likelihood | Impact |
|------|------------|--------|
| en/ru/uz users read Tajik encyclopedia | **Certain** | High — trust / comprehension |
| Witr misclassification confuses learners | High | High — religious accuracy |
| uz/ru/en UI pass diverges from tg etalon | High | Medium — brand inconsistency |
| New content added without sync tests | Medium | High — structural drift |
| Religious review status ignored | Medium | High — unreviewed draft shown |
| ARB/JSON duplicate strings drift | Medium | Medium — maintenance cost |
| Hardcoded catalog blocks scaling | Medium | Medium — slows content velocity |

---

## 16. Recommended fix order (next phases — not executed)

1. **Create formal guides** — `EDITORIAL_GUIDE.md`, `TERMINOLOGY_GUIDE.md`, `ISLAMIC_CONTENT_STYLE_GUIDE.md`, `CONTRIBUTING.md`
2. **Resolve T-01 Witr** and **T-02 pillar phrasing** across overview + course (4 locales)
3. **Unify prayer display names** — document policy; fix `ru/home.json` if needed
4. **Propagate tg ARB etalon** → uz → ru → en (user's planned phase)
5. **Sync `home.json`** + `prayer_daily_overview` with tests
6. **Migrate encyclopedia bodies** from `assets/book/chapters/` to `content/{locale}/encyclopedia_character/lessons/`
7. **Fill `development_topics/sabr.json`** for tg/en/uz (or remove RU-only path)
8. **Add terminology + overview sync tests**
9. **Implement or remove `allowLocaleFallback`**
10. **JSON Schema + CI validation** for manifests

---

## 17. Files likely to change in next phase (reference only)

### Documentation (new)

- `docs/EDITORIAL_GUIDE.md`
- `docs/TERMINOLOGY_GUIDE.md`
- `docs/ISLAMIC_CONTENT_STYLE_GUIDE.md`
- `docs/CONTRIBUTING.md`

### Localization

- `lib/l10n/app_uz.arb`
- `lib/l10n/app_ru.arb`
- `lib/l10n/app_en.arb`
- `assets/content/*/home/home.json`

### Content alignment

- `assets/content/*/prayer_daily_overview/content.json`
- `assets/content/*/prayer_step_by_step/lessons/002_*.json`
- `assets/content/*/prayer_step_by_step/lessons/004_*.json`

### Encyclopedia migration (large)

- `assets/content/{tg,ru,en,uz}/encyclopedia_character/lessons/*.json` (new)
- `assets/book/chapters/` (deprecate after migration)

### Development topics

- `assets/content/tg/development_topics/sabr.json` (new)
- `assets/content/en/development_topics/sabr.json` (new)
- `assets/content/uz/development_topics/sabr.json` (new)

### Tests (new)

- `test/terminology_consistency_test.dart`
- `test/home_json_sync_test.dart`
- `test/prayer_overview_sync_test.dart`

### Code (if architecture fixes approved)

- `lib/core/catalog/learning_catalog.dart`
- `lib/features/learning/data/learning_content_service.dart`
- `lib/features/development/data/development_catalog.dart`

---

## Appendix A — `flutter analyze` / `flutter test`

Executed after report generation (no code changes):

| Command | Result |
|---------|--------|
| `flutter analyze` | **No issues found** (37.0s) |
| `flutter test` | **38/38 passed** |

---

## Appendix B — Document index

| Document | Purpose |
|----------|---------|
| `CONTENT_STANDARDS_AUDIT.md` | This report |
| `CONTENT_ARCHITECTURE_MAP.md` | Resource types, loaders, data flow |
| `TERMINOLOGY_INVENTORY.md` | Term variants and divergence register |
