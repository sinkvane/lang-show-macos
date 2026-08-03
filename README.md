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

### Как добавить, удалить или переименовать раскладку

Все обозначения находятся в одном словаре: [Sources/LanguageIndicator/LanguageMapper.swift](Sources/LanguageIndicator/LanguageMapper.swift), в `codesByLanguageCode`.

```swift
private static let codesByLanguageCode: [String: String] = [
    "en": "EN",
    "ru": "RU"
]
```

- Добавить язык: добавьте строку, например `"de": "DE"` для немецкого, `"fr": "FR"` для французского, `"sr": "SR"` для сербского или `"kk": "KZ"` для казахского.
- Удалить язык: удалите соответствующую строку. Для нераспознанной раскладки будет показано значение `fallbackCode`.
- Изменить надпись в строке меню: поменяйте значение справа. Например, `"ru": "RU-RU"` покажет `RU-RU` вместо `RU`.
- Изменить обозначение для неизвестной раскладки: поменяйте `static let fallbackCode = "EN"` в том же файле.

macOS передаёт приложению языковой код активного Input Source, поэтому поддерживаются варианты раскладок одного языка, например Russian–PC/Win.

После изменения словаря пересоберите приложение командой `./build.sh` или образ командой `./package.sh`.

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

### Add, remove, or rename a language label

All language labels are in one dictionary: [Sources/LanguageIndicator/LanguageMapper.swift](Sources/LanguageIndicator/LanguageMapper.swift), `codesByLanguageCode`.

```swift
private static let codesByLanguageCode: [String: String] = [
    "en": "EN",
    "ru": "RU"
]
```

- Add a language by adding an entry, such as `"de": "DE"`, `"fr": "FR"`, `"sr": "SR"`, or `"kk": "KZ"`.
- Remove a language by removing its entry. Unmapped layouts show `fallbackCode`.
- Change a Menu Bar label by changing the value on the right, for example `"ru": "RU-RU"`.
- Change the fallback label by editing `static let fallbackCode = "EN"` in the same file.

macOS supplies the active Input Source language code, so layout variants such as Russian–PC/Win are recognised as Russian. Rebuild with `./build.sh`, or recreate the installer with `./package.sh`, after changing the dictionary.

Disable the standard macOS input menu in Keyboard settings after confirming the app works, so only one layout indicator is shown.

## Distribution note

`build.sh` applies an ad-hoc signature, sufficient for local use and the launch-at-login setting. For public distribution without Gatekeeper warnings, sign with a Developer ID certificate and notarize the release.
