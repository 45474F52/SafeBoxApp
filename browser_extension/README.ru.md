# SafeBox Autofill — расширение для браузеров

Расширение Manifest V3, добавляющее автозаполнение логинов и паролей из SafeBox на веб-страницах. Учётные данные не хранятся в расширении: оно запрашивает их у локального приложения SafeBox через native messaging host `com.safebox.bridge` (подпроект [`safebox_bridge`](../safebox_bridge/README.ru.md)).

Версия расширения — **2.0.1**.

## Оглавление

- [1. Назначение и область действия](#1-назначение-и-область-действия)
- [2. Требования и совместимость](#2-требования-и-совместимость)
- [3. Установка расширения](#3-установка-расширения)
- [4. Пользовательские сценарии](#4-пользовательские-сценарии)
- [5. Разрешения и их обоснование](#5-разрешения-и-их-обоснование)
- [6. Архитектура расширения](#6-архитектура-расширения)
- [7. Манифест: структура и ключевые поля](#7-манифест-структура-и-ключевые-поля)
- [8. Скрипты: background, content, popup](#8-скрипты-background-content-popup)
- [9. Используемые браузерные API](#9-используемые-браузерные-api)
- [10. Протокол взаимодействия с safebox_bridge](#10-протокол-взаимодействия-с-safebox_bridge)
- [11. Сборка, загрузка и отладка](#11-сборка-загрузка-и-отладка)
- [12. Безопасность и ограничения](#12-безопасность-и-ограничения)
- [13. Структура репозитория](#13-структура-репозитория)
- [14. Связанные документы](#14-связанные-документы)

---

## 1. Назначение и область действия

`browser_extension` — подпроект монорепозитория SafeBoxApp, реализующий расширение браузера **SafeBox Autofill**.

Функции:

- обнаружение полей логина и пароля на веб-страницах;
- запрос сохранённых учётных записей у SafeBox через native messaging;
- выпадающий список записей под активным полем и заполнение выбранной записи;
- обработка состояний «приложение заблокировано» и «приложение запускается».

Расширение не хранит мастер-пароль и учётные данные: они передаются в SafeBox через native host `com.safebox.bridge`.

---

## 2. Требования и совместимость

- **Manifest V3** — тестировалось только в Microsoft Edge. Поддержка не-Chromium браузеров на данный момент отсутствует, но запланирована.
- **Native messaging host** `com.safebox.bridge`. Скрипты регистрации хоста находятся в подпроекте [`safebox_bridge`](../safebox_bridge/README.ru.md); без зарегистрированного хоста запросы `lookup`/`unlock` завершатся ошибкой.
- **Локализация**: русский и английский, выбираются по `navigator.language` (префикс `ru` → русский, иначе английский). Каталог `_locales` не используется.

---

## 3. Установка расширения

Расширение распространяется как распакованный каталог (сборка в репозитории не предусмотрена — см. раздел [11](#11-сборка-загрузка-и-отладка)).

1. Убедитесь, что установлен и зарегистрирован native host `com.safebox.bridge`.
2. Откройте страницу управления расширениями (например, `edge://extensions`).
3. Включите режим разработчика.
4. Нажмите «Загрузить распакованное расширение» и укажите каталог `browser_extension`.
5. Убедитесь, что расширение **SafeBox Autofill** версии 2.0.1 появилось в списке и включено.

---

## 4. Пользовательские сценарии

### 4.1. Фокус на поле ввода

`content.js` слушает `focusin` и определяет поле:

- **пароль** — `<input type="password">`;
- **логин** — `<input>` с типом `text`, `email`, `tel` или без типа, если у него `autocomplete="username"`/`email` либо в той же форме/документе есть поле пароля, и логин-поле идёт в DOM раньше него.

При фокусе на подходящем поле расширение отправляет `safebox_lookup` с URL страницы.

### 4.2. Выпадающий список и заполнение

При непустом `passwords` под полем открывается список записей. Строка показывает `title` (иначе `username`, иначе «(без названия)») и подзаголовок `username`.

При выборе записи:

- в поле логина и поле пароля пишутся `username` и `password`;
- значения устанавливаются через нативный сеттер `value` с событиями `input` и `change` (совместимо с React/Vue и подобными);
- фокус переводится на поле пароля;
- список закрывается.

Для поля пароля логин ищется как ближайшее предшествующее видимое и активное поле подходящего типа в той же форме/документе; для поля логина пароль ищется в той же форме/документе.

### 4.3. Состояния «заблокировано» и «запускается»

- `error: "locked"` → в списке строки «SafeBox заблокирован» и «Разблокировать». Клик открывает окно `unlock.html`.
- `error: "starting"` → строка «Запускаю SafeBox…» и повтор запроса через 1,5 с, не более 10 попыток подряд; повтор только если поле всё ещё в фокусе. При успешном ответе счётчик сбрасывается.

### 4.4. Закрытие списка и позиционирование

Список закрывается по `Escape`, по `pointerdown` вне списка и поля-якоря, а также при запросе к другому полю. При прокрутке и изменении размера окна список перепозиционируется под полем.

### 4.5. Поведение после разблокировки

После успешной разблокировки `background.js` шлёт в исходную вкладку `safebox_unlocked`. `content.js`, если поле-якорь ещё есть, закрывает список и повторяет `safebox_lookup`.

---

## 5. Разрешения и их обоснование

| Разрешение / поле манифеста | Назначение по коду |
| --- | --- |
| `nativeMessaging` | Обмен с `com.safebox.bridge` через `chrome.runtime.sendNativeMessage` (`background.js`). |
| `tabs` | Отправка `safebox_unlocked` в исходную вкладку (`background.js`). |
| `content_scripts.matches` (`http://*/*`, `https://*/*`) | Инъекция `content.js` и `styles.css` во все HTTP/HTTPS-страницы. |
| `content_scripts.all_frames: true` | Скрипт выполняется во всех фреймах. |
| `content_scripts.run_at: document_idle` | Инъекция после загрузки документа. |
| `content_security_policy.extension_pages` | `script-src 'self'`, `object-src 'self'`, `connect-src 'self' http://127.0.0.1:1104 ws://127.0.0.1:1104`. |

Объявлены в манифесте, но в коде не используются и планируются к удалению: `activeTab`, `scripting`, `storage`, `host_permissions: http://127.0.0.1:1104/*`.

---

## 6. Архитектура расширения

```mermaid
flowchart LR
  subgraph Page["Веб-страница"]
    CS["content.js"]
    UI["DOM: .safebox-autofill-dropdown"]
  end
  subgraph Ext["Расширение"]
    BG["background.js (service worker)"]
    UP["unlock.html + unlock.js"]
  end
  BR["native host com.safebox.bridge"]
  APP["SafeBox"]

  CS -- "safebox_lookup / safebox_unlock" --> BG
  BG -- "safebox_unlocked" --> CS
  CS --> UI
  BG -- "sendNativeMessage" --> BR
  BR --> APP
  BG -- "chrome.windows.create" --> UP
  UP -- "safebox_unlock_submit" --> BG
```

- **`content.js` + `styles.css`** — работают в контексте страницы: находят поля, показывают список, заполняют значения.
- **`background.js`** — service worker: принимает сообщения, обращается к native host, управляет окном разблокировки.
- **`unlock.html` + `unlock.js`** — окно ввода мастер-пароля, открываемое через `chrome.windows.create({ type: 'popup' })`.

Ключа `action` в манифесте нет — отдельной popup-панели браузера нет.

---

## 7. Манифест: структура и ключевые поля

Файл `manifest.json`:

- `manifest_version: 3`
- `name: "SafeBox Autofill"`
- `version: "2.0.1"`
- `description: "SafeBox autofill via native messaging."`
- `permissions: ["nativeMessaging", "activeTab", "scripting", "storage", "tabs"]`
- `host_permissions: ["http://127.0.0.1:1104/*"]`
- `content_security_policy.extension_pages`: `script-src 'self'; object-src 'self'; connect-src 'self' http://127.0.0.1:1104 ws://127.0.0.1:1104`
- `background.service_worker: "background.js"`
- `content_scripts`: один блок — `matches: ["http://*/*", "https://*/*"]`, `js: ["content.js"]`, `css: ["styles.css"]`, `run_at: "document_idle"`, `all_frames: true`

---

## 8. Скрипты: background, content, popup

### `background.js` (service worker)

- `HOST = 'com.safebox.bridge'`; обёртка `native(req, cb)` над `sendNativeMessage` возвращает `{ error: message }` при `lastError` и `{ error: 'empty' }` при пустом ответе.
- `safebox_lookup` → `native({ action: 'lookup', url })`, ответ через `sendResponse`.
- `safebox_unlock` → запоминает `sender.tab.id`, открывает `unlock.html` (`type: 'popup'`, 380×260, `focused: true`), отвечает `{ ok: true }`.
- `safebox_unlock_submit` → `native({ action: 'unlock', masterPassword })`; при `resp.ok` закрывает окно разблокировки и шлёт `safebox_unlocked` в исходную вкладку. Если исходная вкладка неизвестна (`unlockTabId == null`), отправка не выполняется — no-op.

### `content.js` (content script)

- Локализация по `navigator.language`; `USER_TYPES = {text, email, tel, ''}`, `MAX_RETRIES = 10`.
- Определение полей: `isPw`, `isUser`, `findUsernameField`.
- `suppressBrowserAutofill` выставляет `autocomplete="new-password"` для пароля и `off` для остальных.
- `setNativeValue` — нативный сеттер `value` + события `input` и `change`; `fill` заполняет пару логин/пароль и переводит фокус.
- `render`/`position`/`row` создают и позиционируют `.safebox-autofill-dropdown` (`.safebox-autofill-item`, `-title`, `-sub`) под полем с учётом прокрутки.
- `lookup` обрабатывает ответы bridge (`starting` → повтор, `locked` → строка разблокировки, пустой список → закрыть, непустой → список).
- `scheduleRetry` — таймер 1,5 с, максимум 10 попыток, повтор только при сохранении фокуса.
- Глобальные слушатели: `focusin`, `pointerdown` (capture), `keydown` (`Escape`), `scroll`/`resize`.
- На `safebox_unlocked` от background — закрыть список и повторить `lookup` для поля-якоря.
- После заполнения `focusin` игнорируется 500 мс (`suppressUntil`).

### `unlock.html` / `unlock.js` (окно разблокировки)

Страница с полем мастер-пароля, кнопкой и областью ошибки; стили встроены в HTML. `unlock.js` локализует подписи, по кнопке или `Enter` шлёт `safebox_unlock_submit`, блокирует кнопку на время запроса и очищает поле. Ошибки: `wrong_password` → «Неверный пароль», `throttled` → «Слишком часто, подождите», иное → «Приложение недоступно». Окно закрывает `background.js` при успехе.

---

## 9. Используемые браузерные API

- `chrome.runtime`: `sendMessage`, `onMessage`, `lastError`, `getURL`, `sendNativeMessage`.
- `chrome.windows`: `create`, `remove`.
- `chrome.tabs`: `sendMessage`.
- DOM/Web: `navigator.language`, `addEventListener` (`focusin`, `pointerdown`, `keydown`, `scroll`, `resize`), `createElement`, `getBoundingClientRect`, `requestAnimationFrame`, нативный сеттер `value`, `Event('input')`, `Event('change')`.

В просмотренных скриптах не используются `chrome.scripting`, `chrome.storage`, `chrome.action`, `fetch`/`WebSocket` к `127.0.0.1:1104`.

---

## 10. Протокол взаимодействия с safebox_bridge

### Транспорт

Native messaging, хост `com.safebox.bridge`; одноразовые запросы через `chrome.runtime.sendNativeMessage`; JSON-объекты. Ошибки транспорта — `{ error: <строка> }`, в том числе `{ error: 'empty' }` при пустом ответе.

### Расширение → bridge

| `action` | Поля | Назначение |
| --- | --- | --- |
| `lookup` | `url: string` | Запрос записей для URL. |
| `unlock` | `masterPassword: string` | Попытка разблокировки хранилища. |

### Bridge → расширение

`lookup`:

- `{ passwords: Array<{ title?, username?, password? }> }` — список записей; поля `title`, `username`, `password` гарантируются хостом;
- `{ error: "locked" }` — хранилище заблокировано;
- `{ error: "starting" }` — приложение запускается;
- `{ error: <строка> }` — прочие ошибки.

`unlock`:

- `{ ok: true }` — успех;
- `{ error: "wrong_password" }` — неверный мастер-пароль;
- `{ error: "throttled" }` — превышен лимит попыток;
- `{ error: <строка> }` — прочие ошибки.

### Внутренние сообщения расширения

| Тип | Направление | Поля | Ответ |
| --- | --- | --- | --- |
| `safebox_lookup` | content → background | `url?: string` | ответ bridge для `lookup` |
| `safebox_unlock` | content → background | — | `{ ok: true }` |
| `safebox_unlock_submit` | unlock.html → background | `masterPassword: string` | ответ bridge для `unlock` |
| `safebox_unlocked` | background → content (вкладка) | — | нет |

### Последовательность запроса и разблокировки

```mermaid
sequenceDiagram
  participant U as Пользователь
  participant C as content.js
  participant B as background.js
  participant N as com.safebox.bridge
  U->>C: фокус в поле
  C->>B: safebox_lookup {url}
  B->>N: {action:"lookup", url}
  N-->>B: passwords | error
  B-->>C: ответ
  alt error = "locked"
    U->>C: «Разблокировать»
    C->>B: safebox_unlock
    B->>U: окно unlock.html
    U->>B: safebox_unlock_submit {masterPassword}
    B->>N: {action:"unlock", masterPassword}
    N-->>B: {ok:true}
    B->>C: safebox_unlocked
    C->>B: safebox_lookup (повтор)
  end
```

---

## 11. Сборка, загрузка и отладка

**Сборка.** Скриптов сборки и зависимостей нет: расширение загружается как распакованный каталог. Упаковка (zip/crx) не проработана.

**Загрузка.** См. раздел [3](#3-установка-расширения).

**Отладка.**

- `background.js` — `edge://extensions` → карточка расширения → «Inspect views: service worker».
- `content.js` — DevTools страницы, консоль в контексте расширения; DOM списка — `.safebox-autofill-dropdown` в `document.body`.
- `unlock.html` — правый клик по окну → «Inspect».
- Native host — убедитесь, что `com.safebox.bridge` зарегистрирован и отвечает на `lookup`/`unlock`; `{ error: 'empty' }` означает пустой ответ хоста.

---

## 12. Безопасность и ограничения

- **CSP** `extension_pages` разрешает скрипты и объекты только с `'self'`, соединения — с `'self'`, `http://127.0.0.1:1104`, `ws://127.0.0.1:1104`.
- **Мастер-пароль** передаётся только через `chrome.runtime.sendMessage` и native messaging; после отправки поле очищается.
- **Учётные данные не сохраняются** в расширении; список записей живёт только в DOM и удаляется при закрытии.
- **Инъекция на все HTTP/HTTPS-страницы и все фреймы** (`all_frames: true`) — текущее намеренное поведение; ограничения по доменам не рассматриваются.
- **Подавление автозаполнения браузера** через `autocomplete` — не механизм безопасности, а предотвращение конфликта с встроенным менеджером паролей.
- **Ограничение повторов**: не более 10 попыток `lookup` при `starting` с интервалом 1,5 с.

---

## 13. Структура репозитория

```plaintext
browser_extension/
├── manifest.json      # Манифест MV3: разрешения, content_scripts, service worker, CSP
├── background.js      # Service worker: native messaging, окно разблокировки, маршрутизация сообщений
├── content.js         # Content-скрипт: детекция полей, dropdown, заполнение, повторы
├── styles.css         # Стили выпадающего списка (.safebox-autofill-*)
├── unlock.html        # Страница окна разблокировки
├── unlock.js          # Логика формы мастер-пароля, локализация, обработка ошибок
└── .gitignore         # Правила игнорирования Git
```

---

## 14. Связанные документы

- [Обзор монорепозитория SafeBoxApp](../README.ru.md)
- [Основное приложение `safebox`](../safebox/README.ru.md)
- [Мост автозаполнения `safebox_bridge`](../safebox_bridge/README.ru.md)
- English version: [README.md](README.md)
