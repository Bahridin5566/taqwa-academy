# Islamic Content Style Guide — Taqwa Academy

> **Status:** Normative (Stage 5B) — methodology approved; live religious text stays pending  
> **Version:** 1.0  
> **Related:** [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) · [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) · [CONTENT_CONTRIBUTING.md](./CONTENT_CONTRIBUTING.md) · [DECISIONS_PENDING.md](./DECISIONS_PENDING.md)

Religious editorial standard for educational material.

**Critical:** Content with `religiousReviewStatus: pending` **remains pending**. Approved decisions do not retroactively approve Witr, pillar phrasing, or ayah translations.

---

## Status legend

| Status | Meaning |
|--------|---------|
| **APPROVED** | Methodology and process rules |
| **REQUIRES_RELIGIOUS_REVIEW** | Open theological wording |
| **LEGACY** | Current JSON contradictions — do not harmonize without scholar |

---

## 1. Methodological foundation

Taqwa Academy teaches **Ahl al-Sunnah wa'l-Jama'ah** perspective for a **beginner to intermediate** audience:

1. **Qur'an** — primary source
2. **Authentic Sunnah** — second source
3. **Hanafi madhhab** — default for **fiqh** (worship rulings, legal categories)
4. **Classical ethics works** — for **akhlaq** and spiritual development
5. **Editorial synthesis** — clearly labeled, never presented as revelation

When other madhhabs differ, state Hanafi view first; mention disagreement only when pedagogically necessary.

---

## 2. Qur'an as primary source

- Every major ruling or virtue claim should cite at least one ayah where appropriate.
- Translations are **human-reviewed**; machine translation is forbidden for ayat.
- **REQUIRES_RELIGIOUS_REVIEW:** canonical four-locale ayah set — [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) P-3.

---

## 3. Authentic Sunnah

- Prefer hadith from **Sahih al-Bukhari**, **Sahih Muslim**, or widely accepted collections.
- State **grading** when known (sahih, hasan) or mark `sourceVerificationStatus: pending`.
- Do not attribute words to the Prophet ﷺ without a verifiable chain reference in metadata.

---

## 4. Hanafi madhhab in fiqh

- Tag fiqh blocks: `"fiqhSchool": "hanafi"` in course/topic metadata.
- Use block type `fiqhHanafi` for rulings; prefix UI label via ARB `hanafiPosition` equivalent.
- **en user-facing:** «According to the **Hanafi school**» (EDITORIALLY_APPROVED).
- **en metadata / sources:** «Hanafi madhhab» allowed.
- tg: «Мувофиқи мазҳаби ҳанафӣ» · ru: «По мнению ханафитского мазхаба» · uz: «Hanafiy mazhabiga ko'ra».

**Do not** present Hanafi positions as the only valid Islamic view unless explicitly scoped.

---

## 5. Domains — keep separate

| Domain | Content | Source standard | Reviewer |
|--------|---------|-----------------|----------|
| **Fiqh** | Rulings, categories (fard/wajib/sunnah) | Qur'an + Sunnah + Hanafi texts | Religious scholar (Hanafi) |
| **Akhlaq** | Character program, sections (**Ахлоқ** — EDITORIALLY_APPROVED) | Qur'an + Sunnah + classical ethics | Religious + editorial |
| **Spiritual development** | Tazkiyah, inner states | Qur'an + Sunnah + scholars (Ibn al-Qayyim, al-Ghazali, etc.) | Religious + editorial |
| **Editorial notes** | Pedagogy, summaries, «remember» | Team synthesis | Content editor only |

Never label editorial synthesis as `quranEvidence` or `hadithEvidence`.

---

## 6. Prohibition: editorial opinion as revelation

**Forbidden:**

```text
Allah says in the Qur'an that Witr is wajib.  ← if this is editorial inference
The Prophet ﷺ said that missing sunnah is a sin.  ← without verified hadith ID
```

**Required:**

- Use correct block types (`mainText`, `importantNote`, `fiqhHanafi`).
- Mark pending verification in metadata.

---

## 7. Review statuses

| Field | Values | Meaning |
|-------|--------|---------|
| `authoringStatus` | `draft` · `reviewed` · `approved` | Writer / structural completeness |
| `contentReviewStatus` | `draft` · `reviewed` · `approved` | Editorial style per [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) |
| `translationStatus` | `draft` · `reviewed` · `approved` | Per-locale language quality |
| `religiousReviewStatus` | `pending` · `reviewed` · `approved` | Scholar sign-off |
| `sourceVerificationStatus` | `pending` · `verified` · `disputed` | Citations checked against sources |

**Publication rule:** User-facing «approved» content requires:

