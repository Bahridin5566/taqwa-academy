# Prayer notification device diagnostics — Stage 6M

**Date:** 2026-07-14  
**APK:** `release/test/taqwa-academy-debug-2026-07-14-6m.apk`  
**Target device:** Huawei tablet (manual APK install)

## Problem statement

Asr notification did not appear at prayer time despite:

- POST_NOTIFICATIONS granted
- Master switch on, Asr enabled, mode «В начале времени»
- Android background / battery settings reviewed
- Immediate test notification (`show()`) works

## Root cause (code, evidenced)

### 1. Missing Android manifest receivers (critical)

The app manifest contained only `POST_NOTIFICATIONS`. It did **not** declare the
`flutter_local_notifications` broadcast receivers required for **scheduled**
notifications:

- `ScheduledNotificationReceiver`
- `ScheduledNotificationBootReceiver` (+ `RECEIVE_BOOT_COMPLETED`)
- `ActionBroadcastReceiver`

Without `ScheduledNotificationReceiver`, `zonedSchedule()` can register alarms
that the plugin never delivers when the app is backgrounded or closed.
Immediate `show()` still works — which matches the observed symptom.

**Fix:** Added receivers and `RECEIVE_BOOT_COMPLETED` / `VIBRATE` to
`android/app/src/main/AndroidManifest.xml` (aligned with plugin v19.5.0 example).

### 2. Reschedule race (secondary)

Multiple triggers (`cold start`, `locale change`, `refresh`, `app resume`,
settings save) could call `reschedule()` concurrently. A late `cancel` could
wipe notifications scheduled by an earlier pass.

**Fix:** Serial queue on `PrayerNotificationService.reschedule()`; plan → cancel
→ schedule → `pendingNotificationRequests()` in one atomic pass.

### 3. Future-time filter (hardening)

Planner compared `TZDateTime` with `nowLocal`. Replaced with UTC comparison on
`scheduledUtc.isAfter(nowUtc)` using `entry.instantUtc` (minus notification
offset only — no double regional/user adjustment).

## Asr diagnostic (expected after fix, Isfara/Dushanbe)

| Field | Expected |
|-------|----------|
| Location TZ | `Asia/Dushanbe` |
| Asr displayed local | `17:59` (official July 2026) |
| Schedule path | `PrayerTimeEntry.instantUtc` → `TZDateTime.from(instantUtc, Asia/Dushanbe)` → `zonedSchedule()` |
| Notification ID | `PrayerNotificationIds.forDateAndPrayer(2026-07-14, asr)` |
| Channel | `prayer_times_v1`, `Importance.defaultImportance` |
| Android schedule mode | `inexactAllowWhileIdle` (unchanged) |

Use **Settings → Notification diagnostics (6M)** in debug builds to verify:

- Asr today: **found in planned: yes**
- After reschedule: **found in pending: yes** (on device with plugin connected)

## Debug tools added (debug build only)

1. **«Проверить запланированное уведомление через 2 минуты»** — `zonedSchedule`,
   same `channelId`, same `AndroidScheduleMode.inexactAllowWhileIdle`, id `99998`.
2. **Asr copy через 2 мин** — real Asr title/body, id `99997`.
3. **Diagnostics screen** — planned list, skip reasons, `pendingNotificationRequests`,
   timezone triple (device / location / schedule), channel info, Asr block.

## Physical Huawei test protocol

### Test A — app closed, screen locked

1. Open app → Settings → Notification diagnostics (6M).
2. Tap «Проверить запланированное уведомление через 2 минуты».
3. Confirm id `99998` appears in **Pending**.
4. Force-close app, lock screen.
5. Wait **≥ 15 minutes** (`inexactAllowWhileIdle` window).
6. Record: delivered / not, actual delay, pending after fire.

### Test B — app open

Repeat with app in foreground; note delay.

### Test C — real Asr path

Use «Asr copy через 2 мин» to validate prayer planner payload + channel + mode.

### Real Asr at 17:59

After manifest fix, open app in the morning so cold-start reschedule runs;
confirm Asr in pending before 17:59; observe delivery (allow up to ~15 min slack
with inexact mode).

## Scheduled test results (fill on device)

| Test | Pending registered | Delivered | Delay | Notes |
|------|-------------------|-----------|-------|-------|
| 2 min, app closed | _user_ | _user_ | _user_ | |
| 2 min, app open | _user_ | _user_ | _user_ | |
| Asr copy 2 min | _user_ | _user_ | _user_ | |
| Real Asr 17:59 | _user_ | _user_ | _user_ | |

## Policy unchanged

- Still using `inexactAllowWhileIdle` — no `SCHEDULE_EXACT_ALARM` in this stage.
- If pending exists, timezone correct, no code cancel, but Huawei still fails
  after 15–20 min → consider options A/B/C (inexact / exact / user choice) in a
  follow-up report.

## Code changes summary

| Area | Change |
|------|--------|
| `AndroidManifest.xml` | Receivers + boot permission |
| `PrayerNotificationPlanner` | UTC future filter, `planDetailed`, wider cancel ID range |
| `PrayerNotificationService` | Serial reschedule, pending verify, debug schedule APIs |
| `PrayerNotificationDebugScreen` | Full diagnostics UI |
| `PrayerNotificationIds` | Debug ids 99997–99998 |
| Tests | 30+ planner/service/id cases |

## Automated test results

Run: `flutter test test/features/prayer_times/prayer_notification_test.dart`

Coverage includes:

- Asr in generated records; 17:58:30 → 17:59 not skipped
- Past Asr skipped; UTC vs device TZ
- ID uniqueness 5×31; locale-independent IDs
- Official + adhan single notification per date/prayer
- Regional/user adjustment not doubled
- Parallel reschedule serialized
- Diagnostics / channel / pending row models

## Next step

Confirm on physical Huawei with this APK. Do **not** proceed to stage 7A until
scheduled notifications are verified on device.
