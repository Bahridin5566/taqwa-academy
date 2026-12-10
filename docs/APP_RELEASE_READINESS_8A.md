# App Release Readiness — Stage 8A

**Date:** 2026-07-14  
**Branch:** `release-polish/8a`  
**Version:** 1.0.0+1  

## Executive summary

Stage 8A completed a pre-content technical audit: lifecycle fixes, localization parity, regression tests, and documentation. **No P0/P1 defects remain** in automated verification. Prayer **notification delivery on physical Huawei is NOT VERIFIED** — treated as known limitation until confirmed on device.

### Decision

## **READY FOR CONTENT WORK**

Content teams may proceed with encyclopedia translations, Sabr topic locales, and prayer course lessons. Architecture and shell UI are frozen for content-focused iteration.

**Blockers for public store release** (not content work): device-verified notifications, Huawei soak test, production signing.

---

## Verified version

| Artifact | Path |
|----------|------|
| Debug APK | `release/test/taqwa-academy-debug-2026-07-14-8a.apk` (~100 MB) |
| Release APK | `release/test/taqwa-academy-release-2026-07-14-8a.apk` (~29 MB) |
| Baseline commit | `c09229d` |
| Tests | **237 / 237 passed** |
| Analyze | 0 errors, 0 warnings, 1 info |

---

## Devices and platforms

| Environment | Result |
|-------------|--------|
| Windows build host | APK build OK |
| Android emulator | Not connected in 8A session |
| Huawei tablet | **NOT VERIFIED** — user must install 8a APK and run 45–60 min checklist |
| Web / desktop | Not release-validated |

---

## Screens and scenarios checked

| Metric | Count |
|--------|-------|
| User-facing screens (routed) | **22** |
| Bottom-nav primary screens | **5** |
| Named routes (`AppRoutes`) | **20** |
| Automated regression scenarios | **7** (A–G) |
| New 8A tests | **14** |

See [USER_FLOW_MAP_8A.md](USER_FLOW_MAP_8A.md).

---

## Defects found and fixed (8A)

| ID | Sev | Issue | Fix |
|----|-----|-------|-----|
| 8A-1 | P2 | Duplicate `myNotes` ARB key overwrote book panel title | Renamed tab key to `mySectionNotes` |
| 8A-2 | P2 | Reflection delete used `deleteNote` label | → `deleteReflection` |
| 8A-3 | P2 | Inline add-note missing tooltip | Added `tooltip: addNote` |
| 8A-4 | P2 | Related materials Row overflow (orphan screen) | Column layout |
| 8A-5 | P3 | `DailyPracticeScreen` missing `mounted` after await | Added checks |
| 8A-6 | P3 | Loading chapter title `'...'` | Empty string until loaded |
| 7C | P0 | Book note crash (`TextEditingController` lifecycle) | `NoteEditorSheet` (prior stage, verified in 8A) |

### Severity totals (closing)

| Severity | Open | Fixed in 8A |
|----------|------|-------------|
| P0 | **0** | 7C (verified) |
| P1 | **0** | — |
| P2 | **0** | 4 |
| P3 | **documented** | 2 |

---

## Known limitations (not blockers for content work)

| Item | Status | Notes |
|------|--------|-------|
| Prayer notifications delivery | **NOT VERIFIED ON DEVICE** | Code: PASS (6M fixes, 27 tests); delivery: pending Huawei |
| Sabr topic en/uz/tg | **known limitation** | JSON only in ru |
| Encyclopedia non-TG bodies | **known limitation** | Fallback to book/chapters |
| Prayer course | **blocked (content)** | Preparing state intentional |
| `PatiencePathScreen` orphan | **known limitation** | Dead code, not routed |
| Unreachable dev routes | **known limitation** | `goalSelection`, `sectionHub`, etc. |
| NDK 26 vs 27 warning | **known limitation** | Build succeeds |
| Global «My notes» list | **P3 backlog** | Notes on chapter only |
| Empty practice disclaimer ARB (en/ru/uz) | **P3** | Hidden when empty |
| Orphan l10n `prayerCardAboutFivePrayers` | **P3** | Unused key |

