# Physical Device Test Checklist — Taqwa Academy

**Build date:** 2026-07-14  
**APK:** `release/test/taqwa-academy-debug-2026-07-14.apk`  
**Package:** `com.taqwaacademy.app`  
**App version:** 1.0.0+1 (debug)

---

## Device info

| Field | Value |
|-------|-------|
| Device ID | _not connected during automated build_ |
| Model | _fill in after USB connect_ |
| Android version | _fill in_ |
| Build type | debug APK |

---

## Pre-build verification (automated 2026-07-14)

| Check | Status |
|-------|--------|
| `flutter clean` | [✓] passed |
| `flutter pub get` | [✓] passed |
| `flutter gen-l10n` | [✓] passed |
| `dart format .` | [✓] passed |
| `flutter analyze` | [✓] 0 issues |
| `flutter test` | [✓] 137/137 |
| `flutter build apk --debug` | [✓] built |
| APK copied to `release/test/` | [✓] 100.2 MB |

---

## Installation

| Check | Status |
|-------|--------|
| USB debugging enabled | [ ] not verified |
| `adb devices` shows `device` | [ ] physical phone not detected |
| `flutter install` or `adb install -r` | [ ] pending device |
| App opens without crash | [ ] not verified |

**Install command (when phone connected):**

```bash
adb devices
flutter install -d <DEVICE_ID>
# or:
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

**Signature conflict:** do not uninstall without user confirmation (local data will be lost).

---

## A. First launch

| Check | Status |
|-------|--------|
| App opens | [ ] |
| UI language correct | [ ] |
| No mixed languages | [ ] |
| No overflow (360 px) | [ ] |
| Bottom navigation works | [ ] |

---

## B. Geolocation

| Check | Status |
|-------|--------|
| Prayer times / location screen opens | [ ] |
| Location permission granted | [ ] |
| City detected correctly | [ ] |
| Tajikistan → official source shown | [ ] |
| Manual city selection works | [ ] |

---

## C. Schedule

| Check | Status |
|-------|--------|
| Time format HH:mm only | [ ] |
| City and country labels correct | [ ] |
| Dushanbe offset 0 | [ ] |
| Isfara offset −7 min | [ ] |
| Current / next prayer correct | [ ] |
| Countdown decreases | [ ] |

---

## D. Source (detail screen)

| Check | Status |
|-------|--------|
| Official calendar label | [ ] |
| Base city Dushanbe | [ ] |
| Region name | [ ] |
| Regional offset | [ ] |
| Adhan fallback message when applicable | [ ] |

---

## E. Notifications

| Check | Status |
|-------|--------|
| Settings → notifications master on | [ ] |
| System permission granted | [ ] |
| «Проверить уведомление» → one notification | [ ] |
| Title correct (tg/ru/en/uz) | [ ] |
| Prayer name in body | [ ] |
| Sunrise has no notification toggle effect | [ ] |

---

## F. Restart

| Check | Status |
|-------|--------|
| Force-close and reopen | [ ] |
| City preserved | [ ] |
| Settings preserved | [ ] |
| Schedule loads | [ ] |
| No duplicate notifications | [ ] |

---

## G. Four locales (tg / ru / en / uz)

| Check | Status |
|-------|--------|
| Prayer names | [ ] |
| City / country | [ ] |
| Notification settings | [ ] |
| Error messages | [ ] |
| HH:mm time format | [ ] |

---

## Offline

| Check | Status |
|-------|--------|
| Official cache works offline | [ ] |
| Adhan fallback when month unavailable | [ ] |

---

## Logs (during manual test)

| Check | Status |
|-------|--------|
| No FlutterError | [ ] |
| No unhandled exception | [ ] |
| No timezone / notification / parser errors | [ ] |

Command: `adb logcat | findstr /i "flutter taqwa exception error"`

---

## Defects found

| # | Area | Description | Severity |
|---|------|-------------|----------|
| — | — | _none recorded yet_ | — |

---

## Overall status

**Automated build:** [✓] ready for install  
**Physical device test:** [ ] **pending** — connect phone via USB and complete checklist above

---

*Stage 6H — build complete; manual verification on physical device required.*
