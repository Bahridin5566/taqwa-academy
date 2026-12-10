# Этап 6D — Официальный провайдер времени намаза (исследование)

**Дата:** 14 июля 2026  
**Статус:** ✅ **реализовано в этапе 6E** — см. `lib/features/prayer_times/data/official/` и [TAJIKISTAN_REGION_OFFSETS.md](./TAJIKISTAN_REGION_OFFSETS.md)  
**Эталонный источник:** [Маркази Исломии Ҷумҳурии Тоҷикистон — Вақти намоз](https://www.shuroiulamo.tj/tj/namaz)

---

## 1. Краткий вывод

| Вопрос | Ответ |
|--------|-------|
| **Можно ли реализовать схему?** | **Да**, с оговорками (см. §3–§5) |
| **Есть ли публичный API?** | **Нет** JSON/XML/RSS. Есть **недокументированный AJAX-endpoint**, возвращающий HTML-фрагменты таблицы |
| **Надёжный способ без парсинга всей страницы?** | **Да** — POST на `/tj/namaz/ntime` → только строки `<tr>` (31 день месяца) |
| **Нужен ли adhan_dart как резерв?** | **Да, обязательно** — для офлайн без кэша, до публикации нового месяца, для городов вне таблицы смещений, для всех стран кроме Таджикистана |
| **Нарушит ли работу приложения?** | **Нет**, если внедрять за интерфейсом `PrayerTimeProvider` и сохранить `DailyPrayerSchedule` |

---

## 2. Результаты исследования shuroiulamo.tj

### 2.1 Что проверено

| Канал | Результат |
|-------|-----------|
| Публичный REST/JSON API | ❌ не найден |
| XML / RSS | ❌ не найден |
| `robots.txt` | ❌ 404 |
| `sitemap.xml` | не содержит endpoint намаза |
| AJAX (используется самим сайтом) | ✅ **работает** |
| GET-запросы к endpoint | ❌ возвращают `no` |
| Локали `tj` / `ru` / `en` | ✅ одинаковые данные, разный язык дня недели |

### 2.2 Единственный рабочий endpoint

Используется формой на странице [shuroiulamo.tj/tj/namaz](https://shuroiulamo.tj/tj/namaz):

```
POST https://shuroiulamo.tj/tj/namaz/ntime
Content-Type: application/x-www-form-urlencoded

fmonth=07&fyear=2026          → весь месяц (31 строка <tr>)
fmonth=07&fyear=2026&fday=15  → один день (1 строка <tr>)
```

**Поведение:**

| Ответ | Значение |
|-------|----------|
| HTML `<tr>…</tr>` | данные найдены |
| `no` | месяц/день не опубликован или неверные параметры |
| `nono` (без `fday`) | неверный месяц |

**Проверено 14.07.2026:**

| Запрос | Результат |
|--------|-----------|
| `07/2026` (без дня) | 31 строка, июль 2026 |
| `07/2026/15` | 15.07.2026: 03:37, 12:40, 17:59, 19:59, 21:30 |
| `01/2026`, `04/2026` | ✅ |
| `08/2026`, `10/2026`, `12/2026` | `no` — **ещё не опубликованы** |
| `10/2025` | ✅ (архив доступен) |

### 2.3 Формат строки (стабильный с 2014+)

```html
<tr class="today|passed|">
  <td>Сешанбе</td>           <!-- день недели -->
  <td>14.07.2026</td>        <!-- дата -->
  <td>29.01.1447</td>        <!-- хиджри -->
  <td>03:36 - 05:08</td>     <!-- Бомдод (Fajr) -->
  <td>12:40 - 17:58</td>     <!-- Пешин (Dhuhr) -->
  <td>17:59 - 19:37</td>     <!-- Аср -->
  <td>19:38 - 19:59</td>     <!-- макрух (не молитва) -->
  <td>20:00 - 20:40</td>     <!-- Шом (Maghrib) -->
  <td>21:30 - 03:35</td>     <!-- Хуфтан (Isha) -->
</tr>
```

**Маппинг в приложение** (по **началу** периода — как в этапе 6C):

| `PrayerName` | Колонка | Правило |
|--------------|---------|---------|
| `fajr` | 4 | первая часть `HH:MM - HH:MM` |
| `sunrise` | 4 | **вторая** часть (конец бомдод = восход на takvim/shuroiulamo) |
| `dhuhr` | 5 | первая часть |
| `asr` | 6 | первая часть |
| `maghrib` | 8 | первая часть |
| `isha` | 9 | первая часть |
| — | 7 | макрух — **не использовать** в MVP |

Главная страница [shuroiulamo.tj/tj](https://www.shuroiulamo.tj/tj) показывает только **5 времён** (без восхода) — встроены в HTML при рендере, отдельного API нет.

### 2.4 Региональные города

Официальная **месячная таблица — только для Душанбе**.

Внизу страницы `/tj/namaz` есть **текстовая справка** со смещениями относительно Душанбе, например:

- **Раньше Душанбе:** Исфара −7, Хуҷанд −3, Хоруғ −11, Мурғоб −20 …
- **Позже Душанбе:** Панҷакент +5, Айнӣ +1, Бохтар +4 …

> **Риск:** [takvim.tj](https://takvim.tj/) применяет **другие** групповые смещения (напр. Исфара −9, Хуҷанд −7). Для OfficialProvider источником смещений должна быть **только справка shuroiulamo**, не takvim.

**Рекомендация:** статический реестр `TajikistanCityOffset` (город → минуты от Душанбе) + fallback «ближайший известный город» или 0 для неизвестных.

### 2.5 Связь с takvim.tj

[takvim.tj](https://takvim.tj/) прямо указывает: данные взяты из Маркази исломӣ. Для приложения **первичный источник — shuroiulamo.tj**, takvim — агрегатор с 3-дневным JS-кэшем и 19 городами, не подходит для стабильной автоматизации.

---

## 3. Технические риски

| Риск | Серьёзность | Митигация |
|------|-------------|-----------|
| Endpoint недокументирован, может измениться | **Высокая** | Версионировать парсер; fixture-тесты; мониторинг `no`-ответов; резерв adhan |
| Изменение HTML-разметки | Средняя | Парсить только `<tr>/<td>`; не парсить всю страницу |
| Будущие месяцы не опубликованы заранее | **Высокая** | Кэш + adhan до появления месяца |
| Только Душанбе + смещения | Средняя | Реестр смещений; документировать погрешность для удалённых городов |
| Нет `robots.txt` / ToS для API | Низкая | 1 запрос/месяц на обновление; User-Agent с контактом проекта |
| Зависимость от интернета | Ожидаемая | Локальный кэш официального календаря |
| Определение «Таджикистан» через geocoder | Средняя | `countryName` + fallback: `timezoneId == Asia/Dushanbe` + bounding box TJ |
| Расхождение смещений shuroiulamo vs takvim | Средняя | Использовать только shuroiulamo footnote |
| Размер кэша | Низкая | ~30 дней × 6 молитв ≈ несколько КБ в JSON |

---

## 4. Ответы на обязательные вопросы

### 4.1 Можно ли реализовать такую схему?

**Да.** Цепочка для Таджикистана технически реализуема:

```
Определить TJ → POST ntime (месяц) → парсинг → смещение города → DailyPrayerSchedule
                      ↓ fail
              кэш официального календаря
                      ↓ miss
              AstronomicalProvider (adhan_dart)
```

### 4.2 Что будет при отсутствии интернета?

| Состояние | Поведение |
|-----------|-----------|
| Есть кэш официального календаря | Показать **официальные** времена из кэша (даже если месяц устарел) |
| Кэша нет (первый запуск офлайн) | **adhan_dart** |
| Кэш частичный (нет нужного месяца) | adhan для пропущенных дней, официальные — для закэшированных |

Пользователь в Таджикистане **не останется без времени** — всегда есть кэш или adhan.

### 4.3 Оптимальный срок хранения кэша

**Рекомендация: гибрид**

| Параметр | Значение |
|----------|----------|
| Гранулярность | **целый месяц** (`official_calendar_2026-07`) |
| Минимум в хранилище | текущий + предыдущий месяц (переход месяца) |
| Горизонт для UI/уведомлений | **30 дней** вперёд (как сейчас `cacheDays = 30`) |
| TTL сетевого обновления | при смене месяца **или** раз в 7 дней |
| Устаревший кэш | **всё ещё использовать** (приоритет над adhan), помечать `stale` внутренне |

**Почему не только 30 дней:** официальный источник публикуется **помесячно**; хранение по месяцам проще обновлять и отлаживать.

### 4.4 Как обновлять данные автоматически?

| Триггер | Действие |
|---------|----------|
| Запуск приложения | Если `now > lastFetch + 7d` или новый месяц → fetch текущего месяца |
| Смена локации на TJ | Fetch текущий + следующий месяц (если доступен) |
| `_refreshSchedulesInternal` | Через `PrayerScheduleOrchestrator` вместо прямого calculator |
| Фон (фаза 2, опционально) | WorkManager: 1 раз в неделю, только при Wi‑Fi/charging |

**Алгоритм fetch:**

1. `POST fmonth={current}&fyear={year}` без `fday`
2. Если `no` → попробовать предыдущий опубликованный месяц; adhan для хвоста
3. При успехе → сохранить в `OfficialCalendarCache`
4. Собрать 30-дневный `List<DailyPrayerSchedule>` с учётом смещения города

### 4.5 Нарушит ли это работу приложения?

**Нет**, при соблюдении условий:

- Выходной контракт **`DailyPrayerSchedule` + `PrayerTimeEntry`** не меняется
- UI, карточка Home, уведомления, настройки — читают тот же `PrayerTimesService.snapshot()`
- Изменения изолированы в `data/` слое: новые provider + orchestrator
- `PrayerTimesCalculator` остаётся как `AstronomicalProvider`

**Скрытые следствия (на этап внедрения, не сейчас):**

- Настройки метода расчёта (MWL и др.) для TJ станут **неактуальны** при активном OfficialProvider — потребуется логика «игнорировать метод в TJ» без изменения UI (этап 6E)
- Пользовательские поправки ±30 мин могут конфликтовать с «официальным» статусом — решение на отдельное согласование

### 4.6 Нужен ли adhan_dart как резерв для Таджикистана?

**Да, обязательно.**

| Сценарий | Источник |
|----------|----------|
| Первый запуск без сети | adhan |
| Сервер shuroiulamo недоступен, кэш пуст | adhan |
| Месяц ещё не опубликован (авг. 2026 в июле) | adhan для будущих дней |
| Город без записи в реестре смещений | adhan **или** Душанбе + 0 (лучше adhan по координатам) |
| Любая страна ≠ Таджикистан | **только** adhan |

---

## 5. Проектируемая архитектура

### 5.1 Диаграмма потока

```mermaid
flowchart TD
    A[PrayerTimesService.refresh] --> B{Страна == TJ?}
    B -->|Нет| Z[AstronomicalProvider]
    B -->|Да| C[OfficialProvider.fetch]
    C -->|success| D[OfficialCalendarCache.save]
    D --> E[Build DailyPrayerSchedule + city offset]
    C -->|fail| F{Есть кэш?}
    F -->|Да| G[OfficialCalendarCache.load]
    G --> E
    F -->|Нет| Z
    E --> H[PrayerTimesCacheRepository.save]
    Z --> H
```

### 5.2 Приоритет источников (Таджикистан)

```
1. OfficialProvider (сеть, shuroiulamo.tj)
2. OfficialCalendarCache (локально)
3. AstronomicalProvider (adhan_dart)
```

### 5.3 Интерфейсы (новые, `domain/` + `data/`)

```dart
/// Источник расписания на N дней вперёд.
abstract class PrayerTimeProvider {
  Future<PrayerProviderResult> fetchSchedules({
    required PrayerLocation location,
    required DateTime startDate,
    required int dayCount,
  });
}

class PrayerProviderResult {
  final List<DailyPrayerSchedule> schedules;
  final PrayerDataSource source; // official | astronomical
  final bool fromCache;
  final DateTime? officialFetchedAt;
}

enum PrayerDataSource { official, officialCached, astronomical }
```

**Реализации:**

| Класс | Файл (план) | Роль |
|-------|-------------|------|
| `ShuroiulamoOfficialProvider` | `data/official/shuroiulamo_official_provider.dart` | HTTP POST + parse + offset |
| `AstronomicalProvider` | обёртка над `PrayerTimesCalculator` | adhan_dart |
| `PrayerScheduleOrchestrator` | `data/prayer_schedule_orchestrator.dart` | цепочка приоритетов |
| `OfficialCalendarCacheRepository` | `data/official/official_calendar_cache_repository.dart` | помесячный JSON в SharedPreferences |
| `TajikistanRegionRegistry` | `data/official/tajikistan_city_offsets.dart` | смещения городов |
| `ShuroiulamoResponseParser` | `data/official/shuroiulamo_response_parser.dart` | парсинг `<tr>` |
| `TajikistanDetector` | `domain/tajikistan_detector.dart` | `countryName`, TZ, bbox |

### 5.4 Изменения в существующих классах (план внедрения)

| Файл | Изменение |
|------|-----------|
| `prayer_times_service.dart` | `_refreshSchedulesInternal` → делегирует `PrayerScheduleOrchestrator` |
| `prayer_times_calculator.dart` | без изменений; используется внутри `AstronomicalProvider` |
| `prayer_times_cache_repository.dart` | без изменений; хранит итоговые 30 дней |
| `daily_prayer_schedule.dart` | опционально: `source` metadata (internal, не в UI) |
| `pubspec.yaml` | добавить `http: ^1.x` (сейчас отсутствует) |

### 5.5 Формат кэша официального календаря

```json
{
  "version": 1,
  "months": {
    "2026-07": {
      "fetchedAt": "2026-07-14T08:00:00Z",
      "baseCity": "Dushanbe",
      "timezone": "Asia/Dushanbe",
      "days": {
        "2026-07-15": {
          "fajr": "03:37",
          "sunrise": "05:09",
          "dhuhr": "12:40",
          "asr": "17:59",
          "maghrib": "19:59",
          "isha": "21:29"
        }
      }
    }
  }
}
```

После загрузки: `OfficialProvider` применяет `cityOffsetMinutes` → конвертирует в `DateTime instantUtc` через `PrayerClock` / `Asia/Dushanbe`.

### 5.6 Определение Таджикистана

```dart
bool isTajikistan(PrayerLocation location) {
  // 1. countryName из geocoder
  if (_matchesCountry(location.countryName)) return true;
  // 2. fallback: timezone + bbox
  if (location.timezoneId == 'Asia/Dushanbe' &&
      _insideTajikistanBbox(location.latitude, location.longitude)) {
    return true;
  }
  return false;
}
```

---

## 6. План внедрения (после утверждения)

### Фаза 6E-1 — Инфраструктура (без UI)

- [ ] `http` dependency
- [ ] `ShuroiulamoResponseParser` + unit-тесты на fixture (июль 2026, янв. 2026)
- [ ] `OfficialCalendarCacheRepository`
- [ ] `TajikistanCityOffset` registry (19 городов takvim + справка shuroiulamo)
- [ ] `TajikistanDetector`

### Фаза 6E-2 — Provider chain

- [ ] `ShuroiulamoOfficialProvider`
- [ ] `AstronomicalProvider` (thin wrapper)
- [ ] `PrayerScheduleOrchestrator`
- [ ] Интеграция в `PrayerTimesService`

### Фаза 6E-3 — Тесты и валидация

- [ ] Integration test: TJ + online → official times match 15.07.2026 Dushanbe
- [ ] Offline test: cache hit → no network
- [ ] Fallback test: server returns `no` → adhan
- [ ] Non-TJ test: всегда adhan
- [ ] Обновить `PRAYER_TIMES_VALIDATION_REPORT.md`

### Фаза 6E-4 — Политики (отдельное согласование)

- [ ] Поведение настроек метода/поправок для TJ
- [ ] Индикатор источника в UI (опционально)
- [ ] Фоновое обновление

**Явно вне scope 6D:** UI, уведомления, Home Screen, локализация, настройки.

---

## 7. Зависимости от этапа 6C

Исследование 6C показало: **ни один метод adhan не совпадает с официальной таблицей лучше ~8 мин в среднем**. Это **усиливает обоснование** OfficialProvider для Таджикистана — официальный календарь предпочтительнее любого углового метода.

См. [PRAYER_CALCULATION_METHOD_COMPARISON.md](./PRAYER_CALCULATION_METHOD_COMPARISON.md).

---

## 8. Рекомендация

1. **Утвердить** схему OfficialProvider → Cache → adhan для Таджикистана.
2. **Использовать** `POST /tj/namaz/ntime` как единственный канал (не парсить главную страницу).
3. **Хранить** помесячный кэш + применять смещения shuroiulamo для регионов.
4. **Сохранить** adhan_dart как обязательный fallback.
5. **Не начинать** UI-изменения до завершения фазы 6E-2 и регрессионных тестов.

---

## Приложение A. Примеры запросов

```bash
# Весь июль 2026
curl -X POST "https://shuroiulamo.tj/tj/namaz/ntime" \
  -d "fmonth=07&fyear=2026"

# Один день
curl -X POST "https://shuroiulamo.tj/tj/namaz/ntime" \
  -d "fmonth=07&fyear=2026&fday=15"
```

## Приложение B. Сверка с главной страницей (14.07.2026)

| Молитва | [shuroiulamo.tj/tj](https://www.shuroiulamo.tj/tj) | ntime API |
|---------|-----------------------------------------------------|-----------|
| Бомдод | 03:36 | 03:36 |
| Пешин | 12:40 | 12:40 |
| Аср | 17:59 | 17:59 |
| Шом | 20:00 | 20:00 |
| Хуфтан | 21:30 | 21:30 |

Данные согласованы.
