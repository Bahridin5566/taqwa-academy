# Content Contributing Guide — Taqwa Academy

> **Status:** Normative (Stage 5B)  
> **Version:** 1.0  
> **Related:** [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) · [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) · [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md) · [CONTENT_ARCHITECTURE_MAP.md](./CONTENT_ARCHITECTURE_MAP.md) · [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) · [CONTENT_RESOURCE_REGISTRY.md](./CONTENT_RESOURCE_REGISTRY.md) · [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) · [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md)

Practical instructions for adding and reviewing content.  
**Stage 5B:** standards locked; no mass changes to existing JSON/ARB.

---

## Master language policy (APPROVED)

| Layer | sourceLocale | Rule |
|-------|--------------|------|
| UI (ARB) | **tg** | Source editorial version; each locale edited independently |
| New educational content | **ru** | Working master text |
| All locales | — | **Literal translation forbidden** |
| Future metadata | `sourceLocale` per resource | **PENDING_ARCHITECTURE** in existing JSON |

---

## Mandatory workflow

| Step | Action | Owner | Output |
|------|--------|-------|--------|
| 1 | Prepare **master text** | Author | tg (UI) or ru (educational) per policy above |
| 2 | **Editorial** review | Content editor | Style per [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) |
| 3 | **Source** verification | Editor + researcher | `sources[]` populated; `sourceVerificationStatus` set |
| 4 | **Religious** review | Scholar | `religiousReviewStatus: approved` for fiqh/revelation |
| 5 | **Translation** | Per-locale translators | Natural language — not literal |
| 6 | **Independent language edit** | Native editor per locale | `translationStatus: reviewed` each locale |
| 7 | **ID & structure** check | Author | IDs synced across tg/ru/en/uz |
| 8 | **Automated tests** | Developer | `flutter test` green |
| 9 | **Manual UI** check | QA / editor | Emulator, all 4 locales |
| 10 | **Publication** | Lead | Only non-pending approved material |

---

## Prohibited practices

| Prohibited | Reason |
|------------|--------|
| Machine translation without human editor | Quality / religious risk |
| Mixing languages in one string | User trust |
| Lesson body text inside Dart | Architecture |
| New arbitrary `block.type` values | Renderer coupling |
| New template shape without architecture decision | Schema drift |
| Publishing `religiousReviewStatus: pending` as user-facing final | Religious accuracy |
| Mass find-replace without approved terminology | Unreviewed changes |
| Skipping 4-locale ID sync | Test failures / broken UX |
| Cross-language fallback for published content | **APPROVED** ban — show locale unavailable |
| Relying on `fallbackItemsDirectory` for new books | **LEGACY** encyclopedia only |

---

## A. How to add a new topic

**Current mechanism:** `DevelopmentTopicService` + `DevelopmentCatalog` (Dart registration required today).

1. Choose **Concept ID** and terms from [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md).
2. Author in **ru** (master); add `sourceLocale: "ru"` when field available.
3. Create `assets/content/{locale}/development_topics/{topic_id}.json` per locale after independent edit.
4. Follow **Topic Template v1** below.
5. Register in `DevelopmentCatalog` (temporary — catalog decoupling is a future architecture task).
6. Add tests per [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md) when implemented; full topics **require** tests (APPROVED).
7. Run workflow steps 1–10.

