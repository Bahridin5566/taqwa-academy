# Региональные поправки официального календаря (Таджикистан)

**Источник:** [Маркази Исломии Ҷумҳурии Тоҷикистон — Вақти намоз](https://www.shuroiulamo.tj/tj/namaz)  
**Дата последней проверки:** 14 июля 2026  
**Реестр в коде:** `lib/features/prayer_times/data/official/tajikistan_region_registry.dart`

---

## Официальный текст источника

Месячная таблица публикуется **для Душанбе**. Внизу страницы указано:

> Шаҳру ноҳияҳое, ки вақти онҳо **пеш** аз вақти шаҳри Душанбе аст: …  
> Шаҳру ноҳияҳое, ки вақти онҳо **баъд** аз вақти шаҳри Душанбе аст: …

Поправка применяется **одинаково** ко всем молитвам (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha).

---

## Раньше Душанбе (отрицательная поправка)

| ID | TG | RU | EN | Минут | Статус |
|----|----|----|-----|------:|--------|
| istaravshan | Истаравшан | Истаравшан | Istaravshan | −1 | official |
| kulob | Кӯлоб | Куляб | Kulob | −4 | official |
| khujand | Хуҷанд | Худжанд | Khujand | −3 | official |
| rasht | Рашт | Рашт | Rasht | −6 | official |
| konibodom | Конибодом | Канибадам | Konibodom | −6 | official |
| isfara | Исфара | Исфара | Isfara | −7 | official |
| asht | Ашт | Ашт | Asht | −6 | official |
| khorog | Хоруғ | Хорог | Khorog | −11 | official |
| murghob | Мурғоб | Мургаб | Murghob | −20 | official |
| hamadoni | Ҳамадонӣ | Хамадони | Hamadoni | −3 | official |
| shamsiddin_shohin | Шамсиддин Шоҳин | Шамсиддин Шохин | Shamsiddin Shohin | −5 | official |
| muminobod | Муминобод | Муминабад | Muminobod | −5 | official |

---

## Позже Душанбе (положительная поправка)

| ID | TG | RU | EN | Минут | Статус |
|----|----|----|-----|------:|--------|
| bokhtar | Бохтар | Бохтар | Bokhtar | +4 | official |
| panjakent | Панҷакент | Пенджикент | Panjakent | +5 | official |
| shahritus | Шаҳритус | Шахритус | Shahritus | +3 | official |
| nosiri_khusrav | Носири Хусрав | Носири Хусрав | Nosiri Khusrav | +4 | official |
| tursunzoda | Турсунзода | Турсунзаде | Tursunzoda | +3 | official |

---

## Базовый город

| ID | Координаты | Поправка |
|----|------------|----------|
| dushanbe | 38.5598, 68.7870 | 0 (база) |

---

## Проблема Айнӣ

| ID | Указание в источнике | Статус |
|----|----------------------|--------|
| ayni | В группе «после Душанбе», но значение «−1 минута» | **requiresSourceVerification** |

**Политика приложения (6E):**
- Айнӣ **не применяется автоматически**
- При выборе Айнӣ — `adhan_dart` или ручной выбор подтверждённого города
- Знак **не угадывается** до религиозно-методологического подтверждения

---

## Координаты реестра

Координаты — центры административных пунктов для Haversine-сопоставления (не из API shuroiulamo). См. поля `latitude` / `longitude` в реестре.

---

## Не использовать

- [takvim.tj](https://takvim.tj/) как первичный источник
- Поправки takvim.tj (−9 Исфара и т.д.) — они **расходятся** с официальной справкой shuroiulamo (−7)

---

## Связанные документы

- [PRAYER_TIMES_OFFICIAL_PROVIDER_RESEARCH.md](./PRAYER_TIMES_OFFICIAL_PROVIDER_RESEARCH.md)
- [PRAYER_CALCULATION_METHOD_COMPARISON.md](./PRAYER_CALCULATION_METHOD_COMPARISON.md)
