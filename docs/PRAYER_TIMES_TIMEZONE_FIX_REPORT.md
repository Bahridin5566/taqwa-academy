# Prayer Times Timezone Fix Report (Stage 6B)

> **Generated:** 2026-07-14  
> **Status:** Fixed — pending manual UX approval

---

## 1. Root cause (−10 hours on emulator)

**Two compounding bugs:**

| # | Bug | Effect |
|---|-----|--------|
| 1 | **Display used device timezone** — `formatTimeHm()` read `DateTime.hour` without converting to `PrayerLocation.timezoneId` | On emulator (often UTC−10 / Pacific) times appeared ~10 h behind Dushanbe |
| 2 | **Wrong adhan_dart conversion** — rebuilt `TZDateTime` from hour/minute components instead of `TZDateTime.from(adhanUtc, location)` per library docs | Additional offset errors in stored instants |

**Not the cause:** 12/24-hour device format (symptom looked like AM/PM confusion but values were genuinely shifted).

---

## 2. Files with incorrect conversion

| File | Issue |
|------|-------|
| `prayer_timezone_utils.dart` | `formatTimeHm` used raw `.hour` (device TZ) |
| `prayer_clock.dart` (initial) | `instantFromAdhanWallClock` rebuilt components |
| `daily_prayer_schedule.dart` | ISO cache without explicit UTC ms semantics |
| `prayer_countdown_view.dart` | `DateTime.now()` without `PrayerClock` |
| `prayer_time_row.dart` | Display without `timezoneId` |
| `home_prayer_time_card.dart` | Same + English geocoder labels |

---

## 3. Canonical time model (after fix)

```
adhan_dart → DateTime (UTC-initialized)
    ↓ PrayerClock.instantFromAdhanUtc()  // TZDateTime.from()
UTC instant (millisecondsSinceEpoch, isUtc: true)  ← stored in cache as timeUtcMs
    ↓ PrayerClock.formatTimeHm(instant, timezoneId)  // TZDateTime.from()
Display HH:mm in PrayerLocation.timezoneId only
```

- **Never** mix device local, raw adhan UTC components, and location TZ.
- **PrayerClock** provides testable `nowUtc` + `nowInLocation(timezoneId)`.
- **Resolver / countdown / notifications** compare absolute instants.

---

## 4. Before / after — Isfara, 14.07.2026

| Prayer | Before (buggy UI) | After (fixed) |
|--------|-------------------|---------------|
| Fajr | 17:02 | **03:02** |
| Sunrise | 19:00 | **05:00** |
| Dhuhr | 02:24 | **12:24** |
| Asr | 07:33 | **17:33** |
| Maghrib | 09:46 | **19:46** |
| Isha | 11:36 | **21:36** |

Coordinates: 40.1265°N, 70.6253°E · `Asia/Dushanbe`

---

## 5. Comparison with takvim.tj (reference only)

| Prayer | App (MWL+Hanafi) | takvim.tj | Δ |
|--------|------------------|-----------|---|
| Fajr | 03:02 | 03:27 | −25 min |
| Sunrise | 05:00 | 04:59 | +1 min |
| Dhuhr | 12:24 | 12:31 | −7 min |
| Asr (Hanafi) | 17:33 | 17:50 | −17 min |
| Maghrib | 19:46 | 19:51 | −5 min |
| Isha | 21:36 | 21:21 | +15 min |

*takvim.tj also shows makruh 19:29–19:50 — not implemented (requires religious approval).*

---

## 6. adhan_dart parameters (Isfara)

| Parameter | Value |
|-----------|-------|
| Coordinates | 40.1265, 70.6253 |
| Timezone | Asia/Dushanbe |
| Method | Muslim World League |
| Fajr angle | 18° |
| Isha angle | 17° |
| Madhhab | Hanafi (Asr) |
| Maghrib | Sunset |
| High latitude | middleOfTheNight (lat < 48°) |
| Rounding | nearest minute |
| Manual adjustments | 0 |
| Calculation date | TZDateTime in Asia/Dushanbe |

---

## 7. Unresolved differences (not bugs)

| Δ | Explanation |
|---|-------------|
| Fajr −25 min | MWL 18° vs possible local/takvim offset |
| Asr −17 min | Hanafi shadow ratio vs takvim table rounding |
| Isha +15 min | MWL isha angle vs takvim interval/angles |
| Dhuhr/Maghrib | Minor astronomical + rounding |

**No hidden offsets added** to match takvim.tj.

---

## 8. New / updated tests

`test/features/prayer_times/prayer_times_timezone_test.dart`:

- Dhuhr ~12:00 not 02:00 (device UTC)
- Cross-device timezone scenarios
- London manual selection
- Midnight Isha→Fajr
- Resolver/display consistency
- Cache `timeUtcMs` round-trip
- Isfara 14.07.2026 regression values

---

## 9. Build results

| Check | Result |
|-------|--------|
| `flutter analyze` | ✅ |
| `flutter test` | ✅ (see CI run) |
| Cache version | `prayer_times_cache_v2` (forces recalc) |

---

## 10. UI changes

- 24h `HH:mm` everywhere (location TZ, not device)
- Location labels localized (tg: Исфара • Тоҷикистон)
- Countdown: «До начала намаза {prayer}: {duration}» / tg/uz/en equivalents
- Screenshots: **pending manual capture** after hot restart on emulator

---

## 11. Requires approval before next stage

- Accept MWL vs takvim.tj deltas for Tajikistan
- Makruh-before-Maghrib boundary (not shown)
- Manual local adjustments UI (Stage after report approval)

*End of timezone fix report*
