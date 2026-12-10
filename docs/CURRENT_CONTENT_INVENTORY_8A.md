# Current Content Inventory — Stage 8A

**Date:** 2026-07-14  
**Purpose:** Baseline for content work — no editorial changes in 8A.

## Summary

| Resource | Type | UI status | Bodies by locale | User-visible |
|----------|------|-----------|------------------|--------------|
| `encyclopedia_character` | book | available | Manifest 4×; bodies via `assets/book/chapters/` fallback | Full reading all locales |
| `prayer_step_by_step` | course | preparing | Manifest 4×; `lessons: []` | Preparing placeholder only |
| `develop_patience` (Sabr) | topic | catalog available | **ru JSON only** | RU: full topic; others: unavailable |
| `daily_prayers_overview` | — | **REMOVED** | — | Migration only |

---

## Encyclopedia (`encyclopedia_character`)

| Locale | Manifest | lessons.json | Chapter bodies |
|--------|----------|--------------|----------------|
| tg | `assets/content/tg/encyclopedia_character/manifest.json` | yes | `assets/book/chapters/*.json` (+ fallback path) |
| ru | `assets/content/ru/...` | yes | same fallback |
| en | `assets/content/en/...` | yes | same fallback |
| uz | `assets/content/uz/...` | yes | same fallback |

- **21 chapters** + intro/conclusion in book index.
- **Progress:** per chapter via `LearningProgressRepository` (legacy `read_*` + resource keys).
- **Notes:** SQLite `chapter_notes`; position ID = chapter id for legacy book.
- **Risk:** Non-TG locales may show TG chapter text until per-locale bodies migrated (documented in `CONTENT_MIGRATION_PLANS.md`).

---

## Sabr topic (`develop_patience`)

| Source | Path | Used when |
|--------|------|-----------|
| Canonical JSON | `assets/content/ru/development_topics/sabr.json` | `TopicStudyScreen` locale = ru |
| Encyclopedia chapter | `05-sabr` in book | Via «open chapter» link |
| ARB | UI strings only | All locales |
| Legacy orphan | `PatiencePathScreen` | **Not routed** |

**User sees:** Topic card in Topics → for ru: study UI; for en/uz/tg: unavailable message (not a crash).

---

## Prayer course (`prayer_step_by_step`)

| Field | Value |
|-------|-------|
| `publicationStatus` | `preparing` |
| Lessons | 0 in all locales |
| Groups | 5 modules, all `draft` / hidden |
| Progress | Reset on upgrade (7A migration) |
| UI | `CoursePreparingView` — no false progress % |

---

## Home content

Per-locale JSON: `assets/content/{locale}/home/home.json` — recommendations, continue learning cards.

---

## Content not to add in polish phase

- New courses, topics, or religious material
- Translations of Sabr topic (content phase)
- Prayer course lessons (content phase)

---

## Favorites / My notes hub

- `FavoritesScreen` replaced by `MyScreen`; not linked.
- Book notes visible on chapter screen; no global notes list in My tab yet (P3).
