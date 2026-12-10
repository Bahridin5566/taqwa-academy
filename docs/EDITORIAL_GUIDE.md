# Editorial Guide — Taqwa Academy

> **Status:** Normative (Stage 5B) — editorial rules approved; religious wording pending  
> **Version:** 1.0  
> **Related:** [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) · [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md) · [CONTENT_CONTRIBUTING.md](./CONTENT_CONTRIBUTING.md) · [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) · [terminology.json](../assets/standards/terminology.json)

---

## Status legend

| Status | Applies to |
|--------|------------|
| **APPROVED** | Locked editorial rule |
| **EDITORIALLY_APPROVED** | Linguistic / UX rule (no scholar sign-off) |
| **REQUIRES_RELIGIOUS_REVIEW** | Do not enforce until scholar approval |
| **PENDING_ARCHITECTURE** | Agreed policy; code/metadata not wired |
| **LEGACY** | Current behavior only; do not replicate |

---

## 1. Purpose of this document

This guide defines the **editorial style** of Taqwa Academy for:

- user interface text (`lib/l10n/app_*.arb`);
- home and navigation copy (`assets/content/*/home/home.json`);
- educational content (`assets/content/**`).

It does **not** replace religious methodology (see [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md)) or terminology rules (see [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md)).

**Principles (APPROVED):**

- **UI master:** tg is the source editorial version for ARB.
- **Educational master:** ru is the working master text for new content.
- Each locale undergoes **independent** language editing.
- **Literal translation is forbidden.**

See [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) §1.

---

## 2. Tone of Taqwa Academy

| Quality | Required | Avoid |
|---------|----------|-------|
| Respect | Calm, dignified address to the learner | Slang, irony, mockery |
| Clarity | Plain explanations for beginners | Academic density without need |
| Humility | «According to the Hanafi school» (en UI), «scholars say» | Absolute claims without source |
| Encouragement | Gentle motivation, small steps | Fear-mongering, guilt-tripping |
| Accuracy | Distinguish fard, wajib, sunnah | Blurring legal categories |

**Brand line:** *Knowledge for Faith and Life* — educational, not sensational.

---

## 3. UI text vs educational text

| Layer | Storage | Style | Length |
|-------|---------|-------|--------|
| **UI shell** | ARB | Short, actionable, scannable | Buttons: 1–4 words; titles: 2–8 words |
| **Home / cards** | `home.json` | Inviting, concise | Titles ≤ 60 chars; subtitles ≤ 120 chars |
| **Lessons / topics** | JSON blocks | Explanatory, structured | Paragraphs 2–5 sentences; see §8 |
| **Patience path** | ARB (screens) | Reflective, second person | Full sentences allowed |

**Rules:**

- UI strings must work on small screens (Pixel-class phones).
- Educational text may be longer but must use headings and lists.
- Never put lesson body text in Dart or ARB unless it is pure UI chrome.

---

## 4. Headline rules

### 4.1 UI / section titles

- **Sentence case** preferred (tg/ru/uz); **title case** acceptable for en section labels.
- No trailing period on titles.
- Use `?` only for genuine questions (`Сабр чист?`).
- Max **2 lines** on cards; prefer 1 line.

### 4.2 Educational titles

- Lesson title: states the topic (`Омӯхтани намоз`, `Five Daily Prayers`).
- Module title: names the theme, not a full sentence.
- Avoid duplicate titles across resources unless intentional (cross-link).

### 4.3 Per locale

| Locale | Convention |
|--------|------------|
| **tg** | Literary Tajik; avoid Russian loanwords; **Қайд / Қайдҳо** for user notes (EDITORIALLY_APPROVED); **Ахлоқ** for sections, **Хулқ** for traits |
| **ru** | Standard literary Russian; «намаз» default for prayer |
| **en** | Clear international English; «Salah» in worship context, «prayer» for beginners |
| **uz** | Modern Uzbek Latin; consistent apostrophe in `O‘`, `G‘` |

---

## 5. Button rules

| Type | tg example | Pattern |
|------|------------|---------|
| Primary action | `Сабт кунед`, `Иҷро шуд` | Verb in imperative / past confirmation |
| Secondary | `Баъдӣ`, `Гузаштан` | Short navigation |
| Destructive | `Нест кардан` | Explicit consequence in dialog body, not on button |
| Progress | `Роҳро анҷом диҳед` | Verb + object |

