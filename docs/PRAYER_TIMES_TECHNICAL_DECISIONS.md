# Prayer Times — Technical Decisions (Stage 6A)

> **Generated:** 2026-07-14  
> **Status:** Approved for MVP implementation

---

## Audit summary

| Area | Current state |
|------|----------------|
| Home prayer UI | Static `PrayerAnchorCard` from `home.json` — no live times |
| `daily_prayers_overview` | Separate educational resource; **unchanged** |
| Learning Core | No prayer calculation; **not modified** |
| Storage | `SharedPreferences` pattern in development repos |
| Geolocation | **None** |
| Notifications | **None** |
| Android permissions | Location / notifications **missing** |
| iOS Info.plist | Location / notification strings **missing** |

---

## Selected packages

| Need | Package | Version | Rationale |
|------|---------|---------|-----------|
| Prayer calculation | `adhan_dart` | ^2.0.0+ | Local astronomical calc; MWL + Hanafi Asr; adjustments; high-latitude rules; **no API**; MIT |
| Coordinates | `geolocator` | ^13.0.0 | Standard Flutter GPS; When-in-use; null-safe |
| Geocoding | `geocoding` | ^3.0.0 | Platform reverse/forward geocode; cache result locally for offline |
| Timezone from coords | `lat_lng_to_timezone` | ^0.2.0 | IANA `timezoneId` from lat/lng — independent of device TZ |
| TZ scheduling | `timezone` | ^0.10.0 | `TZDateTime` for notification scheduling |
| Notifications | `flutter_local_notifications` | ^18.0.0 | Local scheduled notifications; no exact alarm required for MVP |
| Permissions UX | `permission_handler` | ^11.0.0 | Open app settings; notification permission (Android 13+) |

**Rejected for MVP:**

| Package | Reason |
|---------|--------|
| `awqat` | Tighter coupling to native scheduling; less control over MVP policy |
| External prayer-time APIs | Violates offline / no-server requirement |
| Background location | Explicitly forbidden |

---

## Calculation policy (MVP)

| Parameter | Value |
|-----------|-------|
| Method | Muslim World League (default app setting) |
| Asr madhhab | Hanafi |
| Maghrib | Sunset (library default) |
| Rounding | Nearest minute |
| High latitude | `HighLatitudeRule.recommended(coordinates)` from adhan_dart |
| Manual adjustments | −30…+30 min per prayer (not sunrise) |
| Timezone | `PrayerLocation.timezoneId` — not device TZ when city differs |

**Not presented as the only valid method** — settings copy states it is the app default.

Future methods stored as enum string in `PrayerCalculationSettings.methodId`.

---

## Architecture

New isolated module: `lib/features/prayer_times/`  
Wired via `AppDependencies` + home tab routes only.

Does **not** register in `LearningCatalog`.

---

## Integration points

| Surface | Change |
|---------|--------|
| `HomeScreen` | Dynamic `HomePrayerTimeCard` + link to overview |
| `AppRoutes` | `prayerTimes`, `prayerLocation`, `prayerTimesSettings` |
| `main_shell.dart` | Home routes |
| `main.dart` | Notification plugin init |
| Settings | Optional entry to prayer times settings |

---

## Permissions (minimal)

**Android:** `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`, `POST_NOTIFICATIONS`  
**iOS:** `NSLocationWhenInUseUsageDescription`, notification request at enable time  
**No** background location, **no** exact alarm permission for MVP.

---

## Known limitations (MVP)

- Manual city search may need internet once; coordinates cached offline thereafter
- Notification delivery may lag 1–10 minutes (documented in UI)
- Validation vs takvim.tj is reference-only, not a data source
- Single calculation method in UI; model supports future methods

*End of technical decisions*
