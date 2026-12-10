# Content Migration Plans — Taqwa Academy

> **Status:** Documented only (Stage 5B) — **do not execute** until explicit approval  
> **Version:** 1.0  
> **Related:** [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) · [CONTENT_RESOURCE_REGISTRY.md](./CONTENT_RESOURCE_REGISTRY.md) · [CONTENT_CONTRIBUTING.md](./CONTENT_CONTRIBUTING.md)

---

## Plan 1 — Sabr (patience)

### Goal

Unify Sabr representation without losing progress IDs or duplicating book chapter body.

### Canonical assignments (approved)

| Artifact | Type | Role |
|----------|------|------|
| `assets/content/{locale}/development_topics/sabr.json` | **topic** | Canonical educational article |
| `assets/book/chapters/05-sabr.json` | **bookChapter** | Encyclopedia chapter (author's book) |
| `lib/l10n/app_*.arb` (patience* keys) | **UI shell** | Screens, buttons, short prompts only |
| `DevelopmentCatalog.goalDevelopPatience` path | **UI flow** | Interactive path — unchanged IDs |

### Source locale

- **topic master:** `ru` (`sabr.json` today)
- **UI master:** `tg` (ARB)
- **Target:** 4 locales for topic (`tg`, `ru`, `en`, `uz`)

### Phases (not executed)

#### Phase 1 — Metadata & links

1. Add to topic JSON (all locales when created):
   - `schemaVersion: 1`
   - `sourceLocale: "ru"`
   - `relatedChapterIds: ["05-sabr"]`
   - `encyclopediaChapterId: "05-sabr"` (matches `DevelopmentCatalog.patienceChapterId`)
2. Keep `lessonId: develop_patience` and `DevelopmentCatalog.goalDevelopPatience` unchanged.

#### Phase 2 — Locale files

1. Keep `ru/development_topics/sabr.json` as master.
2. Create `tg/en/uz/development_topics/sabr.json` via independent language edit (not literal MT).
3. Set `translationStatus: reviewed` per locale after edit.
4. Keep `religiousReviewStatus: pending` until scholar sign-off.

#### Phase 3 — ARB slim-down (**PENDING_ARCHITECTURE**)

1. **Do not move** in Stage 5B.
2. Future: migrate long educational strings from ARB (`patienceWhatIsSabrBody`, life examples, etc.) into topic JSON blocks.
3. ARB retains: nav, step labels, button text, short reflection prompts.

#### Phase 4 — Book chapter

1. **Do not delete** `05-sabr.json`.
2. Topic links to chapter as related/source — no auto-sync of body text.
3. Legacy chapter remains **bookChapter** until encyclopedia migration copies it to `content/{locale}/encyclopedia_character/lessons/05-sabr.json`.

### Progress preservation

| Data | ID to keep |
|------|------------|
| Development path | `DevelopmentCatalog.goalDevelopPatience` |
| Topic study | `develop_patience` / `sabr` content file |
| Encyclopedia progress | `05-sabr` chapter ID |
| Path steps | `patience_step_1` … `patience_step_6` |
| Practices | `pause_before_response`, etc. |

### Success criteria

- [ ] Topic loads in 4 locales (or locale-unavailable for missing)
- [ ] No duplicate long-form body between topic and ARB
- [ ] `05-sabr` still opens from encyclopedia with same chapterId
- [ ] `topic_study_test.dart` extended per [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md)
- [ ] `religiousReviewStatus` unchanged until scholar review

---

## Plan 2 — Encyclopedia (`encyclopedia_character`)

### Goal

Remove **LEGACY** cross-language fallback; provide real per-locale bodies or explicit unavailable state.

### Current state

| Aspect | Today |
|--------|-------|
| Manifests | 4 locales (`tg/ru/en/uz`) — `schemaVersion: 1` |
| Chapter bodies in `content/` | **None** (`lessons/` empty) |
| Bodies served | `assets/book/chapters/*.json` (**tg only**) via `fallbackItemsDirectory` |
| Effect | ru/en/uz users read **Tajik** text |

### Target state

| Aspect | Target |
|--------|--------|
| Bodies | `assets/content/{locale}/encyclopedia_character/lessons/{chapterId}.json` |
| `sourceLocale` | `tg` for migrated chapters (historical author language) |
| `availableLocales` | Listed per chapter in index when partial |
| Missing locale | **Locale unavailable** — no tg fallback |
| Fallback path | **Removed** from manifest after migration complete |

### Phases (not executed)

#### Phase 1 — Inventory

1. List all chapters in `assets/book/chapters/` (22 files + intro/conclusion).
2. Map to `lessons.json` index entries per locale manifest.
3. Register in [CONTENT_RESOURCE_REGISTRY.md](./CONTENT_RESOURCE_REGISTRY.md).

#### Phase 2 — tg migration (first)

1. Copy `assets/book/chapters/{file}.json` → `assets/content/tg/encyclopedia_character/lessons/{file}.json`.
2. Add review metadata to each chapter.
3. Verify loader reads `content/itemsDirectory` before fallback.
4. Run UI check — tg users unchanged.

#### Phase 3 — Translations

1. Per chapter: independent ru/en/uz edit from tg (or ru for fiqh-heavy — per resource `sourceLocale`).
2. Mark `translationStatus` per locale.
3. No mixed-language paragraphs.

#### Phase 4 — Fallback removal

1. When all published chapters have bodies for a locale OR explicit unavailable:
   - Remove `content.fallbackItemsDirectory` from manifest.
2. Delete dependency on `assets/book/chapters/` (**LEGACY** removal).
3. Keep `assets/book/meta.json` / `index.json` removal as separate cleanup (**PENDING_ARCHITECTURE**).

### Progress & notes preservation

| Data | Rule |
|------|------|
| `chapterId` | Keep `05-sabr`, `12-hilm`, etc. — same strings as today |
| `LearningProgress` | Keyed by `resourceId` + position — do not rename |
| User notes | Repository keys unchanged |
| `DevelopmentCatalog.patienceChapterId` | Stays `05-sabr` |

### Metadata template (per chapter, future)

```json
{
  "sourceLocale": "tg",
  "availableLocales": ["tg"],
  "contentReviewStatus": "draft",
  "translationStatus": "draft",
  "religiousReviewStatus": "pending"
}
```

Expand `availableLocales` as translations ship.

### Success criteria

- [ ] No loader path serves tg text when user selects ru/en/uz
- [ ] `no cross-language fallback` test passes ([FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md))
- [ ] `fallbackItemsDirectory` removed from all manifests
- [ ] Chapter IDs and user progress unchanged

---

*End of Content Migration Plans v1.0*
