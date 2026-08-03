# Language Indicator / Индикатор раскладки

<img src="docs/app-icon.png" width="160" alt="Language Indicator icon">

[Русский](#русский) · [English](#english)

Minimal native macOS menu-bar app that displays the active keyboard layout as text, for example `EN` or `RU`. It has no windows and no Dock icon.

Нативное приложение для строки меню macOS. Показывает текущую раскладку текстом, например `EN` или `RU`. Окон и иконки в Dock нет.

---

## Русский

### Требования

- macOS 13 или новее, Apple Silicon
- Swift из Xcode Command Line Tools

Проект использует только Swift Package Manager и AppKit. Открывать Xcode IDE не нужно.

### Запуск из исходников

```sh
swift build
swift run
```

Закройте приложение через пункт `Quit` в меню индикатора или `Command-Q`, когда меню открыто.

### Сборка `.app`

```sh
./build.sh
```

В корне проекта появится `LanguageIndicator.app`. Переместите его в `/Applications` и запускайте оттуда.

### DMG-установщик

```sh
./package.sh
```

Скрипт создаст `LanguageIndicator.dmg`. Откройте образ и перетащите приложение на ярлык `Applications`.

### Если macOS блокирует запуск

DMG подписан только локальной ad-hoc подписью, поэтому на другом Mac Gatekeeper может показать предупреждение о непроверенном разработчике. Если вы доверяете источнику файла, после переноса в `/Applications` удалите атрибут карантина командой в Terminal:

```sh
xattr -dr com.apple.quarantine /Applications/LanguageIndicator.app
```

После этого откройте приложение обычным способом. Не используйте эту команду для приложений из неизвестных источников.

### Автозапуск

Нажмите на `EN` или `RU` в строке меню и выберите `Автозапуск`.

- Пункт с галочкой — автозапуск при входе в macOS включён.
- Пункт без галочки — автозапуск выключен.

Автозапуск доступен только для собранного `LanguageIndicator.app`, а не при запуске через `swift run`.

### Раскладки

Приложение само получает все установленные keyboard Input Sources через системный Text Input Services API. Для каждого источника macOS передаёт Locale-язык, из которого автоматически получается двухбуквенная метка (`EN`, `RU`, `DE`, `ZH` и т. д.); варианты раскладок одного языка тоже распознаются автоматически.

Добавление, удаление или изменение порядка раскладок в настройках macOS не требует пересборки или перезапуска: список обновляется по системному уведомлению `kTISNotifyEnabledKeyboardInputSourcesChanged` и при каждом переключении активной раскладки.

Небольшой fallback-словарь в [InputSourceManager.swift](Sources/LanguageIndicator/InputSourceManager.swift) используется только если источник не сообщает корректный Locale-язык (например, для `U.S.`, `ABC` или `Russian`). В будущем туда можно добавить пользовательские псевдонимы, не меняя UI или мониторинг переключений.

Чтобы не видеть два индикатора, после проверки приложения отключите системное меню ввода в настройках клавиатуры macOS.

---

## English

### Requirements

- macOS 13 or later on Apple Silicon
- Swift toolchain from Xcode Command Line Tools

The project uses Swift Package Manager and AppKit only. Xcode IDE is not required.

### Run from source

```sh
swift build
swift run
```

Quit from the `Quit` item in the menu-bar menu, or press `Command-Q` while that menu is open.

### Build the `.app` bundle

```sh
./build.sh
```

This creates `LanguageIndicator.app` in the project root. Move it to `/Applications` and launch it from there.

### Create a DMG installer

```sh
./package.sh
```

This creates `LanguageIndicator.dmg`. Open it and drag the app to the `Applications` shortcut.

### If macOS blocks the app

The DMG has only a local ad-hoc signature, so Gatekeeper may warn about an unverified developer on another Mac. If you trust the file's source, remove its quarantine attribute after moving it to `/Applications`:

```sh
xattr -dr com.apple.quarantine /Applications/LanguageIndicator.app
```

Then open the app normally. Do not run this command for apps from unknown sources.

### Launch at login

Click `EN` or `RU` in the menu bar and choose `Автозапуск` (Launch at login).

- A checkmark means launch at login is enabled.
- No checkmark means it is disabled.

Launch at login requires the built `LanguageIndicator.app`; it is unavailable when running with `swift run`.

### Keyboard layouts

The app obtains every installed keyboard Input Source from the system Text Input Services API. It derives the two-letter menu-bar label (`EN`, `RU`, `DE`, `ZH`, and so on) from the source Locale language, so layout variants are recognised automatically.

Adding, removing, or reordering layouts in macOS Settings needs neither a rebuild nor a restart. The list refreshes through the system `kTISNotifyEnabledKeyboardInputSourcesChanged` notification and whenever the active layout changes.

The small fallback dictionary in [InputSourceManager.swift](Sources/LanguageIndicator/InputSourceManager.swift) is used only when a source does not supply a usable Locale language (for example, `U.S.`, `ABC`, or `Russian`). It is the future extension point for user-defined aliases; the UI and layout monitoring do not need changes.

Disable the standard macOS input menu in Keyboard settings after confirming the app works, so only one layout indicator is shown.

## Distribution note

`build.sh` applies an ad-hoc signature, sufficient for local use and the launch-at-login setting. For public distribution without Gatekeeper warnings, sign with a Developer ID certificate and notarize the release.
