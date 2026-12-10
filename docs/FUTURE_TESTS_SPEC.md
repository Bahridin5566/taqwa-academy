# Future Tests Specification — Taqwa Academy

> **Status:** Specification only (Stage 5B) — **no test files created**  
> **Version:** 1.0  
> **Related:** [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) · [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) · [assets/standards/terminology.json](../assets/standards/terminology.json)

Approved test policy: [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) §6.

---

## 1. Terminology consistency

**File:** `test/terminology_consistency_test.dart`

- Load `assets/standards/terminology.json`.
- For each term with `status: approved` or `editoriallyApproved`, scan configured paths (`assets/content/`, `lib/l10n/`) for **forbiddenVariants**.
- Report file path + conceptId on violation.
- Opt-in allowlist for **LEGACY** files until migration complete.

---

## 2. Forbidden variants

**File:** `test/terminology_forbidden_variants_test.dart`

- Subset of §1 focused on high-risk terms: prayer names, Allah, Messenger ﷺ, `witr` (when approved).
- Fail CI on new occurrences of forbidden forms in touched files (git diff mode optional).

---

## 3. Locale completeness

**File:** `test/locale_completeness_test.dart`

- Per resource in [CONTENT_RESOURCE_REGISTRY.md](./CONTENT_RESOURCE_REGISTRY.md):
  - If `metadata.availableLocales` or four-locale policy applies, assert file exists OR `locale unavailable` handling documented.
- Flag resources with manifest in 4 locales but body only in 1 (encyclopedia).

---

## 4. ARB placeholder parity

**File:** `test/arb_placeholder_parity_test.dart`

- All `app_{tg,ru,en,uz}.arb` share identical keys.
- Placeholders `{count}`, `{percent}`, `{current}`, etc. identical across locales per key.
- No empty strings.

---

## 5. Apostrophe validation (en / uz)

**File:** `test/apostrophe_validation_test.dart`

- en: consistent `'` vs `'` in Mu'akkadah, du'a, etc. per terminology.json.
- uz: Latin `O‘` / `G‘` (Uzbek letters) vs ASCII apostrophe misuse in content JSON.

---

## 6. Tajik Unicode validation

**File:** `test/tajik_unicode_validation_test.dart`

- tg content: required letters `ғ`, `ӯ`, `ҳ`, `қ`, `ҷ` where terminology dictates.
- Detect Russian/Cyrillic leakage in tg ARB (`sectionHubTitle: "Раздел"` class of bugs).
- Detect Latin leakage in tg educational JSON bodies.

---

## 7. Resource schema validation

**File:** `test/resource_schema_validation_test.dart`

- Validate manifests against Topic/Book/Course Template v1 ([CONTENT_CONTRIBUTING.md](./CONTENT_CONTRIBUTING.md)).
- `schemaVersion` present and recognized.
- Required metadata fields when `metadata.testsRequired: true`.

*Depends on JSON Schema files — **PENDING_ARCHITECTURE**.*

---

## 8. No user-facing text in Dart

**File:** `test/no_user_facing_dart_strings_test.dart`

- Scan `lib/` for hardcoded user-visible Cyrillic/Latin sentences outside `app_localizations` and debug.
- Allowlist: `settings_screen` language names until moved to ARB.

---

## 9. No cross-language fallback

**File:** `test/no_cross_language_fallback_test.dart`

- Integration: set locale `ru`, load encyclopedia chapter — body must not contain tg-only markers if ru body missing (expect unavailable, not tg text).
- Assert manifests for new resources lack `fallbackItemsDirectory`.

*Requires loader enforcement — **PENDING_ARCHITECTURE**.*

---

## 10. Duplicate content representation detection

**File:** `test/duplicate_content_representation_test.dart`

- Registry-driven: for virtues with topic + bookChapter + ARB (e.g. Sabr), assert long-form text is not duplicated verbatim across layers.
- Warn on identical paragraphs between `development_topics/sabr.json` and `05-sabr.json` above similarity threshold.

---

## Implementation order (proposed)

| Priority | Test | Depends on |
|----------|------|------------|
| 1 | ARB placeholder parity | — |
| 2 | Terminology consistency | terminology.json |
| 3 | Tajik Unicode / leakage | terminology.json |
| 4 | Locale completeness | CONTENT_RESOURCE_REGISTRY |
| 5 | No cross-language fallback | Loader change |
| 6 | Schema validation | JSON Schema |
| 7 | Duplicate representation | Sabr migration |

---

*End of Future Tests Spec v1.0*
