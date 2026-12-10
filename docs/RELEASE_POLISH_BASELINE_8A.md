# Release Polish Baseline — Stage 8A

**Date:** 2026-07-14  
**Branch:** `release-polish/8a`  
**Baseline commit:** `c09229d` — *Baseline before release polish stage 8A*

## Toolchain

| Component | Version |
|-----------|---------|
| Flutter | 3.29.3 (stable) |
| Dart | 3.7.2 |
| DevTools | 2.42.3 |
| Android SDK | 35.0.1 |
| Android Studio | 2024.3 |
| Java | OpenJDK 21 (Android Studio bundled) |
| Kotlin/Gradle | via Flutter Gradle plugin (`android/app/build.gradle.kts`) |
| NDK (project) | 26.3.11579264 (plugins recommend 27.0.12077973) |

Full `flutter doctor -v` output: `docs/_baseline_flutter_doctor_8a.txt`

## App identity

| Field | Value |
|-------|-------|
| Package ID | `com.taqwaacademy.app` |
| App name | Taqwa Academy |
| pubspec version | `1.0.0+1` |
| versionCode / versionName | from pubspec via Flutter |

## Pre-8A verification (baseline commit)

| Check | Result |
|-------|--------|
| `flutter analyze` | 0 errors, 0 warnings, 1 info (`arb_placeholder_parity_test.dart`) |
| `flutter test` | 223 passed (before 8A regression tests) |
| Debug APK | built successfully |

## Post-8A verification (after polish)

| Check | Result |
|-------|--------|
| `flutter analyze` | 0 errors, 0 warnings, 1 info |
| `flutter test` | **237 passed** (+14 in `release_polish_8a_test.dart`) |
| Debug APK | `release/test/taqwa-academy-debug-2026-07-14-8a.apk` (~100 MB) |
| Release APK | `release/test/taqwa-academy-release-2026-07-14-8a.apk` (~29 MB) |

## Supported platforms

| Platform | Status |
|----------|--------|
| Android | primary target, APK builds OK |
| Web | assets + SharedPreferences notes fallback |
| Windows / Linux / macOS | project scaffold present, not release-validated in 8A |

## Known pre-existing issues (baseline)

1. **Prayer notifications on Huawei** — code fixes in 6M; device delivery **NOT VERIFIED** in 8A.
2. **Sabr topic JSON** — only `assets/content/ru/development_topics/sabr.json`; en/uz/tg show unavailable in `TopicStudyScreen`.
3. **Encyclopedia bodies** — manifest in 4 locales; chapter bodies may fall back to `assets/book/chapters/` (TG text) per locale policy.
4. **Prayer course** — manifest `publicationStatus: preparing`, zero lessons; UI shows preparing placeholder.
5. **Orphan screen** — `PatiencePathScreen` exists but is not routed (`patiencePath` → `TopicStudyScreen`).
6. **NDK version mismatch** — Gradle warning; build succeeds.
7. **Android licenses** — `flutter doctor` reports unknown license status.

## Recent data migrations (installed upgrades)

| Stage | Key / action |
|-------|----------------|
| 7A | `learning_progress_prayer_step_by_step_reset_7a` — reset prayer course progress |
| 7B | `learning_progress_daily_prayers_overview_removed_7b` — remove legacy overview progress |
| Notes DB | SQLite `chapter_notes` schema v1 unchanged; web uses SharedPreferences |

## 8A code changes (on branch)

- Duplicate ARB key `myNotes` → split `mySectionNotes` (book panel keeps «Мои заметки» / «Қайдҳо»).
- Reflection delete UI uses `deleteReflection` consistently.
- `NoteEditorSheet` lifecycle (7C) retained; regression tests added.
- Inline add-note `IconButton` tooltip.
- `mounted` checks in `DailyPracticeScreen`.
- Related-materials layout overflow fix in orphan `PatiencePathScreen`.
- Loading AppBar title no longer shows literal `'...'`.