**Do not:**

- Use vague labels (`OK`, `Далее` without context) for important actions.
- Mix languages on one button.
- Use ALL CAPS except debug strings.

---

## 6. Notifications and errors

| Type | tg pattern | Max length |
|------|------------|------------|
| Load error | `Мавод бор карда нашуд.` | One short sentence |
| Unavailable locale | Use ARB `materialLocaleUnavailable` | No technical jargon |
| Confirm reset | State data loss + question | Two sentences max |

**Tone:** Neutral, not blaming the user. No stack traces, no internal IDs.

---

## 7. Empty states

Structure: **what is missing** + **what to do next**.

| tg example | Pattern |
|------------|---------|
| `Ҳанӯз ягон ёддошт нест` | State |
| `Пас аз иҷрои машқҳо ёддоштҳои шахсии шумо дар ҳамин ҷо пайдо мешаванд.` | Guidance |

Avoid: «Ничего нет», «Пусто», «No data» without explanation.

---

## 8. Sentence and paragraph length

| Content type | Sentence | Paragraph |
|--------------|----------|-----------|
| UI | ≤ 12 words | N/A |
| Lesson intro | 12–22 words | 2–4 sentences |
| Lesson body | 15–25 words | 3–6 sentences |
| Overview page | 15–25 words | 4–6 sentences |

**Russian course (modules 1–2):** target 600–900 words per `mainText` block (existing generator rule).

Break long explanations with `section` blocks or lists.

---

## 9. List rules

- Use numbered lists for **steps** and **ordered rituals**.
- Use bullets for **examples**, **qualities**, **mistakes**.
- Parallel grammar in all items (all verbs, or all nouns).
- In UI, prefer ≤ 7 items per visible list; split if longer.

---

## 10. Quotation marks, dashes, colons, punctuation

| Element | tg | ru | en | uz |
|---------|----|----|----|-----|
| Quotation | «» | «» | " " | «» or " " |
| Dash (em) | — (space both sides) | — | — | — |
| Colon before list | : | : | : | : |
| Ellipsis | … (one character) | … | … | … |
| Percent | `{percent}%` in ARB | 50 % or 50% (consistent per doc) | 50% | 50% |

**ﷺ:** Always attach to the Prophet's title in content: `Расули Худо ﷺ`, `Messenger of Allah ﷺ`.

---

## 11. Numbers, dates, percentages, time

| Type | Rule |
|------|------|
| Prayer rak'ahs | Digits: `2`, `4`, `3` |
| Percent (ARB) | `{percent}%` — do not translate the placeholder |
| Day N of M | `Рӯзи {current} аз {total}` |
| Duration | `Тақрибан {count} дақиқа` / `Approximately {count} minutes` |
| Dates in UI | ISO in data; display localized in UI layer |
| Prayer times | Use canonical names from [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md) |

---

## 12. Naming books, courses, topics, modules

| Resource | Format |
|----------|--------|
| Book | Full title + optional subtitle in manifest |
| Course | «Намоз қадам ба қадам» style; subtitle explains audience |
| Topic | Short virtue/topic name (`Сабр`, not a full sentence) |
| Module | Theme name (`Шиносоӣ бо намоз`) |
| Lesson | Learning objective as title |

**Quotation in references:** Book/course names in «» when cited inside text.

---

## 13. Qur'an verses (editorial layer)

Full religious rules: [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md) §8.

Editorial minimum in running text:

- Name surah in locale-appropriate form.
- Translation in quotation marks or block.
- Source line separate from translation body.

**Do not** paraphrase an ayah and present it as a direct quote.

---

## 14. Hadith (editorial layer)

- Introduce with attribution intent («Расули Худо ﷺ фармуданд…»).
- Translation paragraph, then citation line on its own.
- Citation format per locale (see Islamic guide).

---

## 15. Scholar names

- First mention: full name + era if helpful (`Имоми Нававӣ (қ. ХХ)`) — optional.
- Subsequent: surname or familiar form consistent within one lesson.
- Do not modernize classical names into local nicknames.

---

## 16. Sources

Every educational block citing revelation or scholars should link to a `sources[]` entry in JSON metadata (courses/topics) or an equivalent list in overview content.

