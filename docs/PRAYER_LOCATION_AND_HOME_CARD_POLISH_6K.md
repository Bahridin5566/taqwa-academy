# Этап 6K — выбор города и карточка намаза

## Проблема «Исфара • Узбекистан»

**Причина:** при выборе города из `TajikistanRegionRegistry` метод `withManualRegion()` делал `copyWith` поверх **предыдущего** `PrayerLocation`. Обновлялись координаты и `cityName`, но `countryName` сохранялся от предыдущего выбора (например, Kokand → Uzbekistan).

**Исправление:** единый `PrayerLocationFactory.createLocationFromOfficialTajikRegion()` создаёт **новый** объект с:

- `countryCode = TJ`
- `countryName = Tajikistan` (каноническое EN для хранения)
- `timezoneId = Asia/Dushanbe`
- `source = manual`
- `matchedRegionId` региона

Отображение локализуется через `PrayerLocationDisplay.locationLabelFor()`.

## Фабрика местоположения

| Метод | Назначение |
|-------|------------|
| `createLocationFromOfficialTajikRegion()` | Официальные города Таджикистана |
| `createLocationFromGeocodingResult()` | Глобальный поиск / GPS reverse geocode |

`PrayerTimesService.applyLocation()` / `applySearchResult()` — атомарно: сохранение → enrich (только для geocoder) → расписание → UI → уведомления.

## Автоподсказки

`PrayerLocationSearchService`:

1. Локальный реестр TJ (prefix match, tg/ru/en/uz + aliases)
2. Глобальный geocoder (`placemarkFromAddress`)
3. Дедупликация (реестр предпочтительнее)
4. Debounce 400 ms, минимум 2 символа
5. Без интернета — локальные города TJ доступны (`locationSearchOfflineLocalOnly`)

## 8. Ракааты на главной карточке

На главной карточке используются **только три пользовательские категории**:

- **суннат**
- **фарз**
- **витри воҷиб**

**Не показывать** на главной:

- суннати муаккада / суннати ғайри муаккада
- нафл
- другие подробные фикховые классификации

Карточка отражает **практический порядок намаза**, принятый и понятный пользователям региона. Это **не** полная фикховая схема всех добровольных намазов.

### Компактные структуры

| Намаз | Структура |
|-------|-----------|
| Бомдод | 2 суннат • 2 фарз |
| Пешин | 4 суннат • 4 фарз • 2 суннат |
| Аср | 4 фарз |
| Шом | 3 фарз • 2 суннат |
| Хуфтан | 4 фарз • 2 суннат • 3 витри воҷиб |

**Важно:**

- не добавлять перед Асром 4 сунната;
- не добавлять перед Хуфтаном 4 сунната;
- не добавлять дополнительные нафл-ракааты.

### Модель

```dart
class PrayerRakaatStructure {
  final PrayerName prayer;
  final List<PrayerRakaatPart> parts;
}

class PrayerRakaatPart {
  final int count;
  final PrayerRakaatType type;
}

enum PrayerRakaatType {
  sunnah,
  fard,
  witrWajib,
}
```

**Не создавать** типы `sunnahMuakkadah` / `sunnahGhayrMuakkadah` для главной карточки. Подробные фикховые объяснения — в отдельном учебном контенте, не в `HomePrayerTimeCard`.

### Терминология (tg)

Короткие подписи на карточке:

- `суннат` (не «ракаат сунна»)
- `фарз` (не «ракаат фарз»)
- `витри воҷиб` (не «витри вочиб»)

Формат: `2 суннат • 2 фарз`

Ключи l10n: `prayerRakaatSunnahShort`, `prayerRakaatFardShort`, `prayerRakaatWitrWajib`.

### Кароҳат

Во время кароҳат показывается структура **следующего** намаза, а не текущего окна кароҳат.

## Главная карточка — что убрано

- Кнопка «О пяти намазах»
- Блок источника (`PrayerSourceInfo`)
- Метод расчёта, MWL, региональные поправки

Остаётся: город, текущий период, следующий намаз, обратный отсчёт, ракааты, одна кнопка «Ҷадвал».

Источник времени — только на экране расписания.

## Контент daily_prayers_overview

Файлы сохранены. Маршрут `/home/five-daily-prayers` доступен с экрана расписания; с главной карточки убран.

## Тесты

### Местоположение

- `prayer_location_factory_test.dart` — смена страны, TJ timezone, локализация, автоподсказки

### Ракааты (главная карточка)

- `prayer_rakaat_structure_test.dart`:
  - Бомдод показывает **2 + 2** (2 суннат • 2 фарз)
  - Пешин показывает **4 + 4 + 2**
  - Аср показывает **только 4 фарз** (без сунната)
  - Шом показывает **3 + 2**
  - Хуфтан показывает **4 + 2 + 3** (витри воҷиб)
  - Формат tg: `суннат`, `фарз`, `витри воҷиб`
  - Кароҳат → структура следующего намаза

### UI

- `prayer_times_widget_test.dart` — одна кнопка «Ҷадвал», без источника и «О пяти намазах»

## Проверки

```bash
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-6k.apk`

## Ручная проверка на устройстве

Последовательность: Kokand → Isfara → Dushanbe → Moscow → Isfara.

После каждого шага: город, страна, координаты, timezone, источник, расписание, UI без переключения вкладок.

Автоподсказки: `Ис`, `Душ`, `Кок`, `Мос`, `Istanbul`.

Скриншоты до/после — приложить при QA на планшете.
