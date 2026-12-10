# Prayer Intervals and Karaha — Validation Report (Stage 6I)

Date: 2026-07-14  
Scope: Official prayer intervals from shuroiulamo.tj, computed karaha windows, UI table, tests.

## Summary

Stage 6I adds a three-column schedule table (period / start / end), parses full official intervals from the Islamic Center of Tajikistan website, and shows computed karaha windows separately from official data.

## Intervals from official site (shuroiulamo.tj)

For Tajikistan (Dushanbe base), parser v2 reads HTML columns:

| Column | Content |
|--------|---------|
| Bomdod | Fajr start – end (end = sunrise) |
| Peshin | Dhuhr start – end |
| Asr | Asr start – end |
| Pre-Maghrib karaha | «Фурӯ рафтани офтоб, гузоридани намоз макруҳ аст» |
| Shom | Maghrib start – end |
| Khuftan | Isha start – end (may cross midnight to next Fajr) |

Regional offset is applied equally to **both** start and end of each official interval.

### Dushanbe — 14 July 2026 (official)

| Period | Start | End | Source |
|--------|-------|-----|--------|
| Fajr | 03:36 | 05:08 | Official |
| Sunrise karaha | 05:08 | 05:28 | Calculated (+20 min, requires religious review) |
| Solar zenith | 12:35 | 12:40 | Calculated (Dhuhr − 5 min, requires religious review) |
| Dhuhr | 12:40 | 17:58 | Official |
| Asr | 17:59 | 19:37 | Official |
| Pre-Maghrib karaha | 19:38 | 19:59 | Official |
| Maghrib | 20:00 | 20:40 | Official |
| Isha | 21:30 | 03:35 (+1 day) | Official |

### Isfara — 14 July 2026 (offset −7 min)

| Period | Start | End |
|--------|-------|-----|
| Fajr | 03:29 | 05:01 |
| Dhuhr | 12:33 | 17:51 |
| Asr | 17:52 | 19:30 |
| Pre-Maghrib karaha | 19:31 | 19:52 |
| Maghrib | 19:53 | 20:33 |
| Isha | 21:23 | 03:28 |

All official bounds = Dushanbe − 7 minutes. Computed karaha shifts with linked official/calculated anchors.

## App-computed intervals

| Period | Rule | Status |
|--------|------|--------|
| Sunrise karaha | Official Fajr end → + `sunriseKarahaDurationMinutes` (20) | `requiresReligiousReview` |
| Solar zenith | Dhuhr start − `solarZenithKarahaMinutes` (5) → Dhuhr start | `requiresReligiousReview` |
| Post-Fajr nafl karaha | Not shown (needs personal prayer tracker) | Deferred |
| Post-Asr nafl karaha | Not shown (needs personal tracker) | Deferred |

## Astronomical fallback (adhan_dart)

| Period | Rule |
|--------|------|
| Fajr | Fajr → Sunrise |
| Dhuhr | Dhuhr → Asr |
| Asr | Asr → Maghrib |
| Maghrib | Maghrib → Isha |
| Isha | Isha → next day Fajr |
| Pre-Maghrib karaha | **Unavailable** — UI shows localized message |
| Sunrise / zenith karaha | Calculated as above, labeled non-official |

`hanafiAsr` remains in calculation settings for adhan only; **not shown in user UI**.

## Regional offset verification

| Region | Offset | Verified |
|--------|--------|----------|
| Dushanbe | 0 | Yes (automated) |
| Isfara | −7 | Yes (automated) |
| Bokhtar | +4 | Yes (automated) |

## Midnight crossing (Isha)

Official Isha end `03:35` is stored on the **next calendar day** when end ≤ start. Automated test confirms end instant is after start instant.

## Notifications

Only five worship prayers schedule notifications. Karaha rows and sunrise are excluded. Automated test: 5 notifications per day maximum.

## Tests

Run: `flutter test test/features/prayer_times/prayer_intervals_test.dart`

Coverage includes: parser v2 ranges, official ends, pre-Maghrib karaha, regional offsets (Isfara −7, Bokhtar +4), midnight Isha, calculated karaha config, astronomical pre-Maghrib unavailable, notification exclusion, JSON cache migration.

## Device verification

| Check | Status |
|-------|--------|
| Tajik / Russian UI | Pending device |
| Dushanbe official source | Pending device |
| Isfara −7 | Pending device |
| adhan fallback | Pending device |
| No «Асри ҳанафӣ» in UI | Code removed; pending device |
| Tablet / phone | Pending device |

Screenshots: attach after physical device install.

## Unresolved religious questions

1. Final duration for sunrise karaha (currently 20 min test value).
2. Final duration for solar zenith / zavol (currently 5 min test value).
3. Whether to add post-Fajr / post-Asr nafl karaha rows with personal completion tracking.
4. Astronomical formula for pre-Maghrib karaha if official source unavailable.

## Files changed (main)

- `lib/features/prayer_times/domain/prayer_period_type.dart`
- `lib/features/prayer_times/domain/prayer_time_interval.dart`
- `lib/features/prayer_times/domain/official_day_intervals.dart`
- `lib/features/prayer_times/data/official/shuroiulamo_response_parser.dart` (v2)
- `lib/features/prayer_times/data/official/prayer_interval_schedule_builder.dart`
- `lib/features/prayer_times/presentation/widgets/prayer_schedule_table.dart`
- `lib/l10n/app_{tg,ru,en,uz}.arb`