Display format at end of lesson:

```text
[Type] Title — Reference (verification status if pending)
```

---

## 17. Forbidden phrasing

| Forbidden | Reason | Alternative |
|-----------|--------|-------------|
| Takfir / «kafir» labels for users | Not our role | «Turn back to Allah in repentance» |
| «Guaranteed Paradise» for actions | Overclaim | «Allah rewards…» with source |
| Mixing languages in one sentence | Breaks trust | One locale per string |
| `Заметка` / `Ёддошт` for user note UI in tg | Wrong register | `Қайд` / `Қайдҳо` |
| «Сабт» / «Сабтҳо» as user note noun | Wrong register | `Қайд` |
| «Сабт кунед» on save button | OK | Save action — not a note label |
| «Ёддошт» for editorial memorandum | OK in `importantNote` context only | Not for user note screens |
| Presenting editorial opinion as ayah/hadith | Serious error | Label as «editorial note» |
| Machine translation without edit | Quality | Human editor per locale |

---

## 18. Bad → good examples

### Tajik (tg)

| Bad | Good |
|-----|------|
| `Тавсия медиҳем` (section header) | `Тавсияҳо` |
| `Баъд чӣ?` | `Қадами навбатӣ` |
| `Заметкаҳо` | `Қайдҳо` |
| `Ёддошт илова кунед` | `Қайд илова кунед` |
| `Раздел` | `Бахш` |
| `реаксия` | `вокуниш` |
| `материалҳо` | `маводҳо` |
| `Кори ман` (progress section) | `Пешрафти ман` |
| `Раздел` (Russian in tg ARB) | `Бахш` or `Қисм` |

### Russian (ru)

| Bad | Good |
|-----|------|
| `столп религии` / `столп Ислама` mixed in one lesson | One form per lesson (pending religious decision) |
| `мазхабу ханифи` in metadata, `ханафитского мазхаба` in body | One consistent form |

### English (en)

| Bad | Good |
|-----|------|
| `Draft.` prefix in lesson body | Remove; use metadata status |
| `pillar of religion` / `pillar of Islam` mixed | One form (pending decision) |

### Uzbek (uz)

| Bad | Good |
|-----|------|
| `sunna` in one file, `sunnat` in another | `sunnat` / `sunnati muakkada` per terminology guide |
| `Fajr` on home card, `Bomdod` in overview | Align to canonical names per resource type |

---

## 19. Editor checklist

Before marking `contentReviewStatus: reviewed`:

- [ ] Tone matches §2 for this locale
- [ ] UI vs educational layering respected (§3)
- [ ] All terms from [TERMINOLOGY_GUIDE.md](./TERMINOLOGY_GUIDE.md)
- [ ] No forbidden phrasing (§17)
- [ ] Headlines and buttons within length limits (§4–5)
- [ ] Lists parallel and scoped (§9)
- [ ] Punctuation and ﷺ correct (§10)
- [ ] Ayat/hadith meet [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md)
- [ ] `religiousReviewStatus` not set to `approved` without scholar sign-off
- [ ] Placeholders `{count}`, `{percent}`, etc. unchanged in ARB
- [ ] No Cyrillic in en/uz content; no Latin leakage in tg/ru body text
- [ ] Religious items in [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) (P-1…P-5) not silently assumed resolved
- [ ] Terms match [terminology.json](../assets/standards/terminology.json) for approved concepts

---

## Locale quick reference

| Aspect | tg | ru | en | uz |
|--------|----|----|----|-----|
| Address | шумо | вы (neutral) | you | siz |
| Prayer (general) | намоз | намаз | Salah / prayer | namoz |
| Notes (UI) | **Қайд / Қайдҳо** | Заметка / Заметки | Note / Notes | Qayd / Qaydlar |
| Character section | **Ахлоқ** | ахлоқ | character | axloq |
| Moral trait | **Хулқ** | нрав / характер | character trait | xulq |
| Hanafi (UI) | мазҳаби ҳанафӣ | ханафитский мазхаб | **Hanafi school** | hanafiy mazhab |
| Literary standard | Post–2026-07 tg pass | Scholarly-neutral | Plain international | Modern Latin Uzbek |

*End of Editorial Guide v1.0*
