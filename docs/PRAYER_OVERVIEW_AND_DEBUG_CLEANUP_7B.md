# Prayer overview and notification debug cleanup — Stage 7B

**Date:** 2026-07-14  
**APK:** `release/test/taqwa-academy-debug-2026-07-14-7b.apk`

## Goal

Remove temporary notification diagnostics and the legacy «Пять ежедневных намазов» /
`daily_prayers_overview` material. Do **not** create a replacement «О намазе» topic yet.

## UI removed

| Removed element | Location |
|-----------------|----------|
| «Notification diagnostics (6M)» button | Prayer settings (debug) |
| «Проверить уведомление» / test notification button | Prayer settings |
| Debug planned-count line | Prayer settings |
| «Панҷ намози ҳаррӯза» / Five daily prayers button | Prayer times screen |
| `FiveDailyPrayersScreen` | Route `/home/five-daily-prayers` |
| `PrayerNotificationDebugScreen` | Entire file deleted |

## Notification internals preserved

- `PrayerNotificationService.reschedule()` serial queue
- UTC future-time filter in `PrayerNotificationPlanner`
- `planDetailed()` / `lastDiagnostics` / debug console logs (`PrayerTimesDebugLog`)
- `pendingNotificationRequests()` after schedule (internal)
- Stable `PrayerNotificationIds.forDateAndPrayer()`
- Android manifest receivers (`ScheduledNotificationReceiver`, boot receiver)
- Real `zonedSchedule()` for five worship prayers
- User notification settings (master switch, per-prayer toggles, offsets)

## Removed notification test APIs

- `showTestNotification()`
- `scheduleDebugNotificationIn2Minutes()`
- `scheduleAsrDebugCopy()`
- `refreshPendingDiagnostics()` (UI-only consumer removed)
- Test IDs `99997`–`99999`

## Content and code removed

### Assets (4 locales)

- `assets/content/{tg,ru,en,uz}/prayer_daily_overview/` (manifest, content, quiz)

### Dart files deleted

- `lib/features/home/data/daily_prayers_overview_service.dart`
- `lib/features/home/domain/daily_prayers_overview.dart`
- `lib/features/home/presentation/screens/five_daily_prayers_screen.dart`
- `lib/features/home/presentation/widgets/daily_prayers_widgets.dart`
- `lib/features/prayer_times/presentation/screens/prayer_notification_debug_screen.dart`
- `test/daily_prayers_overview_test.dart`

### Routes and dependencies

- `AppRoutes.fiveDailyPrayers` removed
- `main_shell.dart` route case removed
- `DailyPrayersOverviewService` removed from `AppDependencies`

## Progress migration

`LearningProgressRepository.ensureDailyPrayersOverviewRemoved()` (one-time):

- Clears saved progress for `daily_prayers_overview`
- Called on app bootstrap alongside 7A prayer course reset

## Localization removed (all 4 ARB)

- `fiveDailyPrayersTitle`, `fiveDailyPrayersComingSoon`
- `prayerOpenFiveDailyPrayers`
- `prayerNotificationTest`, `prayerNotificationTestBody`
- `prayerNotificationDebugScheduled`

## Not created

- No «О намазе» screen, card, or placeholder

## Tests

`test/prayer_overview_debug_cleanup_7b_test.dart` (11 cases) + updated suite.

## Verification

| Check | Result |
|-------|--------|
| `flutter gen-l10n` | OK |
| `dart format .` | OK |
| `flutter analyze` | OK (1 pre-existing info) |
| `flutter test` | **209 passed** |
| APK | `release/test/taqwa-academy-debug-2026-07-14-7b.apk` |

Screenshots: capture on device — notification settings (no debug buttons) and prayer times (location + settings only).
