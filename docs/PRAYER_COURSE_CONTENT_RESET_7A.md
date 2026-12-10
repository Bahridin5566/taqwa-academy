# Stage 7A — Prayer course content reset

Date: 2026-07-14

## Goal

Remove all unapproved auto-generated lesson content from `prayer_step_by_step` while keeping Learning Core architecture, navigation, progress infrastructure, and a clean structural skeleton for future approved content.

## What was removed

### Content files (all four locales: tg, ru, en, uz)

| Path | Count removed |
|------|----------------|
| `lessons/001_what_is_prayer.json` … `015_intention_niyyah.json` | 15 lesson bodies × 4 locales = **60 files** |
| `modules/introduction_to_prayer_summary.json` | 1 × 4 = **4 files** |
| `modules/preparation_for_prayer_summary.json` | 1 × 4 = **4 files** |

**Total deleted:** 68 JSON files containing unapproved religious/educational text (explanations, ayat, hadith, quiz blocks, module summaries, fiqh wording).

### Removed content types

- Lesson introductions and explanations
- Quranic verses and translations
- Hadith citations and interpretations
- Fiqh formulations and recommendations
- Self-check questions and answer explanations
- Module summary texts

### Home recommendations

Removed `prayer_step_by_step` from `recommended` in:

- `assets/content/tg/home/home.json`
- `assets/content/ru/home/home.json`
- `assets/content/en/home/home.json`
- `assets/content/uz/home/home.json`

## What was preserved

| Area | Status |
|------|--------|
| `resourceId`: `prayer_step_by_step` | unchanged |
| Learning Core (models, loader, renderer, progress repo) | unchanged |
| Generic screens: Learning, resource contents, lesson reader | unchanged |
| Course card in **Обучение / Learning** tab | visible |
| Four-locale strict loading (`allowLocaleFallback: false`) | unchanged |
| Encyclopedia and other resources | untouched |

## Structural skeleton after reset

### Previous structure (before 7A)

- 17 modules in manifest (modules 1–2 published with 15 lessons + 2 summaries)
- 3 course levels
- ~100 planned lesson IDs in manifest

### New structure (7A)

Five module **titles only** (no lessons, all `draft` + `hidden`):

| # | moduleId | RU title |
|---|----------|----------|
| 1 | `introduction_to_prayer` | Знакомство с намазом |
| 2 | `preparation_for_prayer` | Подготовка к намазу |
| 3 | `performing_prayer` | Совершение намаза |
| 4 | `mistakes_and_correction` | Ошибки и исправление намаза |
| 5 | `mindfulness_and_consistency` | Осознанность и постоянство |

`lessons.json` is empty: `{ "lessons": [] }`

### Publication metadata (all locales)

```json
{
  "authoringStatus": "draft",
  "contentReviewStatus": "notStarted",
  "religiousReviewStatus": "notStarted",
  "translationStatus": "notStarted",
  "publicationStatus": "preparing"
}
```

### Card copy (from manifest)

| Locale | Title | Subtitle |
|--------|-------|----------|
| tg | Намоз қадам ба қадам | Маводи курс омода мешавад |
| ru | Намаз шаг за шагом | Материалы курса готовятся |
| en | Prayer Step by Step | Course materials are being prepared |
| uz | Namoz qadam-baqadam | Kurs materiallari tayyorlanmoqda |

## UI behaviour

### Learning tab card

- Title + subtitle from manifest
- Badge **«В подготовке»** (`courseStatusPreparing` in ARB)

### Opening the course

Shows `CoursePreparingView` with localized headline/body and **«Вернуться в Обучение»** button.

Not shown:

- «Начать курс»
- Progress percentage
- Lesson list
- Empty lesson screens

### Continue learning / home recommendations

- Course excluded from **Продолжить обучение** when `publicationStatus: preparing`
- Removed from home `recommended` block

## Progress reset

- One-time migration: `LearningProgressRepository.ensurePrayerCourseContentReset()`
- Runs on app bootstrap (`AppDependencies.create`)
- Clears SharedPreferences keys `learning_progress_prayer_step_by_step_*`
- Flag: `learning_progress_prayer_step_by_step_reset_7a`
- Encyclopedia and topic progress **not** affected
- Opening preparing course also calls `resetProgress()` defensively

## Course template

Created neutral template at `docs/templates/course_template_v1/`:

- `manifest.json`
- `lessons.json`
- `lessons/lesson_id.json` (empty blocks)
- `quiz/quiz_id.json`
- `README.md`

No religious placeholder text.

## Code changes (Dart)

| File | Change |
|------|--------|
| `lib/core/catalog/learning_resource.dart` | `publicationStatus`, review fields, `isPreparing` |
| `lib/features/learning/presentation/widgets/course_preparing_view.dart` | new stub UI |
| `lib/features/learning/presentation/screens/learning_resource_contents_screen.dart` | preparing screen gate |
| `lib/features/learning/presentation/screens/learning_screen.dart` | preparing badge on card |
| `lib/features/home/data/home_continue_service.dart` | skip preparing courses |
| `lib/shared/data/learning_progress_repository.dart` | 7A migration |
| `lib/app/app_dependencies.dart` | run migration on startup |
| `lib/l10n/app_*.arb` | preparing screen strings |

No new religious content added in Dart.

## Other resources requiring review (not changed in 7A)

| resourceId | Type | Locales | Status | Approx. volume | Source |
|------------|------|---------|--------|----------------|--------|
| `encyclopedia_character` | book | tg, ru, en, uz | available | ~23 chapters | Project editorial content |
| `develop_patience` (`sabr`) | topic | ru only | available | 1 topic JSON | `assets/content/ru/development_topics/sabr.json`, `authoringStatus: reviewed` |
| `daily_prayers_overview` | reference | tg, ru, en, uz | available | overview + quiz | `authoringStatus: reviewed` — link to course retained |
| `home` daily quotes | shell | 4 locales | active | 6 quotes/prayer card | User-facing ayat/hadith on home — **not part of course** |

**Recommendation:** Audit `encyclopedia_character` and `sabr` topic in a separate editorial pass before treating as religiously verified.

## Files after cleanup (per locale)

```
assets/content/{locale}/prayer_step_by_step/
├── manifest.json      # structure + preparing metadata
└── lessons.json       # { "lessons": [] }
```

Empty directories `lessons/` and `modules/` may remain for future content.

## Tests

New: `test/prayer_course_content_reset_7a_test.dart`, `test/prayer_course_content_reset_7a_widget_test.dart`

Updated:

- `test/learning_course_test.dart`
- `test/multilingual_content_consistency_test.dart`
- `test/content_locale_consistency_test.dart`

### Results (2026-07-14)

- `flutter analyze`: 0 errors (1 pre-existing info in arb test)
- `flutter test`: **191 passed**
- APK: `release/test/taqwa-academy-debug-2026-07-14-7a.apk`

## Adding new content later

1. Copy structure from `docs/templates/course_template_v1/`
2. Add approved lesson JSON files under `lessons/`
3. Register lessons in `lessons.json`
4. Set module `lessonIds` in `manifest.json`
5. When ready: set `publicationStatus: published`, module `status: available`, `visibility: visible`
6. No Dart changes required — generic Learning Core handles rendering
