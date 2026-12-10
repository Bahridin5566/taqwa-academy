# Terminology Guide — Taqwa Academy

> **Status:** Normative (Stage 5B)  
> **Version:** 1.0  
> **Machine-readable:** [terminology.json](../assets/standards/terminology.json)  
> **Related:** [EDITORIAL_GUIDE.md](./EDITORIAL_GUIDE.md) · [ISLAMIC_CONTENT_STYLE_GUIDE.md](./ISLAMIC_CONTENT_STYLE_GUIDE.md) · [TERMINOLOGY_INVENTORY.md](./TERMINOLOGY_INVENTORY.md) · [DECISIONS_PENDING.md](./DECISIONS_PENDING.md)

Central terminology dictionary for tg / ru / en / uz. Each locale must sound natural — **literal translation is forbidden** (APPROVED).

---

## Status legend

| Status | Meaning |
|--------|---------|
| **APPROVED** | Canonical form — use in new/revised content |
| **EDITORIALLY_APPROVED** | Linguistic distinction (e.g. ахлоқ vs хулқ) |
| **REQUIRES_RELIGIOUS_REVIEW** | Spelling may be listed; legal/theological use not enforced |
| **PENDING_ARCHITECTURE** | CI/tests not wired |
| **LEGACY** | Exists in old content only |

---

## Master term table

| Concept ID | Arabic / source | tg | ru | en | uz | Status | Context notes |
|------------|-----------------|----|----|----|-----|--------|---------------|
| `allah` | الله | **Аллоҳ** | **Аллах** | **Allah** | **Alloh** | APPROVED | Never translate |
| `messenger` | رسول الله ﷺ | **Расули Худо ﷺ** | **Посланник Аллаха ﷺ** | **Messenger of Allah ﷺ** | **Rasululloh ﷺ** | APPROVED | ﷺ on first mention |
| `quran` | القرآن | **Қуръон** | **Коран** | **Qur'an** | **Qur'on** | APPROVED | Ayah text → `quran_translation` |
| `sunnah` | السنة | **Суннат** | **сунна** | **Sunnah** | **sunnat** | APPROVED | General tradition |
| `hadith` | الحديث | **ҳадис** | **хадис** | **hadith** | **hadis** | APPROVED | |
| `islam` | الإسلام | **Ислом** | **Ислам** | **Islam** | **Islom** | APPROVED | |
| `iman` | الإيمان | **имон** | **иман** | **iman** | **imon** | APPROVED | |
| `aqidah` | العقيدة | **ақида** | **акыда** | **aqidah** | **aqida** | APPROVED | |
| `taqwa` | التقوى | **такво** | **таква** | **taqwa** | **taqvo** | APPROVED | Brand name |
| `ihsan` | الإحسان | **ихсон** | **ихсан** | **ihsan** | **ihson** | APPROVED | |
| `akhlaq` | الأخلاق | **Ахлоқ** | **ахлоқ** | **character** | **axloq** | EDITORIALLY_APPROVED | Section / direction |
| `khulq` | الخلق | **Хулқ** | **нрав** | **character trait** | **xulq** | EDITORIALLY_APPROVED | Moral quality — not section label |
| `nafs` | النفس | **нафс** | **нафс** | **nafs** | **nafs** | APPROVED | |
| `qalb` | القلب | **қалб** | **сердце** | **qalb** | **qalb** | APPROVED | |
| `fard` | فرض | **фарз** | **фард** | **Fard** | **farz** | APPROVED | Spelling only |
| `wajib` | واجب | **воҷиб** | **ваджиб** | **Wajib** | **vojib** | REQUIRES_RELIGIOUS_REVIEW | Legal distinction vs fard |
| `sunnah_muakkadah` | سنة مؤكدة | **суннати муаккада** | **сунна муаккада** | **Sunnah Mu'akkadah** | **sunnati muakkada** | APPROVED | |
| `sunnah_ghayr_muakkadah` | سنة غير مؤكدة | **суннати ғайри муаккада** | **сунна гайр муаккада** | **Sunnah Ghayr Mu'akkadah** | **sunnati g'ayri muakkada** | APPROVED | Typography locked; skipping wording = religious review |
| `nafl` | نفل | **нафл** | **нафль** | **Nafl** | **nafl** | APPROVED | |
| `witr` | وتر | **витр** | **витр** | **Witr** | **Vitr** | REQUIRES_RELIGIOUS_REVIEW | Do not harmonize overview vs course |
| `rakah` | ركعة | **ракат** | **ракаат** | **rak'ah** | **rakat** | APPROVED | |
| `hanafi_madhhab` | المذهب الحنفي | **мазҳаби ҳанафӣ** | **ханафитский мазхаб** | **Hanafi school** | **hanafiy mazhab** | EDITORIALLY_APPROVED | en: madhhab in metadata only |
| `taharah` | الطهارة | **таҳорат** | **тахарат** | **taharah** | **tahorat** | APPROVED | |
| `wudu` | الوضوء | **вузу** | **вуду** | **wudu** | **tahorat** | APPROVED | uz: tahorat = ablution context |
| `ghusl` | الغسل | **ғусл** | **гусль** | **ghusl** | **g'usl** | APPROVED | |
| `niyyah` | النية | **нийат** | **нийат** | **niyyah** | **niyat** | APPROVED | |
| `khushu` | الخشوع | **хушӯъ** | **хушу** | **khushu** | **xushu** | APPROVED | |
| `tawbah` | التوبة | **тавба** | **тавба** | **tawbah** | **tavba** | APPROVED | |
| `ikhlas` | الإخلاص | **ихлос** | **ихлас** | **ikhlas** | **ixlos** | APPROVED | |
| `sabr` | الصبر | **Сабр** | **сабр** | **sabr** | **Sabr** | APPROVED | |
| `shukr` | الشكر | **шукр** | **шукр** | **shukr** | **shukr** | APPROVED | |
| `tawakkul` | التوكل | **таваккул** | **таваккуль** | **tawakkul** | **tawakkul** | APPROVED | |
| `rida` | الرضا | **Ризо** | **ризо** | **rida** | **rizo** | APPROVED | |
| `hilm` | الحلم | **Ҳилм** | **хильм** | **hilm** | **hilm** | APPROVED | |
| `riya` | الرياء | **риё** | **рийа** | **riya** | **riyo** | APPROVED | |
| `kibr` | الكبر | **кибр** | **кибр** | **kibr** | **kibr** | APPROVED | |
| `hasad` | الحسد | **ҳасад** | **хасад** | **hasad** | **hasad** | APPROVED | |
| `dhikr` | الذكر | **зикр** | **зикр** | **dhikr** | **zikr** | APPROVED | |
| `dua` | الدعاء | **дуо** | **дуа** | **du'a** | **duo** | APPROVED | |
| `user_note` | — | **Қайд / Қайдҳо** | **Заметка / Заметки** | **Note / Notes** | **Qayd / Qaydlar** | EDITORIALLY_APPROVED | User note UI; not «Ёддошт» / «Сабт» |
| `prayer_fajr` | الفجر | **Бомдод** | **Фаджр** | **Fajr** | **Bomdod** | APPROVED | |
| `prayer_dhuhr` | الظهر | **Пешин** | **Зухр** | **Dhuhr** | **Peshin** | APPROVED | |
| `prayer_asr` | العصر | **Аср** | **Аср** | **Asr** | **Asr** | APPROVED | |
| `prayer_maghrib` | المغرب | **Шом** | **Магриб** | **Maghrib** | **Shom** | APPROVED | |
| `prayer_isha` | العشاء | **Хуфтан** | **Иша** | **Isha** | **Xufton** | APPROVED | |

