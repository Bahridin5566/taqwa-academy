# Prayer Times — Official Provider Validation (Stage 6F)

**Date:** 2026-07-14  
**Scope:** Manual verification + policy hardening (no new features)  
**Official source:** POST `https://shuroiulamo.tj/tj/namaz/ntime` (`fmonth` / `fyear`)  
**Base city:** Dushanbe (`Asia/Dushanbe`)

---

## 1. Summary

Stage 6F verified the official → cache → adhan chain for Tajikistan and hardened source policy:

| Area | Result |
|------|--------|
| Cross-month cache misuse | **Fixed** — July cache no longer applies to August dates |
| Per-day fallback | **Implemented** — missing month/date uses adhan for that day only |
| User adjustments | **Fixed** — official and personal times stored separately |
| Unpublished month (`no`) | **Verified** — no replay of previous month; adhan for missing dates |
| Regional offsets | **Verified** — Dushanbe, Isfara, Khujand, Bokhtar |
| Ayni | **Verified** — excluded from auto-selection |
| Tests | **124/124 passed** (+10 policy tests) |
| Emulator cold start | **Done** — fresh APK install on `emulator-5554` |

---

## 2. Official reference — Dushanbe (14.07.2026)

Live fetch from shuroiulamo.tj on 2026-07-14:

| Prayer | Official (Dushanbe) | App (unit test + builder) | Match |
|--------|---------------------|---------------------------|-------|
| Fajr | 03:36 | 03:36 | ✅ |
| Sunrise | 05:08 | 05:08 | ✅ |
| Dhuhr | 12:40 | 12:40 | ✅ |
| Asr | 17:59 | 17:59 | ✅ |
| Maghrib | 20:00 | 20:00 | ✅ |
| Isha | 21:30 | 21:30 | ✅ |

**Metadata (Dushanbe):**

- `source`: `officialNetwork` or `officialCache`
- `baseCity`: Dushanbe
- `regionId`: `dushanbe`
- `offsetMinutes`: 0
- `timezone`: Asia/Dushanbe

---

## 3. Regional tables (14.07.2026)

Formula: `regional = Dushanbe official + offsetMinutes`

### Isfara (−7)

| Prayer | Dushanbe | Offset | Isfara | Verified |
|--------|----------|--------|--------|----------|
| Fajr | 03:36 | −7 | 03:29 | ✅ |
| Sunrise | 05:08 | −7 | 05:01 | ✅ |
| Dhuhr | 12:40 | −7 | 12:33 | ✅ |
| Asr | 17:59 | −7 | 17:52 | ✅ |
| Maghrib | 20:00 | −7 | 19:53 | ✅ |
| Isha | 21:30 | −7 | 21:23 | ✅ |

### Khujand (−3)

| Prayer | Dushanbe | Offset | Khujand | Verified |
|--------|----------|--------|---------|----------|
| Fajr | 03:36 | −3 | 03:33 | ✅ |
| Sunrise | 05:08 | −3 | 05:05 | ✅ |
| Dhuhr | 12:40 | −3 | 12:37 | ✅ |
| Asr | 17:59 | −3 | 17:56 | ✅ |
| Maghrib | 20:00 | −3 | 19:57 | ✅ |
| Isha | 21:30 | −3 | 21:27 | ✅ |

### Bokhtar (+4)

| Prayer | Dushanbe | Offset | Bokhtar | Verified |
|--------|----------|--------|---------|----------|
| Fajr | 03:36 | +4 | 03:40 | ✅ |
| Sunrise | 05:08 | +4 | 05:12 | ✅ |
| Dhuhr | 12:40 | +4 | 12:44 | ✅ |
| Asr | 17:59 | +4 | 18:03 | ✅ |
| Maghrib | 20:00 | +4 | 20:04 | ✅ |
| Isha | 21:30 | +4 | 21:34 | ✅ |

---

## 4. Source scenarios

| Scenario | Expected | Verified |
|----------|----------|----------|
| Online → network success | `officialNetwork`, month cached | ✅ unit + emulator |
| Offline → cached month | `officialCache` | ✅ unit test |
| Offline → no cache | `astronomical` (adhan) | ✅ unit test |
| July cache, query Aug 1 | adhan only (not July table) | ✅ **fixed + tested** |
| July cache, Jul 31–Aug 1 range | Jul 31 official, Aug 1 adhan | ✅ hybrid test |
| Server `no` for month | no cache write; adhan for dates | ✅ unit test |
| Unpublished date in range | per-date adhan + UI message | ✅ **fixed** |

---

## 5. Distance thresholds

| Distance | Policy | Verified |
|----------|--------|----------|
| ≤ 30 km | Auto-apply region | ✅ unit test |
| 30–80 km | `approximateRegion = true` | ✅ unit test |
| > 80 km | Requires confirmation; else adhan | ✅ unit test |

