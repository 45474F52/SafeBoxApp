# SafeBox — автономный менеджер паролей

## Оглавление

- [Что такое SafeBox](#что-такое-safebox)
- [Архитектура проекта](#архитектура-проекта)
- [Подпроекты](#подпроекты)
- [Требования](#требования)
- [Сборка и запуск](#сборка-и-запуск)
- [Как пользоваться](#как-пользоваться)
- [Безопасность](#безопасность)
- [Лицензия](#лицензия)
- [Связанные документы](#связанные-документы)

---

## Что такое SafeBox

SafeBox — автономный менеджер паролей с синхронизацией напрямую между устройствами по локальной сети. Все данные шифруются на устройстве и хранятся в локальных зашифрованных файлах; облако и сторонние серверы не используются. В одном хранилище — пароли, OTP-аккаунты, банковские карты, защищённые заметки и профили.

Репозиторий **SafeBoxApp** объединяет три подпроекта: основное Flutter-приложение `safebox`, браузерное расширение `browser_extension` для автозаполнения и `safebox_bridge` — native messaging host, связывающий расширение с приложением. Автозаполнение на desktop построено на связке «расширение → мост → приложение»; на Android используется системный `AutofillService`.

---

## Архитектура проекта

```mermaid
flowchart LR
  subgraph Browser["Браузер"]
    EXT["browser_extension<br/>Manifest V3"]
  end

  subgraph Host["safebox_bridge"]
    NH["native messaging host<br/>com.safebox.bridge"]
  end

  subgraph App["safebox"]
    IPC["IPC-сервер<br/>named pipe / Unix-сокет"]
    CORE["UI / хранилище / sync"]
  end

  EXT -- "sendNativeMessage<br/>JSON-кадр" --> NH
  NH -- "lookup / unlock<br/>через IPC" --> IPC
  IPC -- "passwords / ok / error" --> NH
  NH -- "stdout<br/>JSON-кадр" --> EXT
  IPC --- CORE
```

Поток данных при автозаполнении:

- `browser_extension` (service worker) вызывает `chrome.runtime.sendNativeMessage('com.safebox.bridge', …)` — браузер запускает native host и передаёт запрос кадром через `stdin`.
- `safebox_bridge` читает discovery-файл приложения, подключается к его IPC-серверу (named pipe в Windows или Unix-сокет в Linux) и проксирует запрос без изменений.
- `safebox` обрабатывает `lookup`/`unlock`, отвечает `passwords` / `ok` / `error`; мост возвращает ответ в `stdout` браузеру.
- Если приложение не запущено, мост сам пытается поднять его в трее и возвращает расширению `starting`.

Остальные подсистемы приложения (хранилище, синхронизация, криптография, UI) описаны в [`safebox/README.ru.md`](safebox/README.ru.md). Формат кадров, discovery/install-файлы и коды ошибок моста — в [`safebox_bridge/README.ru.md`](safebox_bridge/README.ru.md). Протокол и поведение расширения — в [`browser_extension/README.ru.md`](browser_extension/README.ru.md).

---

## Подпроекты

| Подпроект | Назначение | Стек | Версия | Документация |
| --- | --- | --- | --- | --- |
| [`safebox`](safebox/README.ru.md) | Основное приложение: локальное зашифрованное хранилище, CRUD записей, P2P-синхронизация по LAN, автозаполнение (desktop — через `safebox_bridge`, Android — через `AutofillService`), восстановление и аварийный доступ | Flutter (Dart `^3.9.0`), Riverpod, go_router, pointycastle, Freezed | 2.4.1 | [`safebox/README.ru.md`](safebox/README.ru.md) |
| [`safebox_bridge`](safebox_bridge/README.ru.md) | Native messaging host `com.safebox.bridge`: проксирует один JSON-кадр между браузером и приложением, при необходимости запускает приложение в трее | Dart (`^3.14.0`), FFI (Win32) | 2.0.1 | [`safebox_bridge/README.ru.md`](safebox_bridge/README.ru.md) |
| [`browser_extension`](browser_extension/README.ru.md) | Расширение Manifest V3: поиск полей логина/пароля, выпадающий список записей, окно разблокировки | JavaScript, Manifest V3, `chrome.runtime` / `chrome.windows` / `chrome.tabs` | 2.0.1 | [`browser_extension/README.ru.md`](browser_extension/README.ru.md) |

Платформы приложения: Android 11+, Windows 10, Linux (Ubuntu). iOS и macOS не поддерживаются. `safebox` зависит от `safebox_bridge` через path-зависимость `../safebox_bridge`, поэтому мост собирается до приложения.

---

## Требования

- **Flutter SDK** с Dart `^3.9.0` — для `safebox`.
- **Dart SDK** `^3.14.0` — для `safebox_bridge` (мост собирается как нативный исполняемый файл).
- **ОС:** Android 11+, Windows 10, Linux (Ubuntu). Сборка на desktop требует штатного тулчейна платформы (MSVC для Windows, стандартный Linux-тулчейн для Ubuntu); детали — в [`safebox/README.ru.md`](safebox/README.ru.md).
- **Браузер** с поддержкой Manifest V3 — для `browser_extension` (актуальная версия поддерживаемого браузера — в [`browser_extension/README.ru.md`](browser_extension/README.ru.md)).
- **Регистрация native host** — скриптами `safebox_bridge/register_host.ps1` (Windows) и `safebox_bridge/register_host.sh` (Linux); без неё автозаполнение не работает.

---

## Сборка и запуск

Готовых релизов и установочных пакетов (`.deb`/`.rpm`/`.apk`/`.exe`) пока нет — проект собирается из исходников вручную. CI и подпись релизов не настроены. Тестов в репозитории нет.

Клонирование репозитория:

```bash
git clone https://github.com/45474F52/SafeBoxApp.git
cd SafeBoxApp
```

### 1. Собрать `safebox_bridge`

```bash
cd safebox_bridge
dart pub get
dart compile exe bin/safebox_bridge.dart -o safebox_bridge      # Linux
# dart compile exe bin/safebox_bridge.dart -o safebox_bridge.exe   # Windows
```

Мост собирается первым: `safebox` подключает его как path-зависимость и на desktop требует готовый бинарник при сборке. Подробности — в [`safebox_bridge/README.ru.md`](safebox_bridge/README.ru.md).

### 2. Зарегистрировать native messaging host

Нужно для работы автозаполнения из браузера:

```bash
# Linux
./register_host.sh <extension-id> [bridge-path]

# Windows (PowerShell)
.\register_host.ps1 -ExtensionId <extension-id> `
  [-BridgePath .\safebox_bridge.exe] `
  [-ManifestPath .\com.safebox.bridge.json]
```

Параметры и поведение скриптов — в [`safebox_bridge/README.ru.md`](safebox_bridge/README.ru.md).

### 3. Собрать и запустить `safebox`

```bash
cd ../safebox
flutter pub get
flutter run                    # mobile / desktop
flutter build apk              # Android
flutter build windows          # Windows (нужен собранный safebox_bridge)
flutter build linux            # Linux  (нужен собранный safebox_bridge)
```

Ключ `--tray` прячет окно при старте. Подробности о сборке, точке входа и конфигурации платформ — в [`safebox/README.ru.md`](safebox/README.ru.md).

### 4. Загрузить `browser_extension`

Расширение распространяется как распакованный каталог (сборка не предусмотрена). Откройте страницу управления расширениями браузера, включите режим разработчика и загрузите каталог `browser_extension` как распакованное расширение. Порядок для конкретного браузера — в [`browser_extension/README.ru.md`](browser_extension/README.ru.md).

---

## Как пользоваться

Кратко: при первом запуске `safebox` создаётся мастер-пароль и показывается мнемоника BIP39 (12 слов) для восстановления доступа; записи группируются по разделам — **Пароли**, **OTP**, **Карты**, **Заметки**, **Профили**; синхронизация настраивается в разделе «Синхронизация» (P2P по LAN, с SAS-подтверждением при сопряжении); автозаполнение в браузере подключается через расширение и мост, на Android — через системный `AutofillService`.

Полное руководство пользователя — в [`safebox/README.ru.md`](safebox/README.ru.md) (раздел «Для пользователей»). Инструкции по расширению и мосту — в [`browser_extension/README.ru.md`](browser_extension/README.ru.md) и [`safebox_bridge/README.ru.md`](safebox_bridge/README.ru.md).

---

## Безопасность

Архитектура безопасности, криптографические спецификации, модель угроз, порядок ответственного раскрытия уязвимостей и рекомендации пользователям вынесены в отдельный документ — [`SECURITY.md`](SECURITY.md). Раздел о криптографии и управлении ключами в контексте приложения — в [`safebox/README.ru.md`](safebox/README.ru.md).

Контакт для сообщений об уязвимостях: **<dev.aes.274@gmail.com>**.

---

## Лицензия

Проект распространяется по лицензии [MIT](LICENSE). Copyright (c) 2025-2026 45474F52.

Лицензии сторонних компонентов и уведомления об авторских правах — в [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md).

---

## Связанные документы

- [`safebox/README.ru.md`](safebox/README.ru.md) — основное приложение: пользовательская часть, архитектура, синхронизация, автозаполнение.
- [`safebox_bridge/README.ru.md`](safebox_bridge/README.ru.md) — мост автозаполнения: протокол, файлы состояния, регистрация host.
- [`browser_extension/README.ru.md`](browser_extension/README.ru.md) — браузерное расширение: сценарии, протокол, разрешения.
- [`SECURITY.md`](SECURITY.md) — политика безопасности.
- [`LICENSE`](LICENSE) — текст лицензии MIT.
- [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) — лицензии сторонних компонентов.
- English version: [`README.md`](README.md).
