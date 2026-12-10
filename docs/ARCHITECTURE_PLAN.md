# Архитектура Taqwa Academy

> Статус: Этап 2В — брендинг и безопасное переименование  
> Обновлено: 2026-07-13

## Бренд и идентификаторы

- Публичное название: **Taqwa Academy**
- Слоган: **Knowledge for Faith and Life**
- Dart package: `taqwa_academy`
- Android applicationId / namespace: `com.taqwaacademy.app`
- iOS Bundle Identifier: `com.taqwaacademy.app`
- Внутренние iOS/macOS targets сохраняют стандартное имя `Runner`.
- Идентификаторы ресурсов, ключи прогресса и SQLite-схема не зависят от
  бренда и при переименовании не меняются.

## Основные принципы

1. Главный экран остаётся простым входом в платформу.
2. Книга — только один из типов `LearningResource`.
3. Все материалы используют один загрузчик, одну навигацию и единый прогресс.
4. Контент описывается декларативно в `manifest.json`.
5. Каждая вкладка нижней навигации имеет независимый `Navigator`.
6. Существующие заметки и прогресс энциклопедии сохраняются.

## Ядро обучения

```text
LearningResource
├── type: book | textbook | course | guide | duaCollection | tool
├── section / status
├── title / subtitle / language
├── cover
├── groups
├── content: indexFile + itemsDirectory
└── relatedResourceIds

LearningLesson
├── id / order / groupId
├── type: introduction | lesson | conclusion
├── title / subtitle
└── contentPath

LearningContent
└── List<LearningContentBlock>

LearningProgress
├── resourceId
├── lastPositionId
├── completedLessonIds
├── positionOffset
└── updatedAt
```

`LearningContentService` загружает ресурс, список уроков и содержимое
конкретного урока. Он принимает любой `resourceId`, использует выбранную
локаль и откатывается к таджикскому контенту, если перевода нет.

`LearningProgressRepository` хранит прогресс отдельно для каждого ресурса.
При первом чтении энциклопедии он импортирует старые ключи
`last_chapter_id` и `read_*`, поэтому установленное приложение не теряет
историю чтения.

## Структура

```text
lib/
├── app/
│   ├── app.dart
│   ├── app_dependencies.dart
│   └── shell/main_shell.dart
├── core/
│   ├── catalog/
│   │   ├── app_section.dart
│   │   ├── learning_catalog.dart
│   │   └── learning_resource.dart
│   ├── navigation/
│   │   ├── app_routes.dart
│   │   ├── resource_navigator.dart
│   │   └── tab_navigator.dart
│   ├── l10n/
│   └── theme/
├── features/
│   ├── home/
│   ├── learning/
│   │   ├── data/learning_content_service.dart
│   │   ├── domain/models/
│   │   │   ├── learning_lesson.dart
│   │   │   ├── learning_content.dart
│   │   │   └── learning_progress.dart
│   │   └── presentation/
│   │       ├── screens/
│   │       │   ├── learning_screen.dart
│   │       │   ├── learning_resource_contents_screen.dart
│   │       │   └── learning_content_screen.dart
│   │       └── widgets/learning_content_block_view.dart
│   ├── favorites/
│   └── settings/
├── shared/
│   ├── data/
│   │   ├── learning_progress_repository.dart
│   │   └── notes_repository.dart
│   └── domain/learning_note.dart
└── l10n/
```

## Навигация

```text
MainShell
├── HomeNavigator
│   ├── HomeScreen
│   └── SectionHubScreen
├── LearningNavigator
│   ├── LearningScreen
│   ├── /resource/contents → LearningResourceContentsScreen
│   └── /resource/content  → LearningContentScreen
├── FavoritesNavigator
└── SettingsNavigator
```

`ResourceNavigator` не проверяет тип материала и не содержит book-specific
веток. Любой доступный ресурс открывается в `LearningNavigator`.

## Формат материала

Каждый материал размещается в:

```text
assets/content/<locale>/<resourceId>/
├── manifest.json
├── lessons.json
├── lessons/
│   └── <lessonId>.json
└── cover.webp                 # необязательно
```

Минимальный `manifest.json`:

```json
{
  "schemaVersion": 1,
  "id": "new_resource",
  "type": "textbook",
  "section": "worship",
  "status": "available",
  "title": "Название",
  "subtitle": "Описание",
  "language": "tg",
  "cover": {
    "assetPath": "assets/content/tg/new_resource/cover.webp",
    "fallbackIcon": "menu_book"
  },
  "relatedResourceIds": ["encyclopedia_character"],
  "content": {
    "indexFile": "lessons.json",
    "itemsDirectory": "lessons"
  },
  "groups": []
}
```

Для добавления нового материала не нужны новый сервис, экран, модель
прогресса или маршрут. Нужно добавить папку контента, декларативную запись
в `LearningCatalog` и объявить asset-папку в `pubspec.yaml`.

## Совместимость

- SQLite-схема заметок не менялась; универсальная модель `LearningNote`
  отображается на прежние столбцы.
- Для энциклопедии временно разрешён `fallbackItemsDirectory` на старые
  JSON-файлы `assets/book/chapters`. Новые материалы используют только
  универсальную структуру `lessons/`.
- Переводится интерфейс; контент по-прежнему откатывается к таджикскому.

## Этапы

- [x] Этап 1 — shell, локализация, независимая навигация
- [x] Этап 2А — новый HomeScreen и SectionHub
- [x] Этап 2Б — универсальный learning engine
- [x] Этап 2В — брендинг и безопасное переименование
- [ ] Избранное
- [ ] Тёмная тема
- [ ] Новые материалы (после отдельного утверждения)

Учебник намаза в Этап 2Б не добавляется.
