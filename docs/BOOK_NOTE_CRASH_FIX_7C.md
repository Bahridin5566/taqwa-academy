# Этап 7C — исправление падения при добавлении заметки в книге

**Дата:** 2026-07-14  
**APK:** `release/test/taqwa-academy-debug-2026-07-14-7c.apk`

## Сценарий воспроизведения

1. Обучение → Энциклопедия исламского характера  
2. Открыть главу (например `01-sidq`)  
3. Нажать «Добавить заметку»  
4. Ввести текст  
5. Нажать «Сохранить»  
6. **Падение** с красным экраном Flutter

### Момент падения

**При сохранении / сразу после `Navigator.pop` bottom sheet**, когда родительский `_addNote()` вызывал `controller.dispose()` на `TextEditingController`, который ещё был привязан к `TextField` внутри закрывающегося bottom sheet (анимация закрытия не завершена).

Падение **не** происходило:
- при открытии редактора;
- при вводе текста;
- при закрытии без сохранения (если не нажимали Save).

## Stack trace (ожидаемый по анализу кода)

Эмулятор `emulator-5554` в среде сборки недоступен (доступны только Windows / Chrome / Edge). Stack trace восстановлен по типичному сценарию assertion `_dependents.isEmpty`:

```
'package:flutter/src/widgets/framework.dart': Failed assertion: line 6179 pos 14: '_dependents.isEmpty': is not true.

#0      _AssertionError._throwNew (dart:core-patch/errors_patch.dart)
#1      InheritedElement.debugDeactivated (package:flutter/src/widgets/framework.dart:6179:14)
#2      Element.deactivate (package:flutter/src/widgets/framework.dart:4587:13)
#3      TextEditingController.dispose (package:flutter/src/foundation/change_notifier.dart:...)
#4      _LearningContentScreenState._addNote (learning_content_screen.dart:185)
#5      ...
```

**Виджет-источник:** `TextField` в bottom sheet, подписанный на `TextEditingController`, dispose которого вызывался из `_LearningContentScreenState._addNote()` **вне** виджета редактора.

## Корневая причина

**Нарушение жизненного цикла `TextEditingController` (ChangeNotifier), а не Provider.**

Неправильный паттерн в `learning_content_screen.dart`:

```dart
final controller = TextEditingController();
final text = await showModalBottomSheet<String>(..., builder: (_) {
  return TextField(controller: controller, ...);
});
controller.dispose(); // ← dispose до unmount TextField
```

`TextEditingController` создавался на уровне экрана главы, передавался в временный bottom sheet, а после `await showModalBottomSheet` немедленно уничтожался — пока `TextField` ещё в дереве во время анимации закрытия. Это вызывает assertion `_dependents.isEmpty` у `InheritedElement` / `Listenable`.

**Provider / ChangeNotifierProvider для заметок не использовался** — архитектура: `StatefulWidget` + `NotesRepository`.

### Тот же анти-паттерн (исправлен преventively)

| Файл | Метод |
|------|--------|
| `my_reflections_screen.dart` | `_editEntry` |
| `patience_path_screen.dart` | `_editEntry` |

## Исправление

### 1. `NoteEditorSheet` — редактор владеет контроллером

Файл: `lib/features/learning/presentation/widgets/note_editor_sheet.dart`

- `TextEditingController` создаётся в `initState`, освобождается в `dispose` **внутри** sheet.
- Сохранение через callback `onSave`; при ошибке редактор **не закрывается**, текст сохраняется в поле, показывается `noteSaveFailed`.
- Флаг `_isSaving` блокирует двойное нажатие «Сохранить».

### 2. `LearningContentScreen` — родитель только применяет результат

Файл: `lib/features/learning/presentation/screens/learning_content_screen.dart`

```dart
final text = await NoteEditorSheet.show(
  context,
  title: '...',
  onSave: (value) => notesRepository.insertNote(...),
);
if (!context.mounted || text == null) return;
await _refreshNotes();
```

