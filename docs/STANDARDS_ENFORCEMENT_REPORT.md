# Standards Enforcement Report — Stage 5V

> **Generated:** 2026-07-14  
> **Scope:** Tests + safe tg UI fixes; P-1…P-5 untouched

---

## Summary

| Metric | Value |
|--------|-------|
| Tests before Stage 5V | 38 |
| Tests after Stage 5V | **66** (+28) |
| `flutter analyze` | 1 warning (fixed: unused import) |
| `flutter test` | **66/66 passed** |
| `flutter build apk --debug` | **Success** |
| ARB keys changed (tg only) | **24 values** |
| JSON content changed | **0** (home.json already canonical) |
| Dart code changed | 3 files (overflow + service) |

---

## New tests

| Test file | Blocking | Notes |
|-----------|----------|-------|
| `terminology_consistency_test.dart` | **Yes** | terminology.json, user_note, tg Russianisms |
| `content_locale_consistency_test.dart` | **Yes** | home, overview, course |
| `arb_placeholder_parity_test.dart` | **Partial** | tg empty strings blocking; ru/en/uz empty legacy warning-only |
| `tajik_unicode_test.dart` | **Yes** | tg ARB + tg JSON |
| `apostrophe_consistency_test.dart` | **Partial** | en terminology blocking; uz JSON warning-only |
| `no_user_facing_text_in_dart_test.dart` | **No** | Warning-only |
| `no_cross_language_fallback_test.dart` | **Yes** | topic tg unavailable; course strict locale |

---

## Infrastructure

| Artifact | Path |
|----------|------|
| Terminology asset | `assets/standards/terminology.json` |
| Terminology service | `lib/core/standards/terminology_service.dart` |
| Test helpers | `test/support/standards_test_helpers.dart` |
| pubspec registration | `assets/standards/terminology.json` |

---

## Approved violations found & fixed (tg)

### User note terminology (`user_note`)

| Key | Before | After |
|-----|--------|-------|
| `myNotes` | Ёддоштҳо | **Қайдҳо** |
| `favoritesNotes` | Заметкаҳо | **Қайдҳо** |
| `addNote` | Ёддошт илова кунед | **Қайд илова кунед** |
| `editNote` | Таҳрир | **Таҳрири қайд** |
| `deleteNote` | Нест кардан | **Нест кардани қайд** |
| `patienceMyNotesTitle` | Ёддоштҳои ман | **Қайдҳои ман** |
| `viewAllNotes` | Ҳамаи ёддоштҳо | **Ҳамаи қайдҳо** |
| `optionalNoteLabel` | Ёддошти кӯтоҳ | **Қайди кӯтоҳ** |
| `saveReflections` | Ёддоштҳоро нигоҳ доред | **Қайдҳоро нигоҳ доред** |
| `reflectionsCount` | {count} ёддошт | **{count} қайд** |
| `reflectionDateLabel` | Сана: {date} | **Қайд аз {date}** |
| `yourReflections` | Ёддоштҳои шумо | **Қайдҳои шумо** |
| `noReflectionsYet` | Ҳанӯз ёддошт нест | **Ҳанӯз қайд нест** |
| `noReflectionsEmptyTitle` | …ёддошт нест | **…қайд нест** |
| `noReflectionsEmptyMessage` | …ёддоштҳои шахсӣ… | **…қайдҳои шахсӣ…** |
| `selfReflectionTitle` | Ёддошти шахсӣ | **Қайди шахсӣ** |
| `myReflections` | Ёддоштҳои тафаккур | **Қайдҳои тафаккур** |
| `editReflection` | Таҳрири ёддошт | **Таҳрири қайд** |
| `deleteReflection` | Нест кардани ёддошт | **Нест кардани қайд** |
| `deleteReflectionMessage` | Ин ёддошт… | **Ин қайд…** |

### Other tg leaks

| Key | Before | After |
|-----|--------|-------|
| `sectionHubTitle` | Раздел | **Бахш** |
| `learningSearchHint` | материалҳо | **маводҳо** |
| `patiencePathInfoBlock` | реаксияи | **вокуниши** |
| `patiencePathBenefits` | реаксияҳои | **вокунишҳои** |
| `patienceReadingTakeawayText` | реаксияи | **вокуниши** |

### Left unchanged by context

| Key / pattern | Why |
|---------------|-----|
| `save` → «Сабт кунед» | Save action — not user note noun |
| `importantNote` → «Қайдҳои муҳим» | Editorial important-note block |
| `marked`, `homeMarkedDays`, `alreadyMarkedToday` | Record/mark verb «қайд шуд» |
| `practiceObserveWhatToDo` | Verb «Қайд кунед» = to record observations |
| Religious «ёди Аллоҳ» in `home.json` quotes | Not user-note UI |
| `continueToPractice` → «худсанҷӣ» | Reflection path — not generic note |
| `startSelfReflection` → «худсанҷӣ» | Deliberate virtue term |

---

## Remaining violations (not fixed — by design)

| Area | Status |
|------|--------|
| Witr / pillar / fard-wajib / ayah / sunnah skip wording | **REQUIRES_RELIGIOUS_REVIEW** (P-1…P-5) |
| Encyclopedia tg fallback | **LEGACY** allowlist |
| ru/en/uz empty ARB strings (~patience keys) | **LEGACY** — warning-only |
| uz ASCII apostrophe in JSON | **LEGACY** — warning-only |
| `encyclopedia_character` not in locale sync tests | **LEGACY** until migration |

---

## Overflow fix (Мавзӯъҳо tab)

| Change | File |
|--------|------|
| Removed fixed card height | `development_screen.dart` |
| `IntrinsicHeight` row layout | `development_screen.dart` |
| `mainAxisSize: min`, title 3 lines, description 4 lines | `development_widgets.dart` |

Cards now grow vertically; text not shortened.

---

## requiresReligiousReview (diagnostic)

`witr`, `wajib`, `pillar_of_prayer`, `quran_translation` — reported in tests, **do not block CI**.

---

## Recommended next stage (5G — after approval)

1. Scholar closure P-1…P-5  
2. uz → ru → en ARB editorial pass (same keys as tg)  
3. Tighten uz apostrophe test after JSON editorial pass  
4. Implement encyclopedia migration plan  
5. Sabr 4-locale topic migration  

*End of Standards Enforcement Report*