---

## Notifications status

| Check | Result |
|-------|--------|
| Manifest receivers | **PASS** (code) |
| Serial reschedule / UTC filter | **PASS** (unit tests) |
| No debug UI in settings | **PASS** (7B) |
| Exact alarm | Not implemented (by design in 8A) |
| Shom/Maghrib on Huawei | **NOT VERIFIED ON DEVICE** |

---

## Localization (tg / ru / en / uz)

| Check | Result |
|-------|--------|
| ARB key parity | **PASS** (`arb_placeholder_parity_test`) |
| Placeholders | **PASS** |
| Terminology (`Қайд/Қайдҳо`) | **PASS** (`terminology_consistency_test`) |
| Apostrophe uz/en | **PASS** |
| Duplicate keys | **FIXED** (`myNotes`) |
| Full UI manual pass | **NOT VERIFIED** per locale on device |

---

## Content state

See [CURRENT_CONTENT_INVENTORY_8A.md](CURRENT_CONTENT_INVENTORY_8A.md).

- Encyclopedia: readable, notes work (7C).
- Sabr: ru only for topic JSON.
- Prayer course: preparing stub only.
- No new content added in 8A.

---

## Data migrations

- `ensurePrayerCourseContentReset()` — 7A
- `ensureDailyPrayersOverviewRemoved()` — 7B
- Notes schema unchanged; no mass storage wipe

Migration tests: `prayer_course_content_reset_7a_test.dart`, `prayer_overview_debug_cleanup_7b_test.dart`

---

## Performance and accessibility (8A scope)

- No full-page rebuild every second on home countdown (Listenable scoped to card).
- TalkBack / 45 min Huawei soak: **NOT VERIFIED** in CI.
- Minimum tap targets: add-note tooltip added; general 48dp audit **partial**.

---

## Offline

- Book chapters: **works** (assets).
- Sabr topic: ru JSON local; others show unavailable.
- Prayer: adhan_dart fallback when official network fails (tested).
- Notes: **works** offline (SQLite).

---

## Build pipeline (8A final)

```text
flutter clean          ✓
flutter pub get        ✓
flutter gen-l10n       ✓
dart format .          ✓
flutter analyze        ✓ (1 info)
flutter test           ✓ 237 passed
flutter build apk --debug    ✓
flutter build apk --release  ✓
```

---

## Release blockers (store / device — not content)

1. Huawei notification soak test
2. Production keystore / Play signing
3. Optional: align NDK to 27.0.12077973

---

## Related reports

| Document | Purpose |
|----------|---------|
| [RELEASE_POLISH_BASELINE_8A.md](RELEASE_POLISH_BASELINE_8A.md) | Toolchain baseline |
| [USER_FLOW_MAP_8A.md](USER_FLOW_MAP_8A.md) | Routes and flows |
| [CURRENT_CONTENT_INVENTORY_8A.md](CURRENT_CONTENT_INVENTORY_8A.md) | Content readiness |
| [BOOK_NOTE_CRASH_FIX_7C.md](BOOK_NOTE_CRASH_FIX_7C.md) | Note crash root cause |
| [PRAYER_NOTIFICATION_DEVICE_DIAGNOSTICS_6M.md](PRAYER_NOTIFICATION_DEVICE_DIAGNOSTICS_6M.md) | Notification diagnostics |

---

## Screenshots

Existing project screenshots under `screenshots/` (stages 4a, patience, course) — not re-captured in 8A automated session.

---

## Huawei manual checklist (for user)

Install `taqwa-academy-debug-2026-07-14-8a.apk`:

1. Cold start, all 5 tabs
2. Switch tg / ru / en / uz
3. Prayer times, GPS, manual city, offline
4. Encyclopedia → chapter → add/edit/delete note
5. Topics → Sabr (ru vs tg behavior)
6. Restart app, background/lock screen
7. Nearest prayer notification if time allows

Record results in a follow-up doc or issue list.