- `contentReviewStatus: reviewed` (minimum)
- `religiousReviewStatus: approved` for fiqh rulings and ayah/hadith blocks
- `translationStatus: reviewed` per locale

**Current reality (not changed by this doc):**

- `prayer_step_by_step` manifest: `contentReviewStatus: draft`
- `prayer_daily_overview`: partially `reviewed`
- `development_topics/sabr.json`: `religiousReviewStatus: pending`
- Encyclopedia bodies: no review metadata on legacy chapters

---

## 8. Qur'an verse requirements

Each `quranEvidence` block (or equivalent) must have backing metadata:

| Field | Required | Example |
|-------|----------|---------|
| Surah | Yes | `al-Baqarah` / `аль-Бақара` |
| Ayah number(s) | Yes | `2:153` |
| Translation text | Yes | In `text` field |
| Translation source | Yes in `sources[]` | «Translation per …» |
| `religiousReviewStatus` | Yes | `pending` until scholar approves wording |

**Format in body (ru example):**

```text
«О те, которые уверовали! …» (аль-Бакара, 2:153).
```

**REQUIRES_RELIGIOUS_REVIEW:** unified translation policy across tg/ru/en/uz.

---

## 9. Hadith requirements

| Field | Required |
|-------|----------|
| Collection | Yes — e.g. Sahih Muslim |
| Hadith number | Yes when available |
| Grade | Recommended — sahih/hasan |
| Translation type | Label: **meaning-based** or **literal** |

**Intro formula:**

- tg: «Расули Худо ﷺ фармуданд: …»
- ru: «Пророк Мухаммад, да благословит его Аллах и приветствует, сказал: …»
- en: «The Messenger of Allah ﷺ said: …»
- uz: «Rasululloh ﷺ aytdilar: …»

Citation line after text: `(Муслим)` / `(Sahih Muslim, №…)` / pending note.

---

## 10. Scholar quotations

- Attribute by name and era: `Имом ан-Нававӣ (қ. ХХ в.)`.
- Distinguish **direct quote** vs **paraphrase**.
- Paraphrase → `mainText` or `commentary` source type, not `hadithEvidence`.
- Verification status required for direct quotes.

---

## 11. Controversial topics

- State Hanafi view clearly.
- Use humble framing: «Some scholars hold…», «In the Hanafi school…».
- No polemics against other madhhabs or groups.
- Mark `religiousReviewStatus: pending` until scholar review.
- **REQUIRES_RELIGIOUS_REVIEW (LEGACY — do not harmonize):** Witr (P-1), fard/wajib distinction (P-4), pillar-of-prayer phrasing (P-2).

---

## 12. Hanafi formulation rules

- Use terminology from [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md).
- Explain legal terms once per module for beginners.
- When overview and course differ (e.g. Witr), **do not harmonize** — LEGACY until P-1 closed.
- Skipping sunnah: avoid categorical sin language without sourced hadith.

---

## 13. Rules for beginners

- One ruling per paragraph where possible.
- Define Arabic terms on first use.
- Use examples from daily life (family, work, patience).
- Avoid dense fiqh chains and multiple opinions in introductory lessons.
- `importantNote` blocks for «common confusion» items.

---

## 14. Prohibited content patterns

| Prohibited | Alternative |
|------------|-------------|
| Takfir | Encourage repentance and learning |
| Absolute personal fatwas («You must…») | «In the Hanafi school, …» + consult local scholar |
| Fear without hope | Balance warning with Allah's mercy |
| Guaranteed outcomes | «Allah may reward…» with source |
| Medical/legal advice disguised as fiqh | Refer to qualified professionals |

---

## 15. Quiz and assessment requirements

- Questions test **understanding**, not trick wording.
- Every quiz item must map to a lesson block ID.
- No quiz on **pending** religious rulings unless marked «under review» in UI.
- Four locales: same question IDs and answer keys (translated).

---

## 16. Religious checklist before publication

- [ ] Methodology matches §1 (Qur'an → Sunnah → Hanafi for fiqh)
- [ ] Fiqh / akhlaq / editorial layers separated (§5)
- [ ] All ayat have surah + number + source (§8)
- [ ] All hadith have collection + verification status (§9)
- [ ] No editorial text in revelation block types (§6)
- [ ] Terminology per [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md)
- [ ] `religiousReviewStatus` accurately reflects scholar sign-off (§7)
- [ ] Pending items in [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) P-1…P-5 not assumed resolved
- [ ] No takfir, absolute fatwa, or fear-mongering (§14)
- [ ] Hanafi disclaimer present on fiqh blocks (§4)

---

*End of Islamic Content Style Guide v1.0*