**Emulator note:** GPS mock coordinates for all three distance bands were not automated (emulator default location ≠ Tajikistan). Logic is covered by `TajikistanNearestRegionResolver` tests. Manual GPS simulation remains optional follow-up.

---

## 6. Ayni status (separate)

| Check | Status |
|-------|--------|
| Auto offset (+1/−1) | **Not applied** |
| `requiresSourceVerification` | ✅ |
| In `selectableRegions` | **No** |
| Nearest-region search | **Excluded** |
| Exact geocoder label | Requires confirmation |
| Fallback | adhan or manual confirmed city |

**Open:** Source text lists Ayni under “later than Dushanbe” but shows −1 minute. Sign not guessed pending official clarification.

---

## 7. User adjustment policy (fixed)

| Rule | Implementation |
|------|----------------|
| Official time stored separately | `PrayerTimeEntry.officialInstantUtc` |
| User adjustment stored separately | `PrayerTimeEntry.adjustmentMinutes` |
| Final time | `instantUtc = official + adjustment` |
| Default adjustments | 0 |
| Source label when adjusted | `prayerSourceOfficialWithAdjustments` |
| Detail breakdown | Official / personal / final per prayer row |

Example (Maghrib, Dushanbe, user +3):

- Official: 20:00
- Personal: +3 min
- Final: 20:03

---

## 8. Month boundary / midnight

| Check | Result |
|-------|--------|
| July cache cannot serve August 1 | ✅ fixed |
| Isha start after midnight in table | ✅ preserved (21:30) |
| Murghob −20 does not shift calendar day | ✅ isha 21:30 → 21:10, date stays 14 |
| Fajr next day / prayer state | Covered by existing `PrayerStateResolver` tests |

---

## 9. Bugs found and fixed in 6F

1. **`calendar ??= calendars.first`** — violated cross-month policy; removed.
2. **Partial official 30-day cache** — days without official month now filled with per-day adhan.
3. **Adjustments ignored on official path** — now applied on top of official instants.
4. **Misleading “official + adjustments applied”** — separate labels and per-prayer breakdown.
5. **Cache-miss snapshot ignored user adjustments** — now uses saved adjustments.
6. **Missing per-date unavailable message** — `prayerSourceOfficialDateUnavailable` on detail screen.

---

## 10. Tests added (6F policy group)

1. Cannot use cache from another month  
2. Cannot use cache without needed date  
3. Regional offset in Asia/Dushanbe  
4. Offset does not change calendar date wrongly  
5. Official and adjusted time stored separately  
6. Bokhtar +4 on all prayers  
7. Hybrid range marks missing official dates  
8. 24-hour format HH:mm  
9. Fallback message matches astronomical source  

**Full suite:** 124 tests passed.

---

## 11. Emulator verification

**Device:** `emulator-5554` (Pixel 7, Android 16)  
**Procedure:**

1. `adb uninstall com.taqwaacademy.app`
2. Fresh `app-debug.apk` install
3. `flutter run -d emulator-5554 --no-hot` (cold start)

**Screenshots:** `docs/screenshots/6f/`

| File | Content |
|------|---------|
| `01_home_cold_start.png` | Fresh install, no location |
| `02_location_screen.png` | Location picker |
| `03_regions_list.png` | Official regions list |
| `04_home_dushanbe.png` | Home after Dushanbe selection |
| `05_dushanbe_detail_retry.png` | Prayer detail screen |
| `06_isfara_detail.png` | Prayer detail (region change attempt) |

**Limitation:** Full pixel-perfect time comparison on emulator depends on device date/network; unit tests with live July 2026 HTML are the authoritative time match evidence.

---

## 12. Localization (tg / ru / en / uz)

| String | tg | ru | en | uz |
|--------|----|----|----|-----|
| Official source | ✅ | ✅ | ✅ | ✅ |
| Date unavailable | ✅ | ✅ | ✅ | ✅ |
| Official + adjustments | ✅ | ✅ | ✅ | ✅ |
| Per-prayer breakdown | ✅ | ✅ | ✅ | ✅ |
| Region names from registry | ✅ | ✅ | ✅ | ✅ |
| HH:mm format | ✅ | ✅ | ✅ | ✅ |

---

## 13. Open questions

1. **August 2026** — shuroiulamo may return `no`; app correctly falls back to adhan per date.
2. **Ayni** — awaiting authoritative sign confirmation from Маркази Исломӣ.
3. **Emulator GPS bands** — distance-threshold UI screenshots need mocked Tajikistan coordinates.
4. **HTML parser fragility** — monitor shuroiulamo markup changes.

---

## 14. Checks run

```text
dart format .
flutter analyze   → 0 errors (2 pre-existing info)
flutter test      → 124/124
flutter build apk --debug → OK
flutter run -d emulator-5554 --no-hot → OK
```

---

*Stage 6F complete. No new features added — policy fixes and verification only.*
