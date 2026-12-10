# Этап 6J — Полировка Prayer Times перед релизом

## 1. Кароҳат перед Шом (adhan_dart)

**Источник:** adhan_dart не предоставляет интервал кароҳат перед Магрибом. В исламской практике часто используется правило «примерно 20–30 минут до захода солнца» (зависит от мазхаба и местной традиции).

**Решение:** вычисляемый интервал **Maghrib − 22 мин → Maghrib** (`KarahaConfig.preMaghribKarahaMinutesBeforeMaghrib`).

- Помечается как **«Вақти тахминӣ, аз рӯи ҳисоб»** (`prayerKarahaApproximateLabel`) при астрономическом источнике.
- Официальный календарь shuroiulamo.tj по-прежнему использует точные значения из HTML.

## 2. Геолокация — цепочка и логирование

Debug-лог (`kDebugMode`) на каждом шаге:

```
GPS → Permission → Geolocator → Reverse Geocoding → Region Enricher → Schedule
```

Файлы:
- `prayer_geolocation_service.dart` — координаты, разрешения, geocoder, ошибки с `message`
- `prayer_location_enricher.dart` — определение региона Таджикистана
- `prayer_times_debug_log.dart` — единый формат логов

## 3. Автообновление после смены города

`PrayerTimesService extends ChangeNotifier` → `notifyListeners()` после `_refreshSchedulesInternal`.

UI слушает через `ListenableBuilder`:
- `HomePrayerTimeCard`
- `PrayerTimesScreen`

Смена города через GPS / поиск / регион сразу обновляет расписание, карточку на главной и планировщик уведомлений без перехода между вкладками.

## 4. Уведомления по умолчанию

- `masterEnabled: true`
- Все пять намазов: `enabled: true`, `offset: atTime` (в начале времени)
- Без разрешения Android — ничего не планируется (`PrayerNotificationService.reschedule`)
- После выдачи разрешения — `ensureNotificationsIfPermitted()` (при resume и в настройках)

## 5. Прозрачный источник времени

Виджет `PrayerSourceInfo` на главной карточке и экране расписания:

| Сценарий | Заголовок | Манбаъ |
|----------|-----------|--------|
| Официальный | Тақвими расмӣ | Таквими расмии Маркази Исломии Ҷумҳурии Тоҷикистон |
| Fallback | Ҳисоби астрономӣ | Ҳисоб аз рӯи координатҳо (adhan_dart) |

Для официального источника дополнительно: базовый город, регион, смещение.

## 6. Official → adhan — сценарии

| # | Условие | Источник |
|---|---------|----------|
| 1 | Интернет есть | officialNetwork |
| 2 | Нет сети, есть кэш | officialCache |
| 3 | Нет сети, нет кэша | astronomical (adhan_dart) |
| 4 | Сеть появилась | Автоматически officialNetwork (при refresh / resume) |

## 7. Синхронизация устройств

При одинаковых координатах и регионе:
- один `matchedRegionId`
- один источник (official или adhan)
- одинаковое расписание

Расхождения возможны только при разном кэше официального календаря или разных настройках коррекции.

## 8. Debug Log (только debug-сборка)

Пример вывода при refresh:

```
=== Schedule refresh ===
City: Isfara
Coordinates: 40.xxxx, 70.xxxx
Timezone: Asia/Dushanbe
Region: isfara
...
Prayer Source: Official
Official calendar: Loaded
Fallback: No
```

## 9. Политика сетевых запросов shuroiulamo.tj

`shouldSkipFetch()` — не чаще **1 раза в 24 часа**, если есть валидный кэш месяца.

Запрос выполняется при:
- первом запуске (нет кэша)
- смене месяца (новый `yearMonth`)
- pull-to-refresh на экране расписания (`forceOfficialRefresh: true`)
- истечении 24 ч с последней попытки

## Проверки

```bash
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-6j.apk`
