# Content Architecture Map — Taqwa Academy

> Read-only audit snapshot. Generated: 2026-07-14. No code or content was modified.

## 1. Resource types overview

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                         USER-FACING LAYERS                              │
├─────────────────┬─────────────────┬─────────────────┬───────────────────┤
│  ARB (l10n)     │  home.json      │  manifest+JSON  │  legacy book/     │
│  UI shell       │  home screen    │  learning/dev   │  chapters         │
└────────┬────────┴────────┬────────┴────────┬────────┴─────────┬─────────┘
         │                 │                 │                  │
         v                 v                 v                  v
   AppLocalizations   HomeContentService  LearningContentService
                      DailyPrayersOverview  DevelopmentTopicService
```

| Type | ID / folder | `LearningResource.type` | Loader | Locales complete |
|------|-------------|-------------------------|--------|------------------|
| Book | `encyclopedia_character` | `book` | `LearningContentService` | Index 4×; bodies TG-only (fallback) |
| Course | `prayer_step_by_step` | `course` | `LearningContentService` | 4× (modules 1–2 published) |
| Worship guide | `prayer_daily_overview` | — (custom) | `DailyPrayersOverviewService` | 4× |
| Development topic | `development_topics/sabr` | — (custom) | `DevelopmentTopicService` | **RU only** |
| Home config | `home/home.json` | — | `HomeContentService` | 4× |
| Patience path UI | — | — | `DevelopmentStrings` → ARB | 4× ARB |
| Legacy book | `assets/book/chapters/` | — | Fallback in `LearningContentService` | TG only |

---

## 2. Folder map (`assets/content/`)

```text
assets/content/
├── tg/ | ru/ | en/ | uz/
│   ├── development_topics/     # 0–1 JSON per locale (sabr.json only in ru)
│   ├── encyclopedia_character/ # manifest.json + lessons.json
│   ├── home/                   # home.json
│   ├── prayer_daily_overview/  # manifest.json + content.json + quiz.json
│   └── prayer_step_by_step/    # manifest.json + lessons.json + lessons/ + modules/
```

Legacy (outside `content/`):

```text
assets/book/
├── meta.json          # NOT loaded by Dart
├── index.json         # NOT loaded by Dart
└── chapters/          # 23 TG chapter JSON files — encyclopedia body fallback
```

---

## 3. Dart models

| Model | Path | Purpose |
|-------|------|---------|
| `LearningResource` | `lib/core/catalog/learning_resource.dart` | Manifest: type, groups, levels, `content`, `allowLocaleFallback` |
| `LearningLesson` | `lib/features/learning/domain/models/learning_lesson.dart` | Index entry: id, order, groupId, type, contentPath |
| `LearningContent` | `lib/features/learning/domain/models/learning_content.dart` | Body: blocks[], metadata, sources, reviewQuestions |
| `LearningContentBlock` | same file | Block types: mainText, quranEvidence, hadithEvidence, fiqhHanafi, … |
| `LearningProgress` | `lib/features/learning/domain/models/learning_progress.dart` | Per-resource progress |
| `DevelopmentTopic` | `lib/features/development/domain/development_topic.dart` | Catalog metadata + `encyclopediaChapterId` |
| `DailyPrayersOverview` | `lib/features/home/domain/daily_prayers_overview.dart` | Merged manifest + content + quiz |
| `HomeContent` | `lib/features/home/domain/home_content.dart` | prayerCard, recommended, newMaterials |

---

## 4. Services & repositories

| Component | Path | Loads |
|-----------|------|-------|
| `LearningContentService` | `lib/features/learning/data/learning_content_service.dart` | Book + course manifests, index, lesson bodies; `fallbackItemsDirectory` |
| `LearningCatalog` | `lib/core/catalog/learning_catalog.dart` | Static registry: encyclopedia + prayer course |
| `DevelopmentTopicService` | `lib/features/development/data/development_topic_service.dart` | `development_topics/{file}.json` → `LearningContent` |
| `DevelopmentCatalog` | `lib/features/development/data/development_catalog.dart` | Goals, paths, topics (hardcoded IDs) |
| `DailyPrayersOverviewService` | `lib/features/home/data/daily_prayers_overview_service.dart` | 3 JSON files per locale |
| `HomeContentService` | `lib/features/home/domain/home_content.dart` | `home/home.json` (strict, no fallback) |
| `LearningProgressRepository` | `lib/shared/data/learning_progress_repository.dart` | SQLite + legacy prefs migration for encyclopedia |
| `TopicStudyRepository` | `lib/features/development/data/topic_study_repository.dart` | Development topic studied flag |
| `DevelopmentGoalRepository` | `lib/features/development/data/development_goal_repository.dart` | Active goal / path step |
| `DevelopmentPathRepository` | `lib/features/development/data/development_path_repository.dart` | Patience path state |
| `LocaleService` | `lib/core/l10n/locale_service.dart` | Default `tg`; supported tg/ru/en/uz |
| `FallbackMaterialLocalizations` | `lib/core/l10n/fallback_localizations.dart` | tg/uz → Russian Material widgets |

---

## 5. Renderers & screens

| Screen | Path | Content source |
|--------|------|----------------|
| `LearningScreen` | `lib/features/learning/presentation/screens/learning_screen.dart` | Catalog list |
| `LearningResourceContentsScreen` | `lib/features/learning/presentation/screens/learning_resource_contents_screen.dart` | TOC from index |
| `LearningContentScreen` | `lib/features/learning/presentation/screens/learning_content_screen.dart` | `LearningContentBlockView` |
| `LearningContentBlockView` | `lib/features/learning/presentation/widgets/learning_content_block_view.dart` | All block types (legacy + modern) |
| `FiveDailyPrayersScreen` | `lib/features/home/presentation/screens/five_daily_prayers_screen.dart` | `DailyPrayersOverview` |
| `HomeScreen` | `lib/features/home/presentation/screens/home_screen.dart` | `HomeContent` + ARB |
| `DevelopmentScreen` | `lib/features/development/presentation/screens/development_screen.dart` | ARB + catalog |
| `TopicStudyScreen` | `lib/features/development/presentation/screens/topic_study_screen.dart` | `DevelopmentTopicService` |
| `PatiencePathScreen` | `lib/features/development/presentation/screens/patience_path_screen.dart` | ARB via `DevelopmentStrings` |
| `PracticeSelectionScreen` | `lib/features/development/presentation/screens/practice_selection_screen.dart` | ARB |
| `DailyPracticeScreen` | `lib/features/development/presentation/screens/daily_practice_screen.dart` | ARB |
| `SelfReflectionScreen` | `lib/features/development/presentation/screens/self_reflection_screen.dart` | ARB |
| `PathCompletionScreen` | `lib/features/development/presentation/screens/path_completion_screen.dart` | ARB |

---

## 6. Navigation

| Component | Path | Notes |
|-----------|------|-------|
| `MainShell` | `lib/app/shell/main_shell.dart` | 5-tab bottom nav |
| `ResourceNavigator` | `lib/core/navigation/resource_navigator.dart` | Opens book/course by `resourceId` |
| `AppRoutes` | `lib/core/navigation/app_routes.dart` | Includes `/development/patience` special route |

Hardcoded resource IDs in `LearningCatalog`:

- `encyclopedia_character`
- `prayer_step_by_step`

Hardcoded topic in `DevelopmentCatalog`:

- `develop_patience` → `contentFile: sabr`, `encyclopediaChapterId: 05-sabr`

---

## 7. JSON → Dart data flow

### Book / Course (universal pipeline)

```text
manifest.json
    └── content.indexFile → lessons.json
            └── each lesson.contentPath → lessons/*.json OR modules/*_summary.json
                    └── LearningContent.fromJson(blocks[])
```

Encyclopedia fallback branch:

```text
lessons/{id}.json  (missing in all locales)
    └── fallbackItemsDirectory: assets/book/chapters/{id}.json
```

### Prayer daily overview (bespoke)

```text
manifest.json (resourceId, title, language)
content.json (introBlocks, prayers[], detailBlocks, courseLink, metadata, sources)
quiz.json (title, questions[])
    └── DailyPrayersOverview.fromJson (merged)
```

### Development topic (bespoke)

```text
development_topics/sabr.json
    └── LearningContent.fromJson (same parser as course lessons)
```

### Home (bespoke)

```text
home.json (prayerCard, recommended[], newMaterials[])
    └── HomeContent.fromJson
```

### Patience path (ARB-only)

```text
DevelopmentStrings → AppLocalizations (patience*, practice*, relatedChapter*)
    └── PatiencePathScreen, DailyPracticeScreen, etc.
```

---

## 8. Localization layers

| Layer | Files | Fallback |
|-------|-------|----------|
| App UI | `lib/l10n/app_{tg,ru,en,uz}.arb` | Flutter delegates; Material tg/uz → ru |
| Home | `assets/content/{locale}/home/home.json` | None — error if missing |
| Course | `assets/content/{locale}/prayer_step_by_step/` | None (`allowLocaleFallback` unused) |
| Overview | `assets/content/{locale}/prayer_daily_overview/` | None |
| Encyclopedia index | 4 locales | Bodies → TG `assets/book/chapters/` |
| Dev topic | Per-locale folder | None — unavailable if missing |
| Patience UI | ARB all 4 | N/A |

---

## 9. Tools (`tools/`)

| Script | Role |
|--------|------|
| `generate_module_1_content.py` | Generates prayer course Module 1 (4 locales); RU word-count validation |
| `generate_module_2_content.py` | Module 2 generator |
| `module_1_lesson_texts.py` / `module_2_lesson_texts.py` | Source texts |
| `apply_tg_editor_shell.py` | Tajik ARB shell batch update |
| `apply_tg_editor_stage1b.py` | Tajik patience-path ARB batch update |
| `extract_arb_usage.py` | ARB usage analysis for editor workflow |
| `polish_content.py` | EN draft-prefix cleanup |

---

## 10. Tests (`test/`)

| File | Scope |
|------|-------|
| `multilingual_content_consistency_test.dart` | Prayer course modules 1–2 sync; ARB key parity |
| `learning_course_test.dart` | Strict locale, progress, navigation |
| `daily_prayers_overview_test.dart` | Overview loads 4 locales; TG prayer names |
| `topic_study_test.dart` | Sabr topic RU-only availability |
| `development_test.dart` | Catalog + goal repository |
| `learning_models_test.dart` | Model parsing |
| `widget_test.dart` | Note serialization |

---

## 11. Special-case code paths (summary)

1. **Encyclopedia TG fallback** — `LearningContentService._loadContentRaw` loads `assets/book/chapters/{id}.json` when locale lesson file absent.
2. **Legacy progress keys** — `LearningProgressRepository` migrates `last_chapter_id`, `read_{lessonId}` for encyclopedia.
3. **Note position ID** — encyclopedia uses bare `lessonId`; other resources use `{resourceId}::{lessonId}`.
4. **Index alias** — loader accepts `lessons` or `chapters` array key.
5. **Module summary** — excluded from course progress (`countsTowardsProgress`).
6. **`allowLocaleFallback`** — declared in manifest/model/catalog; **not enforced** in loader.
7. **`schemaVersion`** — informational; validated only in tests for prayer course.
8. **`verifiedReference`** in `home.json` — present in JSON, ignored by `HomeDailyQuote` model.
