# Content Resource Registry — Taqwa Academy

> **Status:** Documentation snapshot (Stage 5B) — read-only inventory  
> **Generated:** 2026-07-14  
> **Related:** [CONTENT_ARCHITECTURE_MAP.md](./CONTENT_ARCHITECTURE_MAP.md) · [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) · [DECISIONS_PENDING.md](./DECISIONS_PENDING.md)

Legend for **review status:** values taken from live JSON where present; `—` = not declared.

---

## Registry table

| resourceId | type | sourceLocale (approved / actual) | locales present | missing locales | schemaVersion | contentReview | religiousReview | translationReview | legacy deps | Dart registration | duplicate representations |
|------------|------|----------------------------------|-----------------|-----------------|---------------|---------------|-----------------|---------------------|-------------|-------------------|---------------------------|
| `encyclopedia_character` | book | **tg** (actual: tg bodies via fallback) | manifest: tg, ru, en, uz · bodies: **tg only** | ru, en, uz bodies | 1 | — | — | — | `assets/book/chapters/` **LEGACY** fallback | `LearningCatalog` | — |
| `prayer_step_by_step` | course | **ru** (master text; manifests localized) | tg, ru, en, uz | — | 3 | draft (manifest) | — | — | — | `LearningCatalog` | — |
| `daily_prayers_overview` | reference / overview | — | **REMOVED (7B)** | — | — | — | — | — | — | **REMOVED** | Was `DailyPrayersOverviewService`; content deleted |
| `develop_patience` / `sabr` | topic | **ru** (`sabr.json`) | **ru only** | tg, en, uz | — (no schemaVersion) | reviewed | **pending** | reviewed (ru) | — | `DevelopmentCatalog.topics` | ARB patience path + `05-sabr` chapter |
| `05-sabr` | bookChapter | **tg** | tg (via fallback) | ru, en, uz | — (legacy) | — | — | — | `assets/book/chapters/05-sabr.json` | `DevelopmentCatalog.patienceChapterId` | topic `sabr.json` + ARB body strings |
| `home` | home shell | mixed | tg, ru, en, uz | — | — | — | — | — | — | `HomeContentService` (hardcoded) | Prayer card names vs course/overview |
| `patience_path` | development UI | **tg** (ARB) | tg, ru, en, uz (ARB) | — | — | partial (tg edited) | — | partial | — | `DevelopmentStrings` + `DevelopmentCatalog` | Long text in ARB duplicates future topic JSON |
| `app_shell` | UI (ARB) | **tg** | tg, ru, en, uz | — | — | tg pass 2026-07 | — | — | — | `AppLocalizations` | — |

---

## Resource detail

### encyclopedia_character

