# SafeBox Bridge — native messaging host для автозаполнения

`com.safebox.bridge` — нативный messaging host, через который браузерное расширение [`browser_extension`](../browser_extension/README.ru.md) общается с основным приложением [`safebox`](../safebox/README.ru.md). Мост принимает один запрос от браузера через stdin, передаёт его приложению по локальному каналу (named pipe в Windows или Unix-сокет в Linux), возвращает ответ в stdout. При необходимости мост сам запускает приложение в трее.

Версия — **2.0.1** (см. `pubspec.yaml`).

## Оглавление

- [1. Назначение и место в монорепозитории](#1-назначение-и-место-в-монорепозитории)
- [2. Требования и совместимость](#2-требования-и-совместимость)
- [3. Архитектура и поток данных](#3-архитектура-и-поток-данных)
- [4. Протокол обмена](#4-протокол-обмена)
- [5. Структура кода и точки входа](#5-структура-кода-и-точки-входа)
- [6. Сборка, запуск и регистрация host](#6-сборка-запуск-и-регистрация-host)
- [7. Отладка и диагностика](#7-отладка-и-диагностика)
- [8. Безопасность](#8-безопасность)
- [9. Взаимодействие с safebox и browser_extension](#9-взаимодействие-с-safebox-и-browser_extension)
- [10. Связанные документы](#10-связанные-документы)

---

## 1. Назначение и место в монорепозитории

`safebox_bridge` — внутренний компонент SafeBoxApp, реализующий native messaging host с именем `com.safebox.bridge`. Пакет не публикуется отдельно (`publish_to: 'none'`).

Роль моста:

- принять от браузера одно сообщение (JSON-кадр) через stdin;
- найти запущенное приложение SafeBox через discovery-файл и передать ему запрос;
- при отсутствии приложения — попытаться запустить его в трее и вернуть браузеру `starting`;
- вернуть браузеру ровно одно сообщение через stdout.

Мост **не интерпретирует** содержимое запроса (поля `action`, `url`, `masterPassword` и т. д.): он проксирует исходный JSON-объект в приложение и возвращает его ответ. Семантика `lookup`/`unlock` определяется приложением и описана в README приложения и расширения. Единственные ошибки, которые мост формирует сам, — `not_running`, `starting` и `response too large` (см. раздел 4.6).

Мост не хранит учётные данные и мастер-пароль.

---

## 2. Требования и совместимость

- **Платформы**: Windows и Linux. Код содержит Windows-специфичный модуль `windows_pipe_io.dart` (Win32 FFI) и Unix-ветку (`Socket.connect` с `InternetAddressType.unix`).
- **Dart SDK**: `^3.14.0` (см. `pubspec.yaml`).
- **Зависимости**: `ffi` (для Win32 FFI).
- **Браузер**: расширение `browser_extension` (Manifest V3). Регистрация host выполняется скриптами `register_host.ps1` / `register_host.sh`.
- **Протокол**: версия `1` (`kAutofillProtocolVersion`).

---

## 3. Архитектура и поток данных

```mermaid
flowchart LR
  subgraph Browser["Браузер"]
    EXT["browser_extension<br/>(sendNativeMessage)"]
  end
  subgraph Bridge["safebox_bridge (stdio)"]
    STDIN["stdin: 1 кадр"]
    CORE["main(): discovery → транспорт"]
    LAUNCH["_tryLaunchApp()"]
    STDOUT["stdout: 1 кадр"]
  end
  subgraph FS["Файлы состояния"]
    DISC["autofill-&lt;instance&gt;.json"]
    INST["autofill-install-&lt;instance&gt;.json"]
    STAMP["autofill-launch-&lt;instance&gt;.stamp"]
  end
  subgraph App["safebox"]
    SOCK["Unix-сокет или named pipe"]
    TRAY["Приложение в трее (--tray)"]
  end

  EXT -- "stdin (кадр)" --> STDIN
  STDIN --> CORE
  CORE -- "читает" --> DISC
  CORE -- "читает при запуске" --> INST
  CORE -- "cooldown" --> STAMP
  CORE -- "запрос/ответ" --> SOCK
  SOCK --> App
  CORE -- "если not_running" --> LAUNCH
  LAUNCH -- "Process.start --tray" --> TRAY
  CORE --> STDOUT
  STDOUT -- "stdout (кадр)" --> EXT
```

Ключевые свойства:

- **Один запрос — один ответ.** Хост читает ровно один кадр из stdin и пишет ровно один кадр в stdout, затем завершается. Это соответствует семантике `chrome.runtime.sendNativeMessage`. Параллельные вызовы не поддерживаются и не предполагаются.
- **Discovery-файл создаёт приложение**, а не мост. Мост только читает его и переключается между транспортами `pipe` и `unix`.
- **Автозапуск** выполняется при отсутствии discovery-файла или при ответе `not_running` от приложения, с cooldown 20 с.
- **Логи** пишутся только в `stderr`; `stdout` зарезервирован под кадр протокола.

---

## 4. Протокол обмена

### 4.1. Транспорт и кадрирование сообщений

Обмен с браузером — native messaging поверх stdio. Каждое сообщение — кадр:

```text
+----------------+----------------------------------+
| 4 байта длины  |  UTF-8 JSON (payload)            |
| Endian.host    |  длина = payload.length          |
+----------------+----------------------------------+
```

- Длина — `uint32` в **native byte order** (`Endian.host`), только длина payload, без учёта 4 байт заголовка.
- Лимит размера сообщения — `kMaxAutofillMessageBytes = 1024 * 1024` (1 МиБ). Ограничение действует на **ответ host → Chrome**; при превышении мост подменяет ответ на `{ "error": "response too large" }`.
- Пустой кадр (`len == 0`) или длина больше лимита считаются некорректными; чтение возвращает `null`.
- Реализация: `encodeFrame` / `readFrameFromStream` в `lib/src/autofill_protocol.dart`.

Тот же формат кадра используется при обмене с приложением через Unix-сокет (`readFrameFromStream` / `encodeFrame`) и через named pipe (`readPipeFrame` / `writePipeFrame` в `windows_pipe_io.dart`).

### 4.2. Файлы состояния: discovery, install, launch stamp

Все пути вычисляются в `AutofillPaths` (без `path_provider`) и зависят от «инстанса».

**Инстанс** (`AutofillPaths.instance`):

- берётся из переменной окружения `SAFEBOX_INSTANCE`;
- очищается от символов вне `[A-Za-z0-9_-]`;
- пустое значение заменяется на `default`.

**Базовый каталог** (`AutofillPaths.baseDir()`):

| Платформа | Каталог |
| --- | --- |
| Windows | `%APPDATA%\SafeBox` |
| Linux | `$XDG_RUNTIME_DIR/safebox`, если `XDG_RUNTIME_DIR` задан; иначе `$HOME/.safebox` |

Если `APPDATA` / `HOME` не заданы, выбрасывается `StateError`.

**Файлы и адреса** (в базовом каталоге):

| Метод | Имя | Назначение |
| --- | --- | --- |
| `discoveryFile()` | `autofill-<instance>.json` | Адрес запущенного приложения (`AutofillEndpoint`). Создаётся приложением. |
| `installFile()` | `autofill-install-<instance>.json` | Путь к исполняемому файлу приложения (`AutofillInstall`). Создаётся приложением. |
| `launchStampFile()` | `autofill-launch-<instance>.stamp` | Время последней попытки автозапуска (ISO-8601), для cooldown. |
| `socketPath()` | `autofill-<instance>.sock` | Путь Unix-сокета. |
| `newPipeName()` | `\\.\pipe\safebox_autofill_<instance>_<8 hex nonce>` | Имя named pipe (Windows), случайный nonce. |

**`AutofillEndpoint`** (discovery):

```json
{
  "version": 1,
  "transport": "pipe" | "unix",
  "address": "<имя pipe или путь сокета>",
  "pid": 12345,
  "instance": "default"
}
```

**`AutofillInstall`** (install):

```json
{
  "version": 1,
  "appPath": "<абсолютный путь к исполняемому файлу safebox>",
  "instance": "default"
}
```

### 4.3. Взаимодействие с приложением через pipe / Unix-сокет

Мост читает discovery-файл и выбирает транспорт по полю `transport`.

**Unix-сокет** (`_viaUnix`):

- `Socket.connect(InternetAddress(path, type: unix), 0, timeout: 3s)`;
- отправка кадра `encodeFrame(req)`, `flush`;
- чтение одного кадра `readFrameFromStream`;
- при `null` или исключении — `{ "error": "not_running" }`; сокет закрывается в `finally`.

**Named pipe** (`_viaPipe`, Windows):

- `openPipeClient(name, timeoutMs: 2000)` — `CreateFileW` с `GENERIC_READ | GENERIC_WRITE`, `OPEN_EXISTING`; при `ERROR_PIPE_BUSY` (231) повтор с шагом 50 мс до истечения таймаута;
- `writePipeFrame` + `flushPipe` (`FlushFileBuffers`);
- `readPipeFrame`;
- при `null` или ошибке — `{ "error": "not_running" }`; хендл закрывается в `finally`.

В обоих случаях мост передаёт **исходный JSON-объект запроса** без изменений (копия `Map<String, dynamic>.from(request)`).

**Серверная сторона (реализуется в `safebox`)**. Для полноты картины протокола:

- **Unix**: `ServerSocket.bind` на `AutofillPaths.socketPath()`; каталог создаётся с правами `0700`, сокет — `0600`. Устаревший файл сокета удаляется перед `bind`. На каждое подключение сервер читает один кадр, вызывает обработчик и пишет один кадр-ответ.
- **Windows**: named pipe создаётся в отдельном изоляте; цикл `connectPipe` → `readPipeFrame` → обработчик → `writePipeFrame` → `disconnectPipe`. Служебное действие `{ "action": "__shutdown" }` используется для штатной остановки сервера.
- Сервер обрабатывает подключения последовательно; параллельные запросы к нему не предполагаются.

### 4.4. Автозапуск приложения

`_tryLaunchApp()` вызывается, если discovery-файла нет или приложение ответило `not_running`.

Алгоритм:

1. Прочитать `installFile()`. Если файла нет — вернуть `null` (автозаполнение выключено в приложении; мост ответит `not_running`).
2. Разобрать `AutofillInstall`; если `appPath` не существует — вернуть `null`.
3. Проверить `launchStampFile()`: если файл есть и с момента его изменения прошло меньше `_launchCooldown = 20 s` — вернуть `{ "error": "starting" }` без запуска нового процесса.
4. Записать в stamp текущее время (ISO-8601), создав родительские каталоги.
5. `Process.start(appPath, ['--tray'], mode: ProcessStartMode.detached)` — отдельный процесс, чтобы Chrome не убил приложение вместе с хостом.
6. Вернуть `{ "error": "starting" }`.

Исключения логируются в `stderr` и приводят к `null`.

### 4.5. Сообщения и направления

Мост — прозрачный прокси. Направления и содержимое:

| Направление | Кадр | Кто формирует |
| --- | --- | --- |
| `browser_extension → bridge` | `{ "action": "lookup", "url": "..." }` | расширение |
| `browser_extension → bridge` | `{ "action": "unlock", "masterPassword": "..." }` | расширение |
| `bridge → safebox` | тот же объект, что получен от расширения | bridge (passthrough) |
| `safebox → bridge` | `{ "passwords": [...] }` / `{ "ok": true }` / `{ "error": "..." }` | приложение |
| `bridge → browser_extension` | ответ приложения либо синтезированная ошибка моста | bridge |

Семантика `action` и формат `passwords` определены приложением; см. раздел [9](#9-взаимодействие-с-safebox-и-browser_extension).

### 4.6. Обработка ошибок и коды ответов

Мост формирует следующие ответы самостоятельно:

| Условие | Ответ |
| --- | --- |
| Discovery-файла нет, и `_tryLaunchApp()` вернул `null` | `{ "error": "not_running" }` |
| Discovery есть, транспорт вернул `not_running` (сокет/pipe недоступен или ответ пуст), и запуск не удался | `{ "error": "not_running" }` |
| Приложение не запущено, автозапуск выполнен или активен cooldown | `{ "error": "starting" }` |
| Любое исключение в `main()` | `{ "error": "not_running" }` |
| Размер ответа > `kMaxAutofillMessageBytes` | `{ "error": "response too large" }` |

Ответы приложения (в том числе `{ "error": "locked" }`, `{ "error": "wrong_password" }`, `{ "error": "throttled" }` и т. п.) мост передаёт без изменений.

Логика ветвления в `main()`:

```text
request = readFrameFromStream(stdin)
if discoveryFile missing:
    response = _tryLaunchApp() ?? { error: not_running }
else:
    endpoint = parse(discovery)
    response = dispatch(endpoint.transport, endpoint.address, request)
    if response.error == "not_running":
        response = _tryLaunchApp() ?? response
response = sizeCheck(response)
writeFrame(stdout, response); flush
```

### 4.7. Сопоставление URL (`AutofillMatcher`)

В `autofill_protocol.dart` есть утилита `AutofillMatcher.matches(pageUrl, itemUrl)`:

- извлекает host; если схема отсутствует, подставляет `https://`;
- приводит к нижнему регистру, отбрасывает префикс `www.`;
- считает совпадением точное равенство хостов или вложенность поддомена в любую сторону: `p == i`, `p.endsWith('.' + i)`, `i.endsWith('.' + p)`.

Мост эту функцию не вызывает; она предназначена для приложения (фильтрация записей по URL).

---

## 5. Структура кода и точки входа

```plaintext
safebox_bridge/
├── bin/
│   └── safebox_bridge.dart        # Точка входа: stdin → discovery → транспорт → stdout
├── lib/
│   ├── autofill_ipc.dart          # Barrel-export: protocol + windows_pipe_io
│   └── src/
│       ├── autofill_protocol.dart # Константы, AutofillPaths, Install, Endpoint, кадры, Matcher
│       └── windows_pipe_io.dart   # Win32 FFI: named pipe server/client, SDDL, чтение/запись кадров
├── register_host.ps1              # Регистрация host в Chrome (Windows, реестр)
├── register_host.sh               # Регистрация host в Chrome/Chromium (Linux)
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
├── .metadata
└── .gitignore
```

Точка входа — `bin/safebox_bridge.dart`, функция `main(List<String> args)`:

1. `readFrameFromStream(stdin)` — если `null`, лог `no request on stdin` и выход.
2. Чтение discovery, выбор транспорта, при необходимости автозапуск.
3. Проверка размера ответа и запись кадра в `stdout`.

`lib/autofill_ipc.dart` — только реэкспорт:

```dart
export 'src/autofill_protocol.dart';
export 'src/windows_pipe_io.dart';
```

Ключевые константы (`autofill_protocol.dart`):

| Константа | Значение | Назначение |
| --- | --- | --- |
| `kAutofillHostName` | `com.safebox.bridge` | Имя native messaging host |
| `kAutofillProtocolVersion` | `1` | Версия протокола в файлах состояния |
| `kMaxAutofillMessageBytes` | `1024 * 1024` | Лимит размера сообщения host → Chrome |
| `kAutofillMaxResults` | `50` | Ограничение числа записей; используется приложением |

`windows_pipe_io.dart` предоставляет публичный API:

- сервер: `createServerPipe(name)`, `connectPipe(h)`, `flushPipe(h)`, `disconnectPipe(h)`, `closePipeHandle(h)`, `pipeLastError()`;
- клиент: `openPipeClient(name, {timeoutMs = 2000})`;
- кадры: `readPipeFrame(h)`, `writePipeFrame(h, msg)`.

Серверная часть используется приложением; мост использует клиентскую.

---

## 6. Сборка, запуск и регистрация host

### 6.1. Сборка

Компиляция в нативный исполняемый файл:

```bash
# Linux
dart compile exe bin/safebox_bridge.dart -o safebox_bridge

# Windows
dart compile exe bin/safebox_bridge.dart -o safebox_bridge.exe
```

Зависимости подтягиваются через `dart pub get`.

### 6.2. Регистрация native messaging host

**Windows** (`register_host.ps1`):

```powershell
.\register_host.ps1 -ExtensionId <chrome-extension-id> `
  [-BridgePath .\safebox_bridge.exe] `
  [-ManifestPath .\com.safebox.bridge.json]
```

Скрипт:

- формирует `com.safebox.bridge.json` с полями `name`, `description`, `path`, `type: "stdio"`, `allowed_origins: ["chrome-extension://<ExtensionId>/"]`;
- пишет в реестр `HKCU\Software\Google\Chrome\NativeMessagingHosts\com.safebox.bridge` значение по умолчанию = путь к манифесту.

`BridgePath` по умолчанию — `safebox_bridge.exe` рядом со скриптом; путь разрешается через `Resolve-Path`.

**Linux** (`register_host.sh`):

```bash
./register_host.sh <extension-id> [bridge-path]
```

Скрипт:

- делает `chmod +x` для bridge;
- формирует манифест с тем же содержимым;
- копирует `com.safebox.bridge.json` в:
  - `~/.config/google-chrome/NativeMessagingHosts`;
  - `~/.config/chromium/NativeMessagingHosts`.

`bridge-path` по умолчанию — `safebox_bridge` рядом со скриптом; путь нормализуется через `realpath`.

### 6.3. Запуск

Мост не запускается вручную: его запускает браузер при вызове `chrome.runtime.sendNativeMessage('com.safebox.bridge', ...)` из расширения.

---

## 7. Отладка и диагностика

- **Логи моста** пишутся в `stderr` с префиксом `[safebox_bridge]`: `no request on stdin`, `unix connect failed: <Type>`, `pipe open failed: <код>`, `launch failed: <Type>`, `error: <Type>`.
- **stdout** должен содержать только один кадр протокола; посторонний вывод в stdout нарушит обмен.
- **Проверка discovery**: убедитесь, что файл `autofill-<instance>.json` существует в базовом каталоге (см. 4.2) и содержит корректный `transport`/`address`.
- **Проверка install**: файл `autofill-install-<instance>.json` должен указывать на существующий `appPath`; иначе автозапуск не сработает и мост вернёт `not_running`.
- **Cooldown автозапуска**: если ответ `starting` не сменяется на успех, проверьте `autofill-launch-<instance>.stamp` — повторный запуск возможен не чаще раза в 20 с.
- **Windows pipe**: `openPipeClient` возвращает `-1` при неудаче; `pipeLastError()` даёт код Win32 (`ERROR_PIPE_BUSY = 231` обрабатывается ретраем).
- **Пустой ответ приложения** трактуется как `not_running` (`readFrameFromStream`/`readPipeFrame` вернули `null`).

---

## 8. Безопасность

- **Права named pipe (Windows).** Серверный pipe создаётся с дескриптором безопасности SDDL `D:P(D;;GA;;;NU)(A;;GA;;;$sid)`: запрет доступа для `NETWORK`, разрешение полного доступа (`GENERIC_ALL`) только текущему пользователю (`$sid` получается через `OpenProcessToken` → `GetTokenInformation(TokenUser)` → `ConvertSidToStringSidW`). Это исключает подключение из сети и от других пользователей.
- **Права Unix-сокета.** Каталог создаётся с правами `0700`, сокет — `0600`.
- **Ограничение источника.** Манифест host содержит `allowed_origins: ["chrome-extension://<ExtensionId>/"]` — браузер запускает host только для указанного расширения.
- **Лимит размера.** Входящие кадры ограничены `kMaxAutofillMessageBytes`; ответ больше лимита заменяется на `response too large`.
- **Отсутствие хранения секретов.** Мост не сохраняет запросы и ответы; мастер-пароль проходит транзитом и в логах не фиксируется.
- **Отдельный запуск.** Приложение стартует в режиме `detached`, чтобы не зависеть от времени жизни процесса хоста.

---

## 9. Взаимодействие с safebox и browser_extension

### 9.1. С приложением `safebox`

- Приложение создаёт `autofill-<instance>.json` (endpoint) и `autofill-install-<instance>.json` (путь к исполняемому файлу).
- Приложение поднимает сервер named pipe (Windows, `createServerPipe`/`connectPipe`) или Unix-сокет по пути `AutofillPaths.socketPath()`.
- Приложение принимает запросы `lookup` и `unlock` и формирует ответы; семантика и формат `passwords` описаны в [`../safebox/README.ru.md`](../safebox/README.ru.md).
- Константа `kAutofillMaxResults = 50` и утилита `AutofillMatcher` предназначены для использования приложением.

### 9.2. С расширением `browser_extension`

- Расширение вызывает `chrome.runtime.sendNativeMessage('com.safebox.bridge', request)`; мост возвращает один кадр-ответ.
- Расширение ожидает ответы вида `{ passwords: [...] }`, `{ ok: true }`, `{ error: "locked" | "starting" | ... }`; обработка состояний `locked` и `starting`, повторы и UI описаны в [`../browser_extension/README.ru.md`](../browser_extension/README.ru.md).
- `starting` может быть как синтезирован мостом при автозапуске (раздел 4.4), так и возвращён приложением.
- `not_running` — ошибка уровня моста; расширение трактует её как недоступность приложения.

### 9.3. Сводная таблица ошибок

| Код | Источник | Значение |
| --- | --- | --- |
| `not_running` | bridge | Приложение не запущено и не удалось запустить; либо транспорт недоступен |
| `starting` | bridge | Автозапуск выполнен или активен cooldown 20 с |
| `response too large` | bridge | Ответ приложения превысил 1 МиБ |
| `locked` | safebox | Хранилище заблокировано |
| `wrong_password` | safebox | Неверный мастер-пароль |
| `throttled` | safebox | Превышен лимит попыток разблокировки |
| прочие строки | safebox | Ошибки приложения, передаются без изменений |

---

## 10. Связанные документы

- [Обзор монорепозитория SafeBoxApp](../README.ru.md)
- [Основное приложение `safebox`](../safebox/README.ru.md)
- [Расширение `browser_extension`](../browser_extension/README.ru.md)
- English version: [README.md](README.md)
