# Prayer Notifications — Validation (Stage 6G)

**Date:** 2026-07-14  
**Scope:** Local notifications at the start of each obligatory prayer time.

---

## Architecture

```
PrayerScheduleOrchestrator
        ↓
DailyPrayerSchedule / PrayerTimeEntry.instantUtc  (final displayed time)
        ↓
PrayerNotificationPlanner.plan()
        ↓
PrayerNotificationService.reschedule()  →  flutter_local_notifications
```

**Single source of truth:** notification times are read from `PrayerTimeEntry.instantUtc` in the cached schedule — the same entries shown on HomeScreen and PrayerTimesScreen. No separate adhan calculation for notifications.

Final instant already includes:
- official or astronomical base time
- regional offset (Tajikistan)
- user adjustment

The planner subtracts only the user-selected **reminder offset** (0 / 5 / 10 / 15 minutes before), never re-applies regional or personal adjustments.

---

## Permissions

| Platform | Behavior |
|----------|----------|
| Android | `POST_NOTIFICATIONS` requested only when user enables master switch |
| iOS | Plugin permission requested only on enable |
| Denied | Master switch reverts; “Open app settings” button shown |
| Not used | `SCHEDULE_EXACT_ALARM`, background location |

---

## Scheduling policy

| Rule | Implementation |
|------|----------------|
| Prayers notified | Fajr, Dhuhr, Asr, Maghrib, Isha only |
| Not notified | Sunrise, makruh boundaries |
| Horizon | 7 days |
| Mode | `AndroidScheduleMode.inexactAllowWhileIdle` |
| Default | All notifications **off** until user opts in |
| Unique ID | `PrayerNotificationIds.forDateAndPrayer(date, prayer)` |
| Cancel scope | Deterministic IDs for 7-day window only (not `cancelAll()`) |
| Timezone | Location timezone (`Asia/Dushanbe`, etc.), not device TZ |

---

## Reschedule triggers

Notifications are rescheduled automatically when:

- Schedule refresh completes (location, region, official/cache/adhan change)
- User adjustments change
- Notification settings change
- App locale changes
- App resumes on a new calendar day (location TZ)
- Cold start with saved location

---

## Source consistency

| Scenario | Notification source |
|----------|---------------------|
| Official network | `officialNetwork` metadata |
| Official cache (offline) | Same cached schedule as UI |
| Adhan fallback | `astronomical` |
| Official becomes available later | Old IDs cancelled; new official times scheduled |

Debug records (`ScheduledPrayerNotification`) store: date, prayer, source, official instant, regional offset, user adjustment, final time, notification ID.

---

## Regional and personal adjustments

Example (Isfara, Asr):

- Official Dushanbe Asr: 17:59  
- Regional −7: 17:52  
- User +3: **17:55** → notification scheduled at 17:55  

If user resets adjustment, reschedule cancels ID for that date+prayer and replans at 17:52.

---

## Midnight / Murghob

- Isha and next-day Fajr use separate date keys and notification IDs.
- Murghob −20 min: notification uses shifted `instantUtc`; calendar date remains correct (verified in unit tests).

---

## Localization

| Key | tg | ru | en | uz |
|-----|----|----|----|-----|
| Title | Вақти намоз | Время намаза | Prayer Time | Namoz vaqti |
| Body | `prayerNotificationBodyTemplate` | same pattern | same | same |
| Term | Огоҳӣ | Уведомление | Notification | Bildirishnoma |

Prayer names reuse existing `prayerName*` l10n keys.

---

## Settings UI

- Master switch (off by default)
- Per-prayer enable + offset dropdown (“At prayer time” default)
- System permission status
- Open settings (when denied)
- Test notification (immediate show, ID 99999)
- Debug: planned count (debug builds only)

---

## Tests

**Unit:** `test/features/prayer_times/prayer_notification_test.dart` — 14+ planner/ID tests covering worship-only, adjustments, offsets, Murghob, midnight, duplicates, astronomical metadata.

**Full suite:** run `flutter test`.

---

## Manual verification checklist

1. Enable notifications + grant permission  
2. Tap “Test notification” → single immediate notification  
3. Enable all five prayers → planner shows 5×7 max entries (debug)  
4. Change adjustment → reschedule on save  
5. Change region Dushanbe ↔ Isfara → reschedule  
6. Disable Asr → Asr not in plan  
7. App restart → no duplicate IDs (deterministic cancel+schedule)  
8. Offline with official cache → same times as UI  

---

## Known limitations

1. **Inexact scheduling:** Android/iOS may deliver 1–10 minutes late (disclosed in settings).
2. **Emulator:** notification delivery timing varies; use test button for immediate verification.
3. **No full adhan audio** in MVP — standard notification sound only.
4. **Permission permanently denied:** user must open system settings manually.

---

*Stage 6G complete. Prayer calculation logic unchanged.*