| Field | Value |
|-------|-------|
| **resourceId** | `encyclopedia_character` |
| **type** | `book` |
| **sourceLocale** | tg (approved for chapter bodies); manifests exist in 4 locales |
| **Paths** | `assets/content/{tg,ru,en,uz}/encyclopedia_character/manifest.json` |
| **Bodies** | `assets/book/chapters/*.json` (22 chapters + intro + conclusion) — **no** `content/.../lessons/` yet |
| **schemaVersion** | 1 |
| **Review** | Not declared in manifest |
| **Legacy** | `content.fallbackItemsDirectory: "assets/book/chapters"` — **LEGACY** |
| **Dart** | `LearningCatalog.featuredResourceId` |
| **Loader** | `LearningContentService` |
| **Risk** | ru/en/uz users receive tg chapter text |
| **Migration** | [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §2 |

---

### prayer_step_by_step

| Field | Value |
|-------|-------|
| **resourceId** | `prayer_step_by_step` |
| **type** | `course` |
| **sourceLocale** | ru (approved master for new/edited lessons) |
| **Paths** | `assets/content/{tg,ru,en,uz}/prayer_step_by_step/` |
| **schemaVersion** | 3 |
| **contentReviewStatus** | `draft` (all locale manifests) |
| **fiqhSchool** | `hanafi` |
| **allowLocaleFallback** | `false` (declared; loader enforcement **PENDING_ARCHITECTURE**) |
| **Dart** | `LearningCatalog.prayerCourseResourceId` |
| **Tests** | `multilingual_content_consistency_test.dart`, `learning_course_test.dart` |
| **Known conflicts** | Witr, pillar phrase — **REQUIRES_RELIGIOUS_REVIEW** |

---

### daily_prayers_overview — REMOVED (Stage 7B, 2026-07-14)

| Field | Value |
|-------|-------|
| **Status** | **REMOVED** — content, routes, and UI entry points deleted |
| **Former resourceId** | `daily_prayers_overview` |
| **Former paths** | `assets/content/{locale}/prayer_daily_overview/` (deleted) |
| **Replacement** | None — future «О намазе» topic to be authored separately |
| **Migration** | `LearningProgressRepository.ensureDailyPrayersOverviewRemoved()` |

---

### daily_prayers_overview (archived reference)

### development topic — sabr (`develop_patience`)

| Field | Value |
|-------|-------|
| **resourceId** | `develop_patience` (goal/topic id) |
| **content file** | `sabr.json` |
| **type** | `topic` |
| **sourceLocale** | **ru** (approved canonical topic master) |
| **Paths** | `assets/content/ru/development_topics/sabr.json` only |
| **Missing locales** | tg, en, uz (folders exist in pubspec; no files) |
| **lessonId** | `develop_patience` |
| **schemaVersion** | not set (target: 1 per Topic Template v1) |
| **contentReviewStatus** | `reviewed` |
| **religiousReviewStatus** | `pending` |
| **translationStatus** | `reviewed` (ru only) |
| **sourceVerificationStatus** | `pending` |
| **Dart** | `DevelopmentCatalog.topics` → `contentFile: 'sabr'`, `encyclopediaChapterId: '05-sabr'` |
| **Tests** | `topic_study_test.dart` (RU smoke) |
| **Duplicates** | See `05-sabr`, `patience_path` below |
| **Migration** | [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §1 |

---

### legacy bookChapter — 05-sabr

| Field | Value |
|-------|-------|
| **chapterId** | `05-sabr` |
| **type** | `bookChapter` |
| **sourceLocale** | tg |
| **Path** | `assets/book/chapters/05-sabr.json` |
| **Served via** | Encyclopedia fallback (all locales) |
| **Review metadata** | none |
| **Dart** | `DevelopmentCatalog.patienceChapterId`, path step `patience_step_1` |
| **Role** | Author's book chapter — **not** auto-duplicated by topic |
| **Migration** | Copy to `content/tg/encyclopedia_character/lessons/05-sabr.json` in Plan 2 |

---

### home

| Field | Value |
|-------|-------|
| **resourceId** | `home` (implicit) |
| **type** | home shell |
| **Paths** | `assets/content/{tg,ru,en,uz}/home/home.json` |
| **sourceLocale** | per-card (mixed today) |
| **Dart** | `HomeContentService` |
| **Tests** | none |
| **Issues** | ru transliterated prayer names vs tg/uz native forms |

---

### patience_path (ARB UI)

| Field | Value |
|-------|-------|
| **resourceId** | `patience_path` (logical) |
| **type** | development UI flow |
| **sourceLocale** | **tg** (ARB editorial master) |
| **Storage** | `lib/l10n/app_{tg,ru,en,uz}.arb` — `patience*`, `practice*`, related keys |
| **Dart** | `DevelopmentStrings`, `DevelopmentCatalog` path for `goalDevelopPatience` |
| **Review** | tg literary pass 2026-07; no JSON metadata |
| **Future** | Long educational strings → topic JSON; ARB UI-only ([CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §1 Phase 3) |

---

## Duplicate representation map (Sabr)

```text
                    ┌─────────────────────┐
                    │  goalDevelopPatience │
                    └──────────┬──────────┘
           ┌───────────────────┼───────────────────┐
           ▼                   ▼                   ▼
   ┌───────────────┐  ┌──────────────┐  ┌────────────────┐
   │ patience_path │  │ topic sabr   │  │ bookChapter    │
   │ (ARB UI)      │  │ (RU JSON)    │  │ 05-sabr (TG)   │
   └───────────────┘  └──────────────┘  └────────────────┘
   tg UI master       ru content master  tg book legacy
```

**Approved rule:** three types coexist; topic links to chapter; no auto-sync ([DECISIONS_PENDING.md](./DECISIONS_PENDING.md) §7).

---

## Pubspec asset folders (reference)

Declared in `pubspec.yaml`: `encyclopedia_character`, `prayer_step_by_step`, `development_topics`, `home` per locale.

**Not declared:** `assets/standards/` (terminology.json) — **PENDING_ARCHITECTURE**.

---

*End of Content Resource Registry v1.0*
