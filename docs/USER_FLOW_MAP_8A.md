# User Flow Map — Stage 8A

**Date:** 2026-07-14  
**Screens audited:** 22 routed + 2 legacy/orphan (`FavoritesScreen`, `PatiencePathScreen`)

## Navigation shell

Five tabs (`MainShell`), each with independent `Navigator` + `GlobalKey<NavigatorState>`. Re-tap active tab → `popUntil(isFirst)`.

| Tab | Route root | Primary state |
|-----|------------|---------------|
| Главная | `HomeScreen` | `PrayerTimesService`, `HomeContentService`, progress |
| Темы | `DevelopmentScreen` | `DevelopmentCatalog`, topic/path repos |
| Обучение | `LearningScreen` | `LearningContentService`, progress, notes |
| Моё | `MyScreen` | `TopicStudyRepository` |
| Настройки | `SettingsScreen` | `LocaleService`, prayer settings |

---

## 1. Главная (`HomeScreen`)

| | |
|--|--|
| **Route** | Tab 0 root |
| **Entry** | App launch, tab switch |
| **Exit** | Prayer times, learning resource, topic study |
| **State** | `PrayerTimesService` (Listenable), home JSON, learning progress |
| **Persistence** | Prayer location/settings/cache; last learning position |
| **Empty** | No location → CTA to set city |
| **Error** | Network/official calendar fallback to adhan_dart |
| **Loading** | Prayer schedule refresh async |
| **Locales** | tg, ru, en, uz |

**Sub-routes:** `prayerTimes`, `prayerLocation`, `prayerTimesSettings`

### Prayer Times (`PrayerTimesScreen`)

- Schedule table, intervals, rakaat, source info (detail).
- Midnight crossing (Isha) handled in domain layer.
- No «Асри ҳанафӣ» on home card (verified in tests).

### Prayer Location (`PrayerLocationScreen`)

- GPS, manual search, TJ offline hints, global geocoder online.
- `TextEditingController` owned in State; disposed correctly.

---

## 2. Темы (`DevelopmentScreen`)

| | |
|--|--|
| **Route** | Tab 1 root |
| **Entry** | Tab, home recommendations |
| **Exit** | `DevelopmentAreaScreen`, `TopicStudyScreen` |
| **State** | Catalog static + topic study flags |
| **Persistence** | `topic_studied_*`, reflections, path |
| **Empty** | Area «coming soon» banners |
| **Error** | Topic JSON missing → `ContentUnavailableView` |
| **Locales** | tg, ru, en, uz (Sabr body **ru only**) |

**Sub-routes (shared dev stack):** `developmentArea`, `patiencePath` → `TopicStudyScreen`, `practiceSelection`, `dailyPractice`, `selfReflection`, `pathCompletion`, `characterSubgoals`

**Reachability note:** `goalSelection`, `activePath`, `sectionHub` registered but no live menu entry in 8A UI.

---

## 3. Обучение (`LearningScreen`)

| | |
|--|--|
| **Route** | Tab 2 root |
| **Entry** | Tab, home «continue learning» |
| **Exit** | Resource contents, chapter reader |
| **State** | `LearningContentService`, filters |
| **Persistence** | Progress per resource, notes SQLite |
| **Empty** | Filter with no resources |
| **Error** | Locale unavailable → retry UI |
| **Locales** | tg, ru, en, uz |

**Resources:**

| Resource | Flow |
|----------|------|
| `encyclopedia_character` | Contents → `LearningContentScreen` (chapter), notes, progress |
| `prayer_step_by_step` | Contents → `CoursePreparingView` (0 lessons) |

**Removed:** `daily_prayers_overview` — not in catalog; migration clears progress.

---

## 4. Моё (`MyScreen`)

| | |
|--|--|
| **Route** | Tab 3 root |
| **Entry** | Tab |
| **Exit** | `TopicStudyScreen`, `MyReflectionsScreen` (route exists, limited entry) |
| **State** | Studied topic IDs |
| **Persistence** | `topic_studied_*` |
| **Empty** | «No studied topics» |
| **Locales** | tg, ru, en, uz |

Notes and reflections are primarily accessed via book chapter and development flows; full «My notes» hub not yet implemented (P3 backlog).

---

## 5. Настройки (`SettingsScreen`)

| | |
|--|--|
| **Route** | Tab 4 root |
| **Entry** | Tab |
| **Exit** | Language picker modal |
| **State** | `LocaleService`, prayer notification toggles via prayer settings |
| **Persistence** | `app_locale`, prayer settings keys |
| **Locales** | tg, ru, en, uz |

No debug notification UI in release (removed 7B).

---

## Critical user scenarios (automated coverage)

| ID | Scenario | Test coverage |
|----|----------|---------------|
| A | First launch / locale | `widget_test.dart`, locale tests |
| B | Location chain | `prayer_location_factory_test.dart`, widget tests |
| C | Book notes | `book_note_crash_fix_7c_test.dart`, `release_polish_8a_test.dart` |
| D | Sabr topic | `topic_study_test.dart` |
| E | Prayer course preparing | `learning_course_test.dart`, `release_polish_8a_test.dart` |
| F | Four locales | ARB parity, terminology, apostrophe tests |
| G | Removed resources | `prayer_overview_debug_cleanup_7b_test.dart`, `release_polish_8a_test.dart` |

---

## Lifecycle audit summary (8A)

| Pattern | Finding |
|---------|---------|
| `TextEditingController` | All owned in `State` or dialog/sheet widgets; 7C fix verified |
| `showModalBottomSheet` / `showDialog` | No external controller dispose after close |
| `GlobalKey` | 5 tab navigator keys only — no duplicate keys |
| `Provider` | Not used; `ListenableBuilder` for prayer times |
| `mounted` after `await` | Fixed gaps in `DailyPracticeScreen`, `MyReflectionsScreen` delete |

**Orphan / legacy:** `PatiencePathScreen`, `FavoritesScreen` — not routed; safe to remove in future cleanup (P3).
