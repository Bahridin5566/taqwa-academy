# Структура раздела «Темы» — этап 8B

Дата: 2026-07-14  
Статус: **структура заморожена** (контент не добавлялся)

## Итоги

| Показатель | Значение |
|------------|----------|
| Направлений | **6** |
| Тем всего | **231** |
| С опубликованным телом | **1** (`develop_patience` / Сабр) |
| В подготовке | **230** |
| Язык структуры | **ru** |

### Темы по направлениям

| № | Направление | Ключ каталога | Тем |
|---|-------------|---------------|-----|
| 1 | Вера | `faith` | 25 |
| 2 | Поклонение | `worship` | 30 |
| 3 | Сердце | `heart` | 32 |
| 4 | Характер | `character` | 40 |
| 5 | Семья | `family` | 44 |
| 6 | Жизнь и ответственность | `life_responsibility` | 60 |

## Постоянные resourceId

Каждая тема имеет **неизменяемый** идентификатор (`id` в манифесте = `resourceId` для прогресса, заметок, избранного и переводов).

Формат новых тем: `topic_{area}_{slug}`  
Исключение (наследие): `develop_patience` для темы «Сабр».

Примеры:

- `topic_faith_what_is_iman` — «Что такое иман»
- `topic_worship_salah_on_time` — «Намаз вовремя»
- `develop_patience` — «Сабр» (опубликованный `sabr.json`)

**Правило:** после публикации **никогда не менять** `id`, даже если изменится отображаемое название.

## Файловая структура

```
assets/content/ru/development_topics/
  index.json                          # индекс всех 231 тем
  sabr.json                           # legacy-контент Сабр (без изменений)
  manifests/{topicId}.json            # манифест каждой темы
tools/generate_topics_8b.py           # генератор (повторный запуск пересоздаёт preparing-темы)
```

Dart-инфраструктура:

- `lib/features/development/data/topics_catalog_service.dart` — загрузка каталога
- `lib/features/development/domain/topic_manifest.dart` — модели
- `lib/features/development/presentation/screens/topic_detail_screen.dart` — маршрутизация
- `lib/features/development/presentation/screens/topic_preparing_screen.dart` — экран «В разработке»

## Структура metadata (manifest.json)

```json
{
  "schemaVersion": 1,
  "id": "topic_faith_what_is_iman",
  "type": "topic",
  "area": "faith",
  "title": "Что такое иман",
  "language": "ru",
  "authoringStatus": "preparing",
  "contentReviewStatus": "notStarted",
  "religiousReviewStatus": "pending",
  "translationStatus": "notStarted",
  "publicationStatus": "preparing",
  "fiqhSchool": "hanafi",
  "sortOrder": 1,
  "contentFile": null,
  "lessons": [],
  "quizzes": [],
  "practices": [],
  "relatedResourceIds": [],
  "metadata": {
    "encyclopediaChapterId": null,
    "readingTimeMinutes": null
  }
}
```

### Поля статусов

| Поле | Значение на 8B | Примечание |
|------|----------------|------------|
| `authoringStatus` | `preparing` | Станет `draft` → `reviewed` при наполнении |
| `publicationStatus` | `preparing` | `published` после выкладки |
| `contentFile` | `null` | Имя JSON-файла с телом (как `sabr` у Сабр) |
| `lessons` | `[]` | Будущие уроки |
| `quizzes` | `[]` | Будущие тесты |
| `practices` | `[]` | Практические задания |
| `relatedResourceIds` | `[]` | Связанные материалы |

Опубликованный пример: `manifests/develop_patience.json` — `authoringStatus: reviewed`, `publicationStatus: published`, `contentFile: sabr`.

## Экран темы без контента

Для `publicationStatus: preparing` (ru) показывается единый экран:

- название темы;
- «Материал находится в подготовке.»;
- текст о Коране, Сунне и ханафитском мазхабе;
- автопубликация после редакции;
- статус «В разработке»;
- кнопка «Вернуться к списку тем».

Строки: `app_ru.arb` → `topicPreparing*`.

Для локалей **tg / en / uz** каталог пуст; при открытии темы — существующий `ContentUnavailableView`.

## Шаблон наполнения существующей темы

1. Создать `assets/content/ru/development_topics/{contentFile}.json` с телом урока (по стандарту Learning Core).
2. В `manifest.json` темы указать `contentFile`, обновить статусы, заполнить `metadata` при необходимости.
3. Добавить записи в `lessons` / `quizzes` / `practices` / `relatedResourceIds` по мере готовности.
4. Расширить логику `hasPublishedContent` (сейчас только `develop_patience`) или читать `publicationStatus` из манифеста.
5. Прогнать `flutter test` и редакционную/религиозную проверку.

## Рекомендации по наполнению

1. **Порядок:** начинать с направления «Вера» (`faith`), сверху вниз по `sortOrder` в `index.json`.
2. **Один resourceId — один файл контента:** не переименовывать папки тем.
3. **Сабр как образец:** `sabr.json` + `manifests/develop_patience.json`.
4. **Переводы:** отдельный этап; для tg/en/uz — копии структуры с теми же `id`.
5. **Публикация:** `publicationStatus: published` только после проверок.
6. **Связи:** `relatedResourceIds` и `metadata.encyclopediaChapterId` при интеграции с Энциклопедией.

## Что не менялось (8B)

Learning Core, книги, курсы, Энциклопедия, прогресс, намаз, уведомления, заметки, пути развития (patience path), общая архитектура приложения.

## Проверки этапа

```bash
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-8b.apk`
