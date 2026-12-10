# Установка APK на устройство — Taqwa Academy 100.5.0

## Частая причина «не устанавливается»

Если на телефоне уже стоит версия из **Google Play (Closed Alpha)**, sideload-APK **не установится поверх неё** — подписи разные:

| Источник | Подпись |
|----------|---------|
| Play Store | Google Play App Signing |
| Локальный APK | ваш upload key (`upload-keystore.jks`) |

**Решение:** удалите приложение с телефона, затем установите APK заново.

> Данные приложения (прогресс, избранное) будут удалены вместе с приложением.

---

## Файлы

| Файл | Назначение |
|------|------------|
| `taqwa-academy-100.5.0-arm64-release.apk` | Release для проверки (arm64, большинство телефонов) |
| `taqwa-academy-100.5.0-debug.apk` | Debug для быстрой отладки (другая подпись) |

Версия: **100.5.0** (versionCode **5**), package: `com.taqwaacademy.app`

---

## Установка через USB

1. Включите **Отладку по USB** на телефоне.
2. Подключите кабель, разрешите отладку.
3. В PowerShell из корня проекта:

```powershell
.\tools\install_device_apk.ps1
```

Или вручную:

```powershell
adb devices
adb uninstall com.taqwaacademy.app
adb install -r "release\test\taqwa-academy-100.5.0-arm64-release.apk"
```

---

## Установка без USB

1. Скопируйте `taqwa-academy-100.5.0-arm64-release.apk` на телефон (Telegram, Drive, USB).
2. **Удалите** старую «Taqwa Academy» из Play Store.
3. Откройте APK → «Установить» (разрешите установку из этого источника).

---

## Коды ошибок adb

| Ошибка | Причина | Действие |
|--------|---------|----------|
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Другая подпись (Play vs APK) | `adb uninstall com.taqwaacademy.app` |
| `INSTALL_FAILED_VERSION_DOWNGRADE` | На телефоне versionCode выше | Удалить приложение или загрузить более новый APK |
| `INSTALL_PARSE_FAILED_NO_CERTIFICATES` | APK повреждён | Пересобрать и скачать заново |
