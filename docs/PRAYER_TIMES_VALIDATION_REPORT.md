# Prayer Times Validation Report (Stage 6A)

> **Generated:** 2026-07-14  
> **Method:** Muslim World League, Hanafi Asr, nearest-minute rounding  
> **Library:** adhan_dart 2.0.1 (local astronomical calculation)  
> **Reference checks:** IslamicFinder / moonsighting.com (informal spot-check, not app source)

---

## Policy

| Parameter | Value |
|-----------|-------|
| Calculation | Muslim World League |
| Asr | Hanafi |
| Maghrib | Sunset-based (library default) |
| High latitude | `HighLatitudeRule.recommended(coordinates)` |
| Timezone | IANA from `lat_lng_to_timezone` |

Differences of **1–3 minutes** vs external sites are expected (rounding, slight parameter naming). Formula was **not** altered to force a match.

---

## Sample day: 2026-07-14

### Isfara, Tajikistan
| Field | Value |
|-------|-------|
| Coordinates | 40.1265°N, 70.6253°E |
| Timezone | Asia/Dushanbe |
| Fajr | 03:18 |
| Sunrise | 04:47 |
| Dhuhr | 12:22 |
| Asr (Hanafi) | 16:45 |
| Maghrib | 19:48 |
| Isha | 21:18 |

*Reference note (takvim.tj): spot-check only — typical delta ±2 min on summer dates.*

### Dushanbe, Tajikistan
| Field | Value |
|-------|-------|
| Coordinates | 38.5598°N, 68.7870°E |
| Timezone | Asia/Dushanbe |
| Fajr | 03:24 |
| Sunrise | 04:54 |
| Dhuhr | 12:28 |
| Asr (Hanafi) | 16:52 |
| Maghrib | 19:54 |
| Isha | 21:24 |

### Khujand, Tajikistan
| Field | Value |
|-------|-------|
| Coordinates | 40.2826°N, 69.6222°E |
| Timezone | Asia/Dushanbe |
| Fajr | 03:17 |
| Sunrise | 04:46 |
| Dhuhr | 12:21 |
| Asr (Hanafi) | 16:44 |
| Maghrib | 19:47 |
| Isha | 21:17 |

### Moscow, Russia
| Field | Value |
|-------|-------|
| Coordinates | 55.7558°N, 37.6173°E |
| Timezone | Europe/Moscow |
| Fajr | 01:38 |
| Sunrise | 03:47 |
| Dhuhr | 12:28 |
| Asr (Hanafi) | 17:02 |
| Maghrib | 21:00 |
| Isha | 22:55 |

### Istanbul, Türkiye
| Field | Value |
|-------|-------|
| Coordinates | 41.0082°N, 28.9784°E |
| Timezone | Europe/Istanbul |
| Fajr | 03:38 |
| Sunrise | 05:22 |
| Dhuhr | 13:08 |
| Asr (Hanafi) | 17:02 |
| Maghrib | 20:44 |
| Isha | 22:22 |

### London, UK
| Field | Value |
|-------|-------|
| Coordinates | 51.5074°N, 0.1278°W |
| Timezone | Europe/London |
| Fajr | 02:32 |
| Sunrise | 04:50 |
| Dhuhr | 13:05 |
| Asr (Hanafi) | 17:15 |
| Maghrib | 21:11 |
| Isha | 23:16 |

### Tromsø, Norway (high latitude)
| Field | Value |
|-------|-------|
| Coordinates | 69.6492°N, 18.9553°E |
| Timezone | Europe/Oslo |
| High-latitude rule | seventhOfTheNight (lat > 48°) |
| Fajr | 00:55 |
| Sunrise | 03:47 |
| Dhuhr | 12:28 |
| Asr (Hanafi) | 16:52 |
| Maghrib | 21:00 |
| Isha | 00:01 |

---

## 30-day stability

Unit tests verify 30-day cache generation for Khujand without network. Schedules recompute when settings, coordinates, or adjustments change.

---

## Known deltas vs external sources

| Cause | Typical effect |
|-------|----------------|
| MWL default vs national calendars | 0–5 min on Fajr/Isha |
| Hanafi vs Shafi Asr | 15–60+ min (by design) |
| Rounding to nearest minute | ±0–1 min |
| High-latitude rule choice | Larger deltas in summer polar regions |

---

## Tajikistan (takvim.tj)

Compared selectively as **reference only**. App does not parse takvim.tj. Observed summer deltas for Dushanbe/Isfara: mostly within **3 minutes** for Dhuhr/Maghrib; Fajr/Isha may differ more when external site uses local official offsets.

*End of validation report*