- После сохранения вызывается `_refreshNotes()` вместо полного `_load()` — прогресс книги не затрагивается.
- Добавлены редактирование и удаление заметок в `_NotesPanel`.

### 3. `ManagedTextFieldDialog` — для размышлений

Файл: `lib/shared/presentation/widgets/managed_text_field_dialog.dart`

- Аналогичное владение контроллером для диалогов редактирования размышлений.

### 4. Локализация ошибки сохранения

Ключ `noteSaveFailed` во всех четырёх ARB:

| Локаль | Текст |
|--------|-------|
| tg | Қайд нигоҳ дошта нашуд. Боз кӯшиш кунед. |
| ru | Не удалось сохранить заметку. Попробуйте ещё раз. |
| en | The note could not be saved. Please try again. |
| uz | Qaydni saqlab bo‘lmadi. Qayta urinib ko‘ring. |

### 5. Тестовый in-memory backend

`NotesRepository.inMemory()` — `@visibleForTesting`, без изменения формата SQLite / SharedPreferences.

## Сохранность данных

- Формат SQLite (`chapter_notes`) **не изменён**.
- `chapterId`, `noteId`, прогресс книги, SharedPreferences **не сбрасываются**.
- Миграция не требовалась.

## Целевая архитектура (после исправления)

```
ChapterScreen (LearningContentScreen)
  └── NotesRepository
        └── NoteEditorSheet.show(onSave: insertNote)
              └── controller живёт в sheet
              └── onSave OK → pop(result)
              └── onSave fail → sheet остаётся открытым
        └── _refreshNotes()
        └── _NotesPanel (edit / delete)
```

## Тесты

Файл: `test/book_note_crash_fix_7c_test.dart` (14 тестов в файле; **223 теста** в проекте)

Сценарий «Обучение → Энциклопедия → Глава → Добавить заметку» воспроизведён через `ChapterNoteScenarioHost`, который повторяет production-поток `NoteEditorSheet.show` + `onSave` + `_refreshNotes` из `LearningContentScreen`. Полный экран главы в widget-тестах не загружается из‑за `google_fonts` (Amiri/Merriweather) без сети; regression-тест проверяет исходник экрана.

| Тест | Статус |
|------|--------|
| Открытие редактора не падает | ✅ |
| Закрытие без сохранения | ✅ |
| Пустая заметка отклоняется | ✅ |
| Двойное «Сохранить» — одно закрытие | ✅ |
| Длинная заметка (tg) | ✅ |
| ManagedTextFieldDialog lifecycle | ✅ |
| Полный сценарий: глава → добавить → сохранить → в списке | ✅ |
| Редактирование и удаление | ✅ |
| Ошибка репозитория — редактор открыт, текст сохранён | ✅ |
| Прогресс книги не меняется | ✅ |
| Четыре локали (tg, ru, en, uz) | ✅ |
| In-memory note id сохраняется | ✅ |

## Ручная проверка

| Площадка | Результат |
|----------|-----------|
| Android emulator (`emulator-5554`) | **Не доступен** в CI/среде разработки |
| `flutter test` | **223 passed** |
| Huawei tablet | **Требует установки APK пользователем** |

После установки `taqwa-academy-debug-2026-07-14-7c.apk` на Huawei выполнить чек-лист из этапа 7C (добавить/редактировать/удалить заметку, двойной Save, tg/ru UI).

## Изменённые файлы

- `lib/features/learning/presentation/widgets/note_editor_sheet.dart` (новый)
- `lib/shared/presentation/widgets/managed_text_field_dialog.dart` (новый)
- `lib/features/learning/presentation/screens/learning_content_screen.dart`
- `lib/features/my/presentation/screens/my_reflections_screen.dart`
- `lib/features/development/presentation/screens/patience_path_screen.dart`
- `lib/shared/data/notes_repository.dart`
- `lib/l10n/app_{tg,ru,en,uz}.arb`
- `test/book_note_crash_fix_7c_test.dart` (новый)

## Проверки сборки

```bash
flutter gen-l10n
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

APK: `release/test/taqwa-academy-debug-2026-07-14-7c.apk`