Full allowed/forbidden variants: [terminology.json](../assets/standards/terminology.json).

---

## Terms requiring religious review

Do **not** enforce in live content until `religiousReviewStatus: approved`:

| Concept ID | Issue |
|------------|-------|
| `witr` | Overview vs course legal category — [DECISIONS_PENDING.md](./DECISIONS_PENDING.md) P-1 |
| `wajib` | Juristic distinction from `fard` — P-4 |
| `pillar_of_prayer` | столп религии / pillar of Islam — P-2 |
| `quran_translation` | No canonical four-locale ayah set — P-3 |
| `sunnah_ghayr_muakkadah` (wording) | Consequences of omitting — typography is APPROVED |

```json
"religiousReviewStatus": "pending",
"terminologyNotes": "REQUIRES_RELIGIOUS_REVIEW: witr"
```

---

## Usage rules

1. Look up **conceptId** in [terminology.json](../assets/standards/terminology.json) before writing.
2. **UI (ARB):** tg master → independent edit per locale.
3. **Educational JSON:** ru master → independent edit per locale.
4. Do not invent transliterations; add to terminology.json first.
5. **No mass replace** of live content in Stage 5B.

---

## Enforcement

| Artifact | Status |
|----------|--------|
| [terminology.json](../assets/standards/terminology.json) | **APPROVED** — created Stage 5B |
| `test/terminology_consistency_test.dart` | **PENDING_ARCHITECTURE** — see [FUTURE_TESTS_SPEC.md](./FUTURE_TESTS_SPEC.md) |
| pubspec asset registration | **PENDING_ARCHITECTURE** |

---

## Cross-reference

Historical variants: [TERMINOLOGY_INVENTORY.md](./TERMINOLOGY_INVENTORY.md).

*End of Terminology Guide v1.0*
