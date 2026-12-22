# SafeBox — основное приложение

Локальный менеджер паролей и защищённого хранилища с P2P-синхронизацией в локальной сети. Flutter-приложение монорепозитория SafeBoxApp; поддерживаемые платформы — Android, Windows, Linux.

Версия — **2.4.1** (см. `pubspec.yaml`). Dart SDK — `^3.9.0`.

## Оглавление

- [1. Обзор](#1-обзор)
- [2. Для пользователей](#2-для-пользователей)
- [3. Для разработчиков](#3-для-разработчиков)
- [4. Взаимодействие с другими подпроектами](#4-взаимодействие-с-другими-подпроектами)
- [5. Связанные документы](#5-связанные-документы)

---

## 1. Обзор

SafeBox хранит пароли, OTP-аккаунты, банковские карты, защищённые заметки и удостоверения личности локально, в зашифрованном виде. Синхронизация — напрямую между устройствами по локальной сети, без облака. Автозаполнение в браузере работает через связку [`safebox_bridge`](../safebox_bridge/README.ru.md) ↔ [`browser_extension`](../browser_extension/README.ru.md); на Android — через системный `AutofillService`.

---

## 2. Для пользователей

### 2.1. Установка и первый запуск

Сборки — на странице Releases (см. корневой [README](../README.ru.md)). Платформы: Android (11+), Windows, Linux. iOS/macOS не поддерживаются.

При первом запуске открывается экран создания мастер-пароля. После создания приложение показывает **мнемонику** (12 слов) — сохраните её на физическом носителе: она нужна для восстановления доступа. На desktop можно запускать приложение свёрнутым в трей: ключ `--tray`.

### 2.2. Мастер-пароль и восстановление

Мастер-пароль (минимум 8 символов) шифрует мнемонику, из которой выводится ключ шифрования хранилища. Смена мастер-пароля перешифровывает только обёртку ключа; сами данные не перешифровываются.

Восстановление доступа:

- ввод мнемоники;
- фрагменты схемы Шамира (настраивается вручную);
- аварийный доступ (Digital Legacy) — срабатывает после заданного порога неактивности (7–90 дней) и позволяет доверенным контактам восстановить доступ по фрагментам.

При неудачных попытках входа действует прогрессивная блокировка: 3 свободные попытки, затем 30 с, 5 мин, 30 мин и далее 2 ч. Оставшееся время показывается на экране входа.

### 2.3. Записи

Пять разделов: **Пароли**, **OTP**, **Карты**, **Заметки**, **Профили**. В каждом — CRUD, поиск, фильтры, сортировка, множественное выделение, мягкое удаление и восстановление. История изменений хранится отдельно и позволяет откатывать версии.

### 2.4. Безопасность

- **Автоблокировка** по бездействию.
- **Биометрия** (mobile) для разблокировки.
- **Защита от скриншотов** (mobile; по умолчанию включена).
- **Безопасная клавиатура** для ввода секретов.
- **Критическая секция**: во время смены мастер-пароля или экспорта автоблокировка пропускает такт.
- **Журнал аудита** и **проверка целостности** — в настройках.

### 2.5. Проверка безопасности и утечки

Раздел «Безопасность»: анализ надёжности паролей, поиск слабых и повторяющихся, проверка утечек через HIBP (Have I Been Pwned). HIBP — единственное место, где приложение обращается в интернет; запрос выполняется по явному действию пользователя.

### 2.6. Синхронизация между устройствами

P2P по локальной сети (HTTP), без интернета. Точка входа — раздел «Синхронизация».

- **Обнаружение** — UDP-анонсы в локальной сети; устройства видят друг друга автоматически.
- **Сопряжение** — через обнаружение. Обе стороны подтверждают друг друга и **сравнивают SAS-код** (6 цифр) — защита от MITM.
- **Обмен** — изменения передаются батчами; слияние — LWW (last-write-wins) с векторными часами; удаления распространяются как tombstone-записи.
- **Доверенные устройства** запоминаются и переподключаются без SAS.

Синхронизируются все пять типов записей и история. Сервер синхронизации стартует при разблокировке и останавливается при блокировке.

### 2.7. Обмен записями через QR

Отдельную запись (или несколько) можно передать другому устройству через QR: исходящий экран генерирует код, принимающий — сканирует. Payload зашифрован.

### 2.8. Импорт, экспорт и бэкап

Доступно из настроек:

| Что | Куда |
| --- | --- |
| CSV | импорт/экспорт паролей и других записей |
| Зашифрованный архив | перенос записей между устройствами |
| Полный бэкап (`CloudBackupService`) | `.sbx`-файл с записями, историей и настройками в указанный каталог |
| Бэкап настроек | только настройки |

Полный бэкап шифруется паролем, который задаёт пользователь (не мастер-паролем). Старые `.sbx` ротируются по настройке «сколько хранить». «Облачный» бэкап — это запись в указанный локальный/сетевой каталог, **без облачного API**.

### 2.9. Автозаполнение

**Desktop (Windows/Linux)** — через браузерное расширение [`browser_extension`](../browser_extension/README.ru.md) и мост [`safebox_bridge`](../safebox_bridge/README.ru.md). Приложение поднимает локальный IPC-сервер; расширение через мост запрашивает записи по URL и может разблокировать хранилище мастер-паролем.

**Android** — системное автозаполнение через `AutofillService`. Приложение передаёт нативной части ключ vault при разблокировке и принимает от неё запросы «сохранить» и «разблокировать».

### 2.10. Горячие клавиши и трей

На desktop настраиваются горячие клавиши (раздел «Горячие клавиши»). В трее — меню «Открыть», «Заблокировать», «Выход»; при выходе IPC-сервер автозаполнения корректно останавливается.

### 2.11. FAQ

**Где хранятся данные?** В каталоге поддержки приложения, в зашифрованных файлах. Настройки и служебные файлы (`app_settings.json`, `sync_state.json`, `paired_devices.json`, `emergency_access.json`, `security_state.json`) — в открытом виде или подписанные HMAC, секретов не содержат. Файлы автозаполнения (discovery/install) — в каталоге моста.

**Что при потере мастер-пароля?** Доступ может быть восстановлен через мнемонику, фрагменты Шамира или аварийный доступ. Сброс с ротацией ключа делает старые данные недоступными.

**Есть ли облако?** Нет. Синхронизация — только по LAN; «облачный бэкап» — это локальный/сетевой каталог.

**Почему на desktop нужен мост?** Браузер не может напрямую обратиться к приложению; native messaging host — штатный механизм браузера для связи с локальным процессом.

**Чем полный бэкап отличается от экспорта в архив?** Полный бэкап включает настройки и историю; архив — перенос записей. Оба шифруются паролем, не мастер-ключом.

---

## 3. Для разработчиков

### 3.1. Стек и требования

- **Flutter** (Dart `^3.9.0`), `material_ui` (официальная замена `flutter/material`).
- **Состояние**: `flutter_riverpod` 3.x, `freezed`, `json_serializable`.
- **Навигация**: `go_router` 18.x, `StatefulShellRoute.indexedStack`.
- **Крипто**: `pointycastle`, `hashlib`, `crypto`, `bip39`, `ffi`.
- **Платформа**: `local_auth`, `tray_manager`, `window_manager`, `hotkey_manager`, `flutter_secure_storage`, `mobile_scanner`, `qr_flutter`, `share_plus`, `file_picker`, `path_provider`, `url_launcher`.
- **Сеть**: `http`, `shelf`, `shelf_router`.
- **Мост автозаполнения**: `safebox_bridge` (path-зависимость `../safebox_bridge`, FFI).
- **Архивы**: `archive`.

Окружение: Android SDK (minSdk 30, compileSdk 37, JVM 17), для Windows — MSVC, для Linux — стандартный тулчейн.

### 3.2. Архитектура

Многослойная: `features` (UI + контроллеры) → `domain` (сущности, интерфейсы, use cases) → `data` (реализации, хранилище, синхронизация) → `core` (крипто, ошибки, логирование, платформа). Композиция — через Riverpod-overrides в `app/providers/bindings.dart`.

```mermaid
flowchart TB
  subgraph Presentation["features/*/presentation"]
    Screens["Screens / Widgets"]
  end
  subgraph Application["features/*/application"]
    Ctrl["Controllers (Notifier / AsyncNotifier)"]
  end
  subgraph Domain["domain/"]
    Entities["Entities"]
    RepoIface["Repository interfaces"]
    UC["UseCases"]
  end
  subgraph Data["data/"]
    RepoImpl["Repository impls"]
    Storage["EncryptedFileStorage / PlainJsonStorage"]
    Crypto["PBKDF2-SHA256, AES-GCM, ECDH, SSS, BIP39"]
    Sync["Sync engine / transport / discovery"]
    Autofill["Autofill bridge (pipe/socket)"]
  end
  subgraph Core["core/"]
    CoreCrypto["crypto, error, logging, platform, utils"]
  end
  subgraph AppLayer["app/"]
    Router["go_router + AppShell"]
    Providers["providers / bindings / overrides"]
  end

  Screens --> Ctrl
  Ctrl --> RepoIface
  Ctrl --> UC
  UC --> RepoIface
  RepoIface -.-> RepoImpl
  RepoImpl --> Storage
  RepoImpl --> Crypto
  RepoImpl --> Sync
  RepoImpl --> CoreCrypto
  AppLayer --> Presentation
  AppLayer --> Domain
```

Ключевой приём — **`VaultItemRepositoryBase<T>`**: общий базовый класс для всех пяти типов записей. Реализует CRUD, мягкое удаление, восстановление, историю, экспорт/импорт raw JSON, участие в полном бэкапе/сбросе (`VaultParticipant`) и per-entry JSON-кэш. Конкретные репозитории переопределяют только маппинг сущности и штампы времени.

### 3.3. Структура `lib/`

```plaintext
lib/
├── main.dart                      # Точка входа: instance lock, tray, splash, container
├── app/                           # Композиция: providers, bindings, router, theme, l10n, hotkeys
│   ├── providers/                 # app_overrides, bindings, contracts, providers, usecases
│   ├── router/                    # app_router (GoRouter), app_shell (AppShell)
│   └── ...
├── core/                          # Крипто-контракты, ошибки, логирование, платформа, utils
│   ├── crypto/                    # master_key_service, vault_cipher, vault_key, recovery_crypto, sync_crypto
│   ├── error/, logging/, platform/, services/, share/, utils/
├── data/                          # Реализации, хранилище, синхронизация, автозаполнение
│   ├── crypto/adapters/           # AES-GCM, master_key_service_impl, recovery_crypto_impl, SSS
│   ├── export_import/, hibp/, mappers/, platform/, scanner/, security/, services/, share/, storage/
│   ├── repositories/              # VaultItemRepositoryBase, *_repository_impl, SyncAware-декораторы
│   ├── sync/                      # crypto, discovery, engine, pairing, repositories, state, transport
│   └── autofill/                  # instance_lock, named_pipe_server, windows_pipe_server
├── domain/                        # Freezed-сущности, интерфейсы репозиториев, use cases, scanner, security, session, sync
│   ├── entities/                  # password_item, bank_card, secure_note, identity, otp_account, sync_*, ...
│   ├── repositories/              # интерфейсы всех репозиториев
│   ├── usecases/                  # change_master_password, reset_master_password, restore_from_shares, ...
│   ├── session/                   # session_controller, session_state, vault_busy
│   ├── sync/                      # discovery_service, pairing_service, sync_service, vector_clock
│   └── vault/                     # vault_revision, integrity_report, app_reset_epoch
├── features/                      # Фичи по вертикали: application + presentation
│   ├── auth/                      # login, create_master, lock, inactivity_shell
│   ├── autofill/                  # autofill_controller (desktop IPC + mobile sync)
│   ├── passwords/, otp/, cards/, notes/, identities/  # list + edit
│   ├── recovery/                  # backup, emergency, reset, shares
│   ├── settings/, sync/, share/, security_analysis/, generator/, history/, scanner/, search/
│   └── splash_screen.dart
└── shared/                        # layout, undo (отложенные операции), widgets, hotkeys
```

### 3.4. Управление состоянием (Riverpod)

- **Контейнер** — в `main.dart`; `appSupportDirProvider` переопределяется там же (единственное исключение), остальное — через `appOverrides` (= `bindings`).
- **`contracts.dart`** — провайдеры-заглушки, бросающие `UnimplementedError`, если override не задан. Контракт между `app` и `bindings`.
- **`bindings.dart`** — централизованная сборка всех реализаций (крипто, репозитории, экспорт/импорт, шаринг, сканеры, синхронизация, автозаполнение) и `invalidateAllDataProviders`.
- **`providers.dart`** — «живые» провайдеры и bootstrap-провайдеры (`syncBootstrapProvider`, `appResetBootstrapProvider`, `hotkeyBootstrapProvider`, `autofillControllerProvider`).
- **Сессия** — `sessionControllerProvider` (`Notifier<SessionState>`: `SessionLocked(reason)` / `SessionUnlocked(key)`). `LockReason`: `initial`, `manual`, `timeout`, `background`, `passwordChanged`. При смене состояния ключ `zeroize()`; при блокировке `invalidateAllDataProviders`.
- **Сброс** — `appResetEpochProvider` → `appResetBootstrapProvider` инвалидирует всё и уводит роутер на `/create-master`.
- **Синхронизация** — `syncBootstrapProvider` слушает сессию: unlock → `service.start()`, lock → `service.stop()`.

### 3.5. Навигация

`GoRouter` с `refreshListenable` на `SessionState`. `redirect`: при `SessionLocked` разрешены только `/login`, `/create-master`, `/recovery/reset`, `/recovery/emergency`; при разблокированной сессии они → `/vault/passwords`.

Ветки `StatefulShellRoute.indexedStack` (индексы — см. `AppShell`):

| # | Ветка | Пути |
| --- | --- | --- |
| 0 | passwords | `/vault/passwords` |
| 1 | otp | `/vault/otp` |
| 2 | cards | `/vault/cards` |
| 3 | notes | `/vault/notes` |
| 4 | identities | `/vault/identities` |
| 5 | history | `/vault/history` |
| 6 | settings | `/vault/settings` (+ вложенные) |
| 7 | sync | `/vault/sync` |

Вне shell: `/`, `/login`, `/create-master`, `/recovery/*`, `/generator`, `/vault/otp/scan`, `/vault/share*`, `/vault/sync/qr|scan`, `/vault/security`, `/vault/search`, `/vault/scan`.

`AppShell` выбирает раскладку по ширине: компактная нижняя навигация → rail → расширенный rail. Обёртки — `PairingDialogHost`, `LegacyKitDecisionHost`, `MasterPasswordReminderHost`, `UndoBanner`. Заголовочный ряд рисует оболочка.

### 3.6. Криптография (концептуально)

- **Мастер-пароль** (минимум 8 символов) → **PBKDF2-HMAC-SHA256**, 300 000 итераций, соль 32 байта (KDF выполняется в отдельном изоляте, чтобы не блокировать UI). Результат — `passwordKey`, которым шифруется `VaultKey`.
- **Мнемоника** (BIP39, 12 слов) шифруется `VaultKey` и хранится рядом с `VaultKey` в одном метафайле. `VaultKey` — ключ шифрования хранилища.
- **Verifier** — HMAC-SHA256 от `VaultKey` с сообщением `verify:v1`; сравнение constant-time. Позволяет проверить ключ без расшифровки данных.
- **Смена мастер-пароля** перешифровывает только обёртку `VaultKey`; сам `VaultKey` не меняется. Изменение **стадится** в `vault_meta.json.new`, коммитится через журнал (`vault_meta.journal`) с шагами `rename_bak` → `promote_new`; при сбое — откат. `discardPasswordChange` удаляет стадированные файлы.
- **Восстановление**: мнемоника → `VaultKey`; фрагменты Шамира → `VaultKey`; аварийный доступ → `VaultKey`. При восстановлении ключ **ротируется**: `resetMasterPasswordWithRotation` создаёт новую обёртку под новый ключ и новую мнемонику; старый `VaultKey` становится бесполезен.
- **Файлы хранилища** шифруются AES-GCM с AAD, привязанным к назначению файла (`CryptoPurpose`: `vaultMasterKey`, `vaultMnemonic`, `vaultPasswords`, `vaultCards`, `vaultNotes`, `vaultIdentities`, `vaultOtp`, `vaultHistory`, `vaultSettings`, `share`), что защищает от подмены и отката.
- **Метафайл** (`vault_meta.json`) переживает сбои: при старте выполняется восстановление по `.bak`/`.new`/журналу. Если все копии невалидны — артефакты сохраняются, новый vault не создаётся.
- **Синхронизация** — ECDH (P-256) → HKDF → SAS (6 цифр); канал шифруется AES-GCM с AAD, привязанным к маршруту (anti-reflection).
- **Shamir** — схема разделения секрета над большим простым полем; `threshold >= 2`, `totalShares >= threshold`.

Контракты — `core/crypto/` (`MasterKeyService`, `VaultCipher`, `RecoveryCrypto`, `SyncCrypto`); реализации — `data/crypto/adapters/` и `data/sync/crypto/`.

### 3.7. Антибрутфорс (`BruteForceProtector`)

- **Порог**: 3 свободные попытки, затем прогрессивный backoff — 30 с, 5 мин, 30 мин, далее 2 ч (максимальная ступень).
- **Состояние** — `security_state.json` в `appSupportDir`: `data` + `mac` (HMAC-SHA256). Ключ подписи — 32 байта в `flutter_secure_storage` (DPAPI / Keychain / Android Keystore). Перенос файла на другую машину или подделка не проходят проверку.
- **Fail-closed**: файл есть, ключ утрачен → состояние принудительно «заблокировано на максимум»; ключ есть, файл удалён → то же; keystore недоступен → `StorageException`, тихий сброс не выполняется.
- **Монотонные часы**: `_now` не идёт назад, если системное время откатили (обгон вперёд — принятое ограничение).
- **Сериализация** публичных операций внутренним gate (lost update невозможен).
- **Аудит**: `unlockFailure`, `lockoutTriggered`, `unlockSuccess`.

### 3.8. Хранилище

- `EncryptedFileStorage` — шифрованное файловое хранилище с per-file AAD и кэшем; ключ берётся из сессии (только в `SessionUnlocked`).
- `PlainJsonStorage` — открытый JSON для настроек и служебных файлов (секретов не содержит).
- `VaultFiles` — константы имён файлов; `VaultIntegrityServiceImpl` — проверка целостности.
- `SyncAware*`-декораторы оборачивают репозитории, добавляют запись изменений в sync-состояние и уведомляют `vaultRevisionProvider`.

### 3.9. Синхронизация

Три фазы: **discovery → pairing → exchange**.

1. **Discovery** — UDP multicast в локальной сети (`224.0.0.167:53317`) + broadcast fallback; анонс каждые 3 с; пиры без пакетов 10 с удаляются. Свой пакет фильтруется по fingerprint (допускаются два инстанса на хосте).
2. **Pairing** — ECDH → HKDF → SAS (6 цифр) → двустороннее подтверждение. TTL сессии 60 с, максимум 3 попытки SAS. Доверенные пиры (`paired_devices.json`) переподключаются тихо, без SAS.
3. **Exchange** — HTTP-сервер (`SyncServer`, порт 53318 или OS-assigned) и клиент (`SyncHttpClient`). Обмен — три фазы: **push** (батчи изменений), **pull** (только в `fullSync`), **commit**. Применение идемпотентно по `(id, VC)`, курсоры двигаются только при `commit`. Режим `sendOnly` пропускает pull.
4. **Слияние** — `SyncMergeEngine` + векторные часы; tombstone-записи с retention 30 дней; LWW.
5. **Состояние** — `sync_state.json` (курсоры, tombstone), `paired_devices.json` (доверенные), курсоры пиров — в настройках.
6. **Жизненный цикл** — сервер стартует при разблокировке, останавливается при блокировке (`syncBootstrapProvider`). Сервер принимает запросы только с приватных адресов.

Ключевые компоненты: `DiscoveryServiceImpl`, `PairingServiceImpl`, `SyncServer`, `SyncHttpClient`, `SyncSessionRegistry`, `SyncService` (оркестрация обмена), `SyncMergeEngine`, `SyncChangeCollector`, `SyncExchangeHandler`, `SyncPayloadMapper` + `SyncItemAdapters`.

### 3.10. Автозаполнение

#### Desktop (Windows/Linux)

Приложение — **сервер** локального IPC для `safebox_bridge`. `AutofillController`:

- слушает настройку `autofillEnabled` и состояние сессии;
- при включённой настройке поднимает сервер через `createAutofillServer(...)` из `safebox_bridge` (named pipe в Windows / Unix-сокет);
- пишет discovery/install-файлы через `AutofillPaths` и удаляет launch-stamp (сигнал мосту, что автозапуск завершён);
- обрабатывает `lookup` (фильтр по URL через `AutofillMatcher`, лимит `kAutofillMaxResults = 50`, при заблокированной сессии — `locked`), `unlock` (с троттлингом 1500 мс), `status`, `show`;
- при выходе из трея `shutdown()` останавливает сервер и снимает discovery/install.

Статусы — `disabled` / `stopped` / `running` / `error`; UI — `AutofillSection` в настройках.

#### Android

`AutofillSyncChannel` (MethodChannel `safebox/autofill`) — единственный канал между Dart и нативным `AutofillService` (Kotlin). Приложение передаёт base64 `VaultKey` + путь к vault при разблокировке, очищает при блокировке, инвалидирует кэш при мутациях репозиториев. Нативная часть шлёт `requestSave` (создаётся `PasswordItem`) и `requestUnlock` (переход на `/login`). На не-Android — `NoopAutofillSync`.

### 3.11. Сессия и блокировка

- `SessionController` — `unlock(key)` / `lock(reason)`; ключ `zeroize()` при смене/блокировке. `LockReason`: `initial`, `manual`, `timeout`, `background`, `passwordChanged`.
- `InactivityShell` — автоблок по бездействию; оборачивает `MaterialApp.builder`.
- `VaultBusyController` — флаг критической секции; auto-lock и manual lock его учитывают.
- `VaultRevisionController` — счётчики ревизий по типам и истории; единственный разрешённый канал «фича → фича» (sync использует его для счётчика).
- `AppResetEpoch` — счётчик полных сбросов.

### 3.12. Отложенные операции (Undo)

`UndoController` — очередь отложенных операций (LIFO). `schedule(...)` с `commit`/`undo`/`onDiscard` и окном по умолчанию 5 с. По истечении окна — автоматический commit; `flushAll()` — зафиксировать все (обязанность app до lock/exit). При ошибке операция остаётся верхней в режиме ошибки, автокоммита нет — решает пользователь. `schedule()` из commit/undo/flushAll запрещён. UI — `UndoBanner` в `AppShell`.

### 3.13. Точки расширения

**Новый тип записи**: сущность (Freezed) → DTO + кодек в `VaultJson` → репозиторий (наследник `VaultItemRepositoryBase<T>`) → `SyncAware`-декоратор + адаптер → провайдер в `contracts.dart`/`bindings.dart` → ветка в `app_router.dart` + пункт в `AppShell`/`NavSection` → фича `features/<name>/` → добавить в экспорт/импорт, шаринг, полный бэкап.

**Новая фича**: экран в `features/<name>/presentation/`, контроллер в `features/<name>/application/`, маршрут в `app_router.dart`.

**Новый провайдер**: контракт в `contracts.dart`, реализация в `bindings.dart`.

### 3.14. Локализация

`app/l10n/`: ARB (`app_en.arb`, `app_ru.arb`), сгенерированные `AppLocalizations`, `l10n_extension.dart` (`context.l10n`), `app_locales.dart`. Локаль пользователя — `appLocaleProvider` (из настроек; `null` = системная). Для трея — `trayLabelsFor(locale)`; для уведомлений — `resolveNotificationL10n`.

### 3.15. Логирование и производительность

`AppLogger` — `info/warning/error`; экран аудита и отладочный лог. `PerfProbe` — замеры с метками (например, `json.encode <passwords>` в `VaultItemRepositoryBase`).

### 3.16. Сборка и запуск

**Android**: `applicationId = "com.aes.safebox"`, `minSdk = 30`, `compileSdk = 37`, `jvmTarget = 17`, `ndkVersion = "28.2.13676358"`. Зависимости: `androidx.appcompat`, `androidx.biometric`, `androidx.security:security-crypto`. Подпись release пока не настроена (сборка идёт с debug-конфигом).

```bash
flutter pub get
flutter build apk        # Android
flutter build windows    # Windows (нужен собранный safebox_bridge)
flutter build linux      # Linux
```

**Запуск**: `flutter run` (mobile) или `flutter run -d windows|linux`. Ключ `--tray` прячет окно при старте. Минимальный размер окна — 360×500. На desktop `acquireInstanceLock` не даёт запустить второй экземпляр.

**Точка входа** (`main.dart`): `ensureInitialized` → `appSupportDirProvider` override → `ProviderContainer` с `appOverrides` → mobile: splash + портретная ориентация + `ScreenshotProtection` из настроек; desktop: `TrayService.init`, `hotKeyManager.unregisterAll()`, `_setMinWindowSize`, при `--tray` — скрыть окно → `container.listen(autofillControllerProvider)` → `notificationService.setup(...)` → `runApp(UncontrolledProviderScope(... SafeBoxApp))`.

**CI и релизы**: CI нет, сборка ручная. Подписи для публикации пока не настроены.

### 3.17. Тестирование

Тестов в репозитории пока нет; каталог `test/` отсутствует. Добавление тестов — в планах команды.

---

## 4. Взаимодействие с другими подпроектами

```mermaid
flowchart LR
  subgraph App["safebox (Flutter)"]
    AutoSrv["AutofillController<br/>IPC server (pipe/socket)"]
    AndroidAS["AutofillSyncChannel<br/>(Android)"]
  end
  subgraph Bridge["safebox_bridge"]
    Host["native host<br/>com.safebox.bridge"]
  end
  subgraph Ext["browser_extension"]
    BG["background.js"]
    CS["content.js"]
  end
  subgraph Native["Android native"]
    AS["AutofillService (Kotlin)"]
  end

  BG -- "sendNativeMessage" --> Host
  Host -- "pipe / Unix socket<br/>lookup / unlock" --> AutoSrv
  AutoSrv -- "passwords / ok / error" --> Host
  Host -- "stdout" --> BG
  BG -- "safebox_unlocked" --> CS
  AndroidAS -- "MethodChannel safebox/autofill" --> AS
  AS -- "requestSave / requestUnlock" --> AndroidAS
```

### 4.1. `safebox_bridge`

Приложение — **сервер** для моста: поднимает локальный IPC (named pipe в Windows / Unix-сокет), пишет discovery- и install-файлы через `AutofillPaths` из `safebox_bridge`, обрабатывает `lookup`/`unlock` и возвращает `passwords`/`ok`/`error`. Мост — прозрачный прокси: читает один кадр из stdin, передаёт приложению, возвращает ответ в stdout. Формат кадра, discovery/install-файлы, коды ошибок — в [`../safebox_bridge/README.ru.md`](../safebox_bridge/README.ru.md).

### 4.2. `browser_extension`

Расширение вызывает `chrome.runtime.sendNativeMessage('com.safebox.bridge', ...)`; обрабатывает `locked`/`starting`, показывает список записей, заполняет поля. После успешного `unlock` шлёт `safebox_unlocked` в исходную вкладку — content повторяет `lookup`. Подробно — в [`../browser_extension/README.ru.md`](../browser_extension/README.ru.md).

### 4.3. Android native (внутри `safebox`)

`AutofillSyncChannel` — единственный канал между Dart и `AutofillService` в Kotlin. Приложение передаёт ключ vault при разблокировке, очищает при блокировке, инвалидирует кэш при мутациях; нативная часть шлёт `requestSave` и `requestUnlock`.

## 5. Связанные документы

- [Обзор монорепозитория SafeBoxApp](../README.ru.md)
- [Мост автозаполнения `safebox_bridge`](../safebox_bridge/README.ru.md)
- [Расширение `browser_extension`](../browser_extension/README.ru.md)
- English version: [README.md](README.md)
