# User-Facing Text in Dart — Report

> **Stage:** 5V (warning-only scan)  
> **Generated:** 2026-07-14

## Method

`test/no_user_facing_text_in_dart_test.dart` scans `lib/**/*.dart` for suspect `Text(...)`, `label:`, `title:` patterns that do not use `AppLocalizations` / `l10n`.

**Status:** Warning-only — test always passes; violations printed to console.

## Findings (4 suspect lines)

| File | Line | Note |
|------|------|------|
| `patience_path_screen.dart` | 482 | `label: Text(strings.practiceTitle(...))` — uses `DevelopmentStrings` → ARB |
| `daily_prayers_widgets.dart` | 246 | `label: Text(link.buttonLabel)` — content from JSON |
| `learning_content_screen.dart` | 568 | `label: Text(...)` — dynamic lesson label |
| `learning_resource_contents_screen.dart` | 487 | `label: Text(actionLabel)` — localized action |

## Assessment

None are hardcoded Russian/Tajik literals. They pass through localization or content layers. **No migration required in Stage 5V.**

## Next step (Stage 5G+)

- Tighten scanner to flag only string **literals** with Cyrillic/Latin alphabet
- Allowlist `strings.*`, `l10n.*`, `AppLocalizations`