**Canonical topic:** `sabr` — see [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §1.  
**Topic vs bookChapter:** separate types — topic may link to `05-sabr`, not duplicate (APPROVED).

---

## B. How to add a new book

**Loader:** `LearningContentService` · type `book`.

1. Create `assets/content/{locale}/{book_id}/manifest.json` per locale.
2. Add `lessons.json` index + `lessons/*.json` chapter files.
3. Set `schemaVersion: 1` (book).
4. **No** `fallbackItemsDirectory` on new books (encyclopedia fallback = **LEGACY**).
5. Register in `LearningCatalog`.
6. Migration plan: [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §2.

---

## C. How to add a new course

**Loader:** `LearningContentService` · type `course`.

1. Create `assets/content/{locale}/{course_id}/manifest.json` with `schemaVersion: 3`.
2. Add `lessons/{lesson_id}.json` and optional `modules/*_summary.json`.
3. Set `fiqhSchool: "hanafi"` when course contains fiqh.
4. Keep **lesson IDs identical** across all four locales.
5. Register in `LearningCatalog`.
6. Extend `test/multilingual_content_consistency_test.dart` if new invariants apply.

**Reference:** `assets/content/tg/prayer_step_by_step/manifest.json`.

---

## D. How to add a translation

1. Copy structure from **ru** master (educational) or **tg** master (UI) exactly — IDs, block IDs, quiz IDs.
2. Translate `text`, `title`, `subtitle` only.
3. Apply [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) and [terminology.json](../assets/standards/terminology.json).
4. **tg user notes:** use `Қайд` / `Қайдҳо` (`user_note` concept) — not `Ёддошт` / `Заметка` for note UI.
4. Set `"language": "{locale}"` in manifest.
5. Update `translationStatus` in metadata.
6. Run `flutter test test/multilingual_content_consistency_test.dart`.

**Master language:** APPROVED — see top of this document.

---

## E. How to update existing material

1. Bump `metadata.version` or `lastUpdated`.
2. If fiqh/revelation changes → reset `religiousReviewStatus` to `pending`.
3. Apply change to **all locales** or file explicit locale exception in PR description.
4. Never change lesson/block IDs without migration plan and test updates.
5. Log substantive religious changes for scholar re-review.

---

## F. Editorial review

Checklist: [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) §19.

Set `contentReviewStatus: reviewed` when complete.

---

## G. Religious review

Checklist: [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md) §16.

Scholar sets `religiousReviewStatus: approved` only after sign-off.  
Until then, content may ship as `draft` / `pending` but **must not** be marketed as scholar-approved.

---

## H. Language review

Per locale, native editor confirms:

- Natural phrasing (not calque from master)
- Terminology table compliance
- Script purity (no Cyrillic in en/uz; no Latin leakage in tg/ru bodies)
- UI length fits mobile layout

Set `translationStatus: reviewed` per locale file.

---

## I. Four-locale sync check

| Check | Tool |
|-------|------|
| Course lesson IDs | `multilingual_content_consistency_test.dart` |
| Block IDs | Same test |
| Quiz question IDs | Same test + overview tests |
| ARB key parity | Manual / future test |
| Terminology | [terminology.json](../assets/standards/terminology.json) + future test |
| Home prayer names | Cross-check `home.json` vs overview |

**Test policy (APPROVED):** full topics required; reference articles optional unless `metadata.testsRequired: true`. Spec: [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md).

---

## J. How to run tests

```bash
cd "c:\Taqwa Academy"
flutter analyze
flutter test
```

Targeted:

```bash
flutter test test/multilingual_content_consistency_test.dart
flutter test test/learning_course_test.dart
flutter test test/daily_prayers_overview_test.dart
flutter test test/topic_study_test.dart
```

All tests must pass before publication. Future tests listed in [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md) — **not implemented** in Stage 5B.

---

# Normative template drafts (v1)

> **Not JSON Schema yet** — descriptive spec for manual approval.  
> Do not retroactively rewrite existing files to match until Stage 5B+.

---

## Topic Template v1

**Purpose:** Standalone development / virtue topic (e.g. Sabr).  
**schemaVersion:** `1` (proposed — not present in current `sabr.json`)  
**Loader:** `DevelopmentTopicService`

### File structure

```text
assets/content/{tg,ru,en,uz}/development_topics/{topic_id}.json
```

Optional future: `development_topics/manifest.json` listing all topics.

### Required fields

| Field | Type | Rules |
|-------|------|-------|
| `schemaVersion` | number | `1` |
| `lessonId` | string | snake_case; same across locales |
| `title` | string | Topic name per [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) |
| `subtitle` | string | Arabic or short tagline optional |
| `sourceLocale` | string | **APPROVED** — `ru` for topics |
| `metadata` | object | See metadata table below |
| `sources` | array | ≥1 entry for revelation-based topics |
| `blocks` | array | ≥1 block; see block rules |

### Optional fields

| Field | Type | Notes |
|-------|------|-------|
| `relatedResourceIds` | string[] | Encyclopedia chapter, course lesson |
| `quiz` | object | Or `reviewQuestions` inside blocks |
| `estimatedMinutes` | number | Reading time |
| `cover` | object | Future UI |

### ID rules

- `lessonId`: `{verb}_{topic}` e.g. `develop_patience`
- Block `id`: `{topic}_{section}_{n}` e.g. `sabr_quran_1`
- Block `type`: use **existing** course types only: `introduction`, `section`, `mainText`, `quranEvidence`, `hadithEvidence`, `importantNote`, `fiqhHanafi`, `practice`, `commonMistake`, `remember`, `reviewQuestions`

### Metadata (required)

```json
{
  "authoringStatus": "draft",
  "contentReviewStatus": "draft",
  "religiousReviewStatus": "pending",
  "translationStatus": "draft",
  "sourceVerificationStatus": "pending",
  "testsRequired": true,
  "version": "1.0.0",
  "lastUpdated": "YYYY-MM-DD"
}
```

### Sources entry

```json
{
  "type": "quran|hadith|commentary|fiqh",
  "title": "string",
  "reference": "string",
  "verificationStatus": "pending|verified|disputed",
  "note": "optional"
}
```

### Four locales

- One JSON file per locale, same `lessonId` and block `id`s.
- Text fields translated; structure identical.

---

## Book Template v1

**Purpose:** Multi-chapter book (encyclopedia).  
**schemaVersion:** `1`  
**Loader:** `LearningContentService`

### File structure

```text
assets/content/{locale}/{book_id}/
  manifest.json
  lessons.json          # index
  lessons/
    {nn}-{slug}.json    # chapter files
```

### manifest.json — required

| Field | Type | Rules |
|-------|------|-------|
| `schemaVersion` | number | `1` |
| `id` | string | snake_case e.g. `encyclopedia_character` |
| `type` | string | `"book"` |
| `section` | string | Catalog section e.g. `character` |
| `status` | string | `available` · `coming_soon` |
| `title` | string | Localized |
| `subtitle` | string | Localized |
| `language` | string | `tg` · `ru` · `en` · `uz` |
| `content.indexFile` | string | `"lessons.json"` |
| `content.itemsDirectory` | string | `"lessons"` |
| `groups` | array | Part / section grouping |

### manifest.json — optional

| Field | Notes |
|-------|-------|
| `content.fallbackItemsDirectory` | **LEGACY** — encyclopedia only; remove after migration |
| `cover` | Icon / asset path |
| `relatedResourceIds` | Cross-links |
| `contentReviewStatus` | Recommended addition |
| `allowLocaleFallback` | Default `false` for new books |

### lessons.json

Array of `{ "id", "file", "title", "groupId", "sortOrder" }`.

### Chapter file — required

| Field | Rules |
|-------|-------|
| `id` | Matches index |
| `title` | Localized |
| `blocks` | Legacy or modern types — prefer modern for new chapters |

### ID rules

- Book `id`: globally unique in `LearningCatalog`
- Chapter files: `{two-digit}-{english_slug}.json`
- Prefer **localized bodies in each locale folder** — do not depend on TG fallback

### Four locales

- Manifest per locale with same `id` and chapter IDs.
- **Current gap:** encyclopedia bodies are TG-only via fallback — new work must not replicate this pattern.

---

## Course Template v1

**Purpose:** Structured learning course (e.g. prayer).  
**schemaVersion:** `3`  
**Loader:** `LearningContentService`

### File structure

```text
assets/content/{locale}/{course_id}/
  manifest.json
  lessons/
    {nnn}_{lesson_slug}.json
  modules/
    {module_id}_summary.json   # optional
```

### manifest.json — required

| Field | Type | Rules |
|-------|------|-------|
| `schemaVersion` | number | `3` |
| `id` | string | e.g. `prayer_step_by_step` |
| `type` | string | `"course"` |
| `section` | string | e.g. `worship` |
| `status` | string | |
| `title` / `subtitle` | string | Localized |
| `language` | string | |
| `fiqhSchool` | string | `"hanafi"` when applicable |
| `contentReviewStatus` | string | |
| `levels` | array | `{ id, title, description, sortOrder }` |
| `groups` | array | Modules: `{ id, levelId, title, lessonIds[], sortOrder, … }` |
| `lessons` | array | Index: `{ id, file, title, sortOrder }` |

### manifest.json — optional

| Field | Notes |
|-------|-------|
| `estimatedMinutes` | Total |
| `allowLocaleFallback` | Default `false` |
| `relatedResourceIds` | e.g. link to `daily_prayers_overview` |
| `cover` | |

### Lesson file — required

| Field | Rules |
|-------|-------|
| `id` | Same across locales e.g. `five_daily_prayers` |
| `title` | Localized |
| `blocks` | Array with stable block `id`s |
| Block types | **Closed set** — see Topic template list + `lessonObjective` |

### Quiz

- `reviewQuestions` blocks inside lessons, or
- Separate `quiz.json` only for overview-style resources (not standard course pattern)

### Related resources

- `relatedResourceIds` in manifest
- Inline links via `relatedMaterials` blocks (if used)

### ID rules

- Lesson `id`: `snake_case` English slug
- Lesson file: `{sort}_{slug}.json` e.g. `004_five_daily_prayers.json`
- Module `id`: `snake_case` e.g. `introduction_to_prayer`
- Level `id`: `level_{n}_{slug}`

### Review statuses

Course-level `contentReviewStatus` + per-group `reviewStatus` (optional) + per-lesson metadata (recommended):

```json
"metadata": {
  "religiousReviewStatus": "pending",
  "translationStatus": "draft"
}
```

### Four locales

- **Strict:** same lesson IDs, block IDs, question IDs.
- Verified by `multilingual_content_consistency_test.dart`.

---

## Worship overview (non-template note)

`prayer_daily_overview` uses a **bespoke** schema (`content.json` + `quiz.json`, `resourceId` not `id`). It is **not** Topic v1. Unification is a future architecture decision.

---

## UI strings (ARB)

Not covered by JSON templates. Follow [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md); update all four `app_{locale}.arb` files with identical keys.

---

*End of Content Contributing Guide v1.0*
