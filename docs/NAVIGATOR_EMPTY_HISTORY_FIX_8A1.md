# Navigator empty history fix — Stage 8A.1

Date: 2026-07-14  
Severity: **P1** (red screen on Huawei after idle)

## Exact scenario

1. Launch the app on a physical Huawei device.
2. Open another tab or a nested screen (Learning → book → chapter, Topics → Sabr, Prayer Times, etc.).
3. Leave the app in background / idle for some time (or lock the screen).
4. Return to the app.
5. Tap **Главная** (Home) in the bottom navigation.
6. Red screen appears; bottom navigation remains visible.

### Assertion

```
'package:flutter/src/widgets/navigator.dart':
Failed assertion:
line 5860 pos 12:
'_history.isNotEmpty': is not true
```

This assertion is in `NavigatorState.build()` (Flutter 3.29.3):

```dart
assert(_history.isNotEmpty);
```

So the crash is not from `popUntil` itself — it is from **rebuilding a nested tab `Navigator` whose route history is already empty**.

## Which Navigator became empty

**A nested tab `Navigator` inside `MainShell`’s `IndexedStack`** (one of the five tab navigators: Home / Topics / Learning / My / Settings).

The shell `Scaffold` and `NavigationBar` stay mounted (they are outside the broken navigator), which matches the report: red body + visible bottom nav.

Most often this was the **currently (or previously) active tab navigator** after an unsafe `pop()` removed its **root** route. Switching to Home then forced that (or another) empty navigator to paint via `IndexedStack`.

## Root cause

In `main_shell.dart`, each tab used:

```dart
NavigatorPopHandler<void>(
  enabled: _currentIndex == index,
  onPopWithResult: (result) {
    navigatorKey.currentState?.pop(); // UNSAFE
  },
  child: TabNavigator(...),
);
```

`Navigator.pop()` **does not** check `canPop()`. On a single-route stack it **removes the root route** and leaves `_history` empty.

`NavigatorPopHandler` keeps internal `_canPop` state from `NavigationNotification`. After idle / lifecycle / stale notifications on Huawei, that flag can remain `false` even when the nested navigator is already at its root. The next system back (or an equivalent pop invocation) then calls `onPopWithResult` → `pop()` → **root deleted**.

Flutter’s own nested-nav example uses `maybePop()`, not `pop()`.

### Call that deleted the last route

```
NavigatorPopHandler.onPopWithResult
  → navigatorKey.currentState?.pop()
  → NavigatorState.pop() on a 1-route stack
  → root route removed (history empty)
  → later setState / tab change rebuilds Navigator
  → NavigatorState.build() asserts _history.isNotEmpty
```

Immediate `pop()` may blank the tab body without asserting; the red screen appears on the next rebuild (e.g. tapping **Главная**), which matches the Huawei report.

Secondary risk (same family): re-tapping the active tab called `popUntil((route) => route.isFirst)` without a prior `canPop` guard (safe when history is non-empty; now guarded anyway).

Lifecycle `resumed` only refreshed prayer times and did **not** navigate — that path was not the deleter, but returning from background made the stale PopScope state more likely.

## Fix

### Tab selection

- Other tab → only change `currentIndex` (stacks preserved in `IndexedStack`).
- Same tab → `resetTabToRoot` only if `canPop` is true.
- Concurrent selection guarded with `_isNavigating`.

### Nested pop handler

```dart
onPopWithResult: (_) => _tabs.popActiveTabSafely();
// internally: if (!navigator.canPop()) return; else navigator.pop();
```

### System Back (`PopScope` on shell)

1. `maybePop` active tab.
2. Else switch to Home.
3. Else `SystemNavigator.pop()` (exit).

### Lifecycle

On `resumed`: prayer refresh only — **no** pop / push / tab switch.

### Keys

`List.generate(5, …)` remains a **State field** (created once, never in `build`).

## Files changed

| File | Change |
|------|--------|
| `lib/core/navigation/tab_navigation_controller.dart` | **New** — safe tab/back/pop helpers + debug logs |
| `lib/app/shell/main_shell.dart` | Use controller; safe nested pop; shell `PopScope`; lifecycle note |
| `test/navigator_empty_history_8a1_test.dart` | **New** — regression + empty-history reproduction |
| `docs/NAVIGATOR_EMPTY_HISTORY_FIX_8A1.md` | This document |

## Tests added

Widget tests covering:

- Root route present on each tab
- Tab switches preserve stacks
- Re-select active tab → root
- Re-select root → no crash
- 20 rapid switches
- Back nested / non-home / home
- Unsafe `pop()` at root reproduces assertion; safe path does not
- Pause → resume preserves stack
- Stable navigator keys
- Learning → nested → pause → resume → Home
- Stale nested pop at root ignored

## Verification commands

```bash
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-8a1.apk`

## Huawei checklist (manual)

- [ ] Open each tab + nested screen
- [ ] Background 10+ minutes / lock / unlock → Home
- [ ] Rapid tab switching
- [ ] System Back from nested and from roots
- [ ] Book note sheet → background → Home
- [ ] Locale change → Home
- [ ] Prayer Times → Home  
Expected: **no red screen**

## Emulator / automated result

Widget harness (IndexedStack + nested navigators) reproduced:

1. `pop()` at root blanks the tab (`root` gone).
2. Switching tabs / tapping Home rebuilds → `_history.isNotEmpty` assertion.

After the fix, the same lifecycle regression test passes with no exception.

Full suite: **259 tests passed**. Analyze: info-only (no errors). Debug APK built.

Physical Huawei checklist remains manual (see above).
