# Decisions — Taqwa Academy

> **Status:** Stage 5B — approved decisions locked; religious items remain open  
> **Version:** 1.0  
> **Related:** [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) · [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) · [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md) · [CONTENT_CONTRIBUTING.md](./CONTENT_CONTRIBUTING.md) · [CONTENT_RESOURCE_REGISTRY.md](./CONTENT_RESOURCE_REGISTRY.md) · [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) · [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md)

---

## Status legend

| Status | Meaning |
|--------|---------|
| **APPROVED** | Locked normative rule — apply in new work |
| **EDITORIALLY_APPROVED** | Editorial / linguistic rule — no scholar sign-off required |
| **REQUIRES_RELIGIOUS_REVIEW** | Do not enforce in user-facing fiqh until scholar approval |
| **PENDING_ARCHITECTURE** | Agreed direction; implementation (code, loader, pubspec) not done |
| **LEGACY** | Current runtime behavior; scheduled for removal after migration |

---

## Approved decisions (Stage 5B)

### 1. Master language policy — **APPROVED**

| Layer | Rule |
|-------|------|
| **UI (ARB)** | **tg** is the current source editorial version for interface strings |
| **New educational content** | **ru** is the working master text for authoring |
| **Per locale** | Each locale undergoes **independent** language editing |
| **Translation** | **Literal translation is forbidden** |
| **Future metadata** | Every resource must declare **`sourceLocale`** (field not yet in all JSON — **PENDING_ARCHITECTURE**) |

**Effective immediately for:** new ARB keys (tg first), new lessons/topics (ru master → 4-locale edit).

**Does not retroactively change:** existing tg course manifests, RU-only `sabr.json`, pending religious text.

---

### 2. Ахлоқ / хулқ — **EDITORIALLY_APPROVED**

| Term (tg) | Use for | Do not substitute |
|-----------|---------|-------------------|
| **Ахлоқ** | Direction, discipline, section, program area («направление Ахлоқ») | Individual trait names |
| **Хулқ** | A specific moral quality or a person's character («хулқи нек», «хулқи бад») | Section / nav labels |

**Rule:** Contextual distinction — **not interchangeable**.

**Machine-readable:** `akhlaq` and `khulq` as separate concept IDs in [terminology.json](../assets/standards/terminology.json).

---

### 3. English Hanafi label — **EDITORIALLY_APPROVED**

| Context | Form |
|---------|------|
| User-facing UI, beginner lessons | **Hanafi school** |
| Metadata, `sources[]`, academic citations | **Hanafi madhhab** (allowed) |

---

### 4. Canonical typography — **APPROVED**

| Concept ID | tg | ru | en | uz |
|------------|----|----|----|-----|
| `sunnah_ghayr_muakkadah` | суннати ғайри муаккада | сунна гайр муаккада | Sunnah Ghayr Mu'akkadah | sunnati g'ayri muakkada |

No hyphen in en; spaced words. Apostrophe forms as above.

*Note:* Pedagogical wording about **omitting** this sunnah remains **REQUIRES_RELIGIOUS_REVIEW**.

---

### 5. Locale fallback — **APPROVED** (runtime = **LEGACY**)

| Rule | Status |
|------|--------|
| **No cross-language fallback** for published content | APPROVED |
| Encyclopedia `assets/book/chapters/` fallback | **LEGACY** — remove after migration |
| Missing translation → show **locale unavailable** | APPROVED (**PENDING_ARCHITECTURE** in loader) |
| New books / topics / courses | Must not declare fallback paths |

See [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §2 (Encyclopedia).

---

### 6. Test requirements — **APPROVED**

| Resource kind | Tests |
|---------------|-------|
| Full **educational topic** (`development_topics`) | **Required** — load, IDs, key terminology |
| **Reference article** (e.g. overview page) | Optional unless `metadata.testsRequired: true` |
| **Book** | At book or **chapter** level per `metadata` |
| **Course** | Per **module** structure (existing consistency test pattern) |
| Requirement flag | Declared in resource **`metadata`** |

Specification: [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md) — tests **not implemented** in Stage 5B.

---

### 7. Topic vs book chapter — **APPROVED**

| Type | Role |
|------|------|
| **`topic`** | Standalone Academy material (`development_topics/`) |
| **`bookChapter`** | Chapter within author's book structure (`encyclopedia_character` / legacy chapters) |
| **Linking** | Topic may reference book chapters as `relatedResourceIds` / `encyclopediaChapterId` |
| **Duplication** | Topic must **not** auto-duplicate chapter body |

See [CONTENT_MIGRATION_PLANS.md](./CONTENT_MIGRATION_PLANS.md) §1 (Sabr).

---

## Summary — approved

| # | Topic | Status |
|---|-------|--------|
| 1 | Master language (tg UI, ru content) | **APPROVED** |
| 2 | Ахлоқ / хулқ | **EDITORIALLY_APPROVED** |
| 3 | en Hanafi school / madhhab | **EDITORIALLY_APPROVED** |
| 4 | Sunnah Ghayr Mu'akkadah typography | **APPROVED** |
| 5 | No cross-locale fallback | **APPROVED** (encyclopedia fallback = **LEGACY**) |
| 6 | Test policy | **APPROVED** |
| 7 | Topic vs bookChapter | **APPROVED** |

---

## Still pending — religious & translation

Do **not** harmonize content until scholar / translation council sign-off.

### P-1. Canonical Witr formulation — **REQUIRES_RELIGIOUS_REVIEW**

| Variant | Location |
|---------|----------|
| Wajib / воҷиб / vojib | `prayer_daily_overview/content.json` |
| Lesser obligation / вуҷуби камтар | `lessons/004_five_daily_prayers.json` |

**Action:** Freeze changes. `witr` in [terminology.json](../assets/standards/terminology.json) → `requiresReligiousReview`.

---

### P-2. «Prayer is a pillar of religion» — **REQUIRES_RELIGIOUS_REVIEW**

Variants: столп религии / столп Ислама / pillar of religion / pillar of Islam / din ustuni / Islom ustuni in `002_importance_of_prayer.json`.

**Action:** No mass replace. Add `pillar_of_prayer` concept when scholar approves.

---

### P-3. Canonical Qur'an translations (4 locales) — **REQUIRES_RELIGIOUS_REVIEW**

No named translation edition locked. `sourceVerificationStatus: pending` on several resources.

**Action:** Future `ayahs.json` registry — **PENDING_ARCHITECTURE**.

---

### P-4. Legal distinction fard / wajib — **REQUIRES_RELIGIOUS_REVIEW**

Spelling approved; **juristic difference** for beginners not locked.

**Action:** `wajib` in terminology.json → `requiresReligiousReview` for legal-definition context.

---

### P-5. Other REQUIRES_RELIGIOUS_REVIEW strings

- Formulations about **skipping sunnah** (not typography)
- Any fiqh block with `religiousReviewStatus: pending` in live JSON
- Overview Witr sections while P-1 open

---

## Pending architecture (non-religious)

| Item | Notes |
|------|-------|
| `sourceLocale` field on all resources | Approved policy; not yet in all manifests |
| Loader: enforce `allowLocaleFallback: false` | Code change deferred |
| `assets/standards/terminology.json` in pubspec / CI | File created; wiring deferred |
| Future test suite | Spec only — [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md) |
| `DevelopmentCatalog` decoupling | New topics still need Dart today |

---

*End of Decisions v1.0 (Stage 5B)*
