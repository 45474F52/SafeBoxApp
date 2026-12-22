# SafeBox — main application

A local password manager and secure vault with P2P sync over the local network. Flutter application of the SafeBoxApp monorepo; supported platforms — Android, Windows, Linux.

Version — **2.4.1** (see `pubspec.yaml`). Dart SDK — `^3.9.0`.

## Table of contents

- [1. Overview](#1-overview)
- [2. For users](#2-for-users)
- [3. For developers](#3-for-developers)
- [4. Interoperation with other subprojects](#4-interoperation-with-other-subprojects)
- [5. Related Documents](#5-related-documents)

---

## 1. Overview

SafeBox stores passwords, OTP accounts, bank cards, secure notes, and identity documents locally, in encrypted form. Sync is performed directly between devices over the local network, without a cloud. Browser autofill works via the [`safebox_bridge`](../safebox_bridge/README.md) ↔ [`browser_extension`](../browser_extension/README.md) pair; on Android — via the system `AutofillService`.

---

## 2. For users

### 2.1. Installation and first launch

Builds are published on the Releases page (see the root [README](../README.md)). Platforms: Android (11+), Windows, Linux. iOS/macOS are not supported.

On first launch, the master password creation screen opens. After the master password is created, the app shows the **mnemonic** (12 words) — save it on a physical medium: it is required to recover access. On desktop, the app can start minimized to the tray: `--tray` flag.

### 2.2. Master password and recovery

The master password (minimum 8 characters) encrypts the mnemonic, from which the vault encryption key is derived. Changing the master password re-encrypts only the key wrapper; the data itself is not re-encrypted.

Access recovery:

- entering the mnemonic;
- Shamir's Secret Sharing fragments (configured manually);
- emergency access (Digital Legacy) — triggers after a configured inactivity threshold (7–90 days) and allows trusted contacts to restore access from fragments.

After failed login attempts, a progressive lockout applies: 3 free attempts, then 30 s, 5 min, 30 min, and then 2 h. The remaining time is shown on the login screen.

### 2.3. Records

Five sections: **Passwords**, **OTP**, **Cards**, **Notes**, **Profiles**. Each has CRUD, search, filters, sorting, multi-selection, soft delete, and restore. Change history is stored separately and allows rolling versions back.

### 2.4. Security

- **Auto-lock** on inactivity.
- **Biometrics** (mobile) for unlock.
- **Screenshot protection** (mobile; enabled by default).
- **Secure keyboard** for entering secrets.
- **Critical section**: during master password change or export, auto-lock skips a beat.
- **Audit log** and **integrity check** — in settings.

### 2.5. Security check and breaches

The "Security" section: password strength analysis, detection of weak and reused passwords, and breach checks via HIBP (Have I Been Pwned). HIBP is the only place where the app reaches the internet; the request is made only on explicit user action.

### 2.6. Sync between devices

P2P over the local network (HTTP), without the internet. Entry point — the "Sync" section.

- **Discovery** — UDP announcements on the local network; devices see each other automatically.
- **Pairing** — via discovery. Both sides confirm each other and **compare the SAS code** (6 digits) — MITM protection.
- **Exchange** — changes are transferred in batches; merge is LWW (last-write-wins) with vector clocks; deletions are propagated as tombstones.
- **Trusted devices** are remembered and reconnect without SAS.

All five record types and history are synced. The sync server starts on unlock and stops on lock.

### 2.7. Sharing records via QR

An individual record (or several) can be transferred to another device via QR: the outgoing screen generates the code, the receiving one scans it. The payload is encrypted.

### 2.8. Import, export, and backup

Available from settings:

| What | Where |
| --- | --- |
| CSV | import/export of passwords and other records |
| Encrypted archive | moving records between devices |
| Full backup (`CloudBackupService`) | a `.sbx` file with records, history, and settings written to a specified folder |
| Settings backup | settings only |

A full backup is encrypted with a password set by the user (not the master password). Old `.sbx` files are rotated according to the "how many to keep" setting. "Cloud" backup is writing to a specified local/network folder, **without any cloud API**.

### 2.9. Autofill

**Desktop (Windows/Linux)** — via the browser extension [`browser_extension`](../browser_extension/README.md) and the bridge [`safebox_bridge`](../safebox_bridge/README.md). The app starts a local IPC server; the extension asks the bridge for records by URL and can unlock the vault with the master password.

**Android** — system autofill via `AutofillService`. The app hands the vault key to the native part on unlock and accepts "save" and "unlock" requests from it.

### 2.10. Hotkeys and tray

On desktop, hotkeys are configurable (the "Hotkeys" section). The tray menu has "Open", "Lock", "Exit"; on exit, the autofill IPC server shuts down cleanly.

### 2.11. FAQ

**Where is data stored?** In the app's support directory, in encrypted files. Settings and service files (`app_settings.json`, `sync_state.json`, `paired_devices.json`, `emergency_access.json`, `security_state.json`) are stored in plaintext or HMAC-signed, and contain no secrets. Autofill files (discovery/install) live in the bridge's directory.

**What happens if the master password is lost?** Access can be recovered via the mnemonic, Shamir fragments, or emergency access. A reset with key rotation makes old data unreachable.

**Is there a cloud?** No. Sync is LAN-only; "cloud backup" is a local/network folder.

**Why is a bridge needed on desktop?** The browser cannot talk to the app directly; a native messaging host is the browser's standard mechanism for talking to a local process.

**How does a full backup differ from an archive export?** A full backup includes settings and history; an archive is a transfer of records. Both are encrypted with a password, not the master key.

---

## 3. For developers

### 3.1. Stack and requirements

- **Flutter** (Dart `^3.9.0`), `material_ui` (official replacement for `flutter/material`).
- **State**: `flutter_riverpod` 3.x, `freezed`, `json_serializable`.
- **Navigation**: `go_router` 18.x, `StatefulShellRoute.indexedStack`.
- **Crypto**: `pointycastle`, `hashlib`, `crypto`, `bip39`, `ffi`.
- **Platform**: `local_auth`, `tray_manager`, `window_manager`, `hotkey_manager`, `flutter_secure_storage`, `mobile_scanner`, `qr_flutter`, `share_plus`, `file_picker`, `path_provider`, `url_launcher`.
- **Network**: `http`, `shelf`, `shelf_router`.
- **Autofill bridge**: `safebox_bridge` (path dependency `../safebox_bridge`, FFI).
- **Archives**: `archive`.

Environment: Android SDK (minSdk 30, compileSdk 37, JVM 17), MSVC for Windows, the standard toolchain for Linux.

### 3.2. Architecture

Layered: `features` (UI + controllers) → `domain` (entities, interfaces, use cases) → `data` (implementations, storage, sync) → `core` (crypto, errors, logging, platform). Composition is done via Riverpod overrides in `app/providers/bindings.dart`.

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

The key technique is **`VaultItemRepositoryBase<T>`**: a common base class for all five record types. It implements CRUD, soft delete, restore, history, raw JSON export/import, participation in full backup/reset (`VaultParticipant`), and a per-entry JSON cache. Concrete repositories override only entity mapping and timestamp stamps.

### 3.3. `lib/` structure

```plaintext
lib/
├── main.dart                      # Entry point: instance lock, tray, splash, container
├── app/                           # Composition: providers, bindings, router, theme, l10n, hotkeys
│   ├── providers/                 # app_overrides, bindings, contracts, providers, usecases
│   ├── router/                    # app_router (GoRouter), app_shell (AppShell)
│   └── ...
├── core/                          # Crypto contracts, errors, logging, platform, utils
│   ├── crypto/                    # master_key_service, vault_cipher, vault_key, recovery_crypto, sync_crypto
│   ├── error/, logging/, platform/, services/, share/, utils/
├── data/                          # Implementations, storage, sync, autofill
│   ├── crypto/adapters/           # AES-GCM, master_key_service_impl, recovery_crypto_impl, SSS
│   ├── export_import/, hibp/, mappers/, platform/, scanner/, security/, services/, share/, storage/
│   ├── repositories/              # VaultItemRepositoryBase, *_repository_impl, SyncAware decorators
│   ├── sync/                      # crypto, discovery, engine, pairing, repositories, state, transport
│   └── autofill/                  # instance_lock, named_pipe_server, windows_pipe_server
├── domain/                        # Freezed entities, repository interfaces, use cases, scanner, security, session, sync
│   ├── entities/                  # password_item, bank_card, secure_note, identity, otp_account, sync_*, ...
│   ├── repositories/              # interfaces of all repositories
│   ├── usecases/                  # change_master_password, reset_master_password, restore_from_shares, ...
│   ├── session/                   # session_controller, session_state, vault_busy
│   ├── sync/                      # discovery_service, pairing_service, sync_service, vector_clock
│   └── vault/                     # vault_revision, integrity_report, app_reset_epoch
├── features/                      # Vertical features: application + presentation
│   ├── auth/                      # login, create_master, lock, inactivity_shell
│   ├── autofill/                  # autofill_controller (desktop IPC + mobile sync)
│   ├── passwords/, otp/, cards/, notes/, identities/  # list + edit
│   ├── recovery/                  # backup, emergency, reset, shares
│   ├── settings/, sync/, share/, security_analysis/, generator/, history/, scanner/, search/
│   └── splash_screen.dart
└── shared/                        # layout, undo (deferred operations), widgets, hotkeys
```

### 3.4. State management (Riverpod)

- **Container** — in `main.dart`; `appSupportDirProvider` is overridden there (the single exception), everything else via `appOverrides` (= `bindings`).
- **`contracts.dart`** — stub providers that throw `UnimplementedError` if no override is provided. The contract between `app` and `bindings`.
- **`bindings.dart`** — centralized assembly of all implementations (crypto, repositories, export/import, sharing, scanners, sync, autofill) and `invalidateAllDataProviders`.
- **`providers.dart`** — "live" providers and bootstrap providers (`syncBootstrapProvider`, `appResetBootstrapProvider`, `hotkeyBootstrapProvider`, `autofillControllerProvider`).
- **Session** — `sessionControllerProvider` (`Notifier<SessionState>`: `SessionLocked(reason)` / `SessionUnlocked(key)`). `LockReason`: `initial`, `manual`, `timeout`, `background`, `passwordChanged`. On state change the key is `zeroize()`d; on lock `invalidateAllDataProviders` runs.
- **Reset** — `appResetEpochProvider` → `appResetBootstrapProvider` invalidates everything and takes the router to `/create-master`.
- **Sync** — `syncBootstrapProvider` listens to the session: unlock → `service.start()`, lock → `service.stop()`.

### 3.5. Navigation

`GoRouter` with `refreshListenable` on `SessionState`. `redirect`: when `SessionLocked`, only `/login`, `/create-master`, `/recovery/reset`, `/recovery/emergency` are allowed; when the session is unlocked, they redirect to `/vault/passwords`.

`StatefulShellRoute.indexedStack` branches (indices — see `AppShell`):

| # | Branch | Paths |
| --- | --- | --- |
| 0 | passwords | `/vault/passwords` |
| 1 | otp | `/vault/otp` |
| 2 | cards | `/vault/cards` |
| 3 | notes | `/vault/notes` |
| 4 | identities | `/vault/identities` |
| 5 | history | `/vault/history` |
| 6 | settings | `/vault/settings` (+ nested) |
| 7 | sync | `/vault/sync` |

Outside the shell: `/`, `/login`, `/create-master`, `/recovery/*`, `/generator`, `/vault/otp/scan`, `/vault/share*`, `/vault/sync/qr|scan`, `/vault/security`, `/vault/search`, `/vault/scan`.

`AppShell` picks the layout by width: compact bottom navigation → rail → extended rail. Wrappers — `PairingDialogHost`, `LegacyKitDecisionHost`, `MasterPasswordReminderHost`, `UndoBanner`. The header row is drawn by the shell.

### 3.6. Cryptography (conceptual)

- **Master password** (minimum 8 characters) → **PBKDF2-HMAC-SHA256**, 300 000 iterations, 32-byte salt (the KDF runs in a separate isolate to avoid blocking the UI). The result is `passwordKey`, which encrypts the `VaultKey`.
- **Mnemonic** (BIP39, 12 words) is encrypted with the `VaultKey` and stored alongside the `VaultKey` in a single metafile. The `VaultKey` is the vault encryption key.
- **Verifier** — HMAC-SHA256 of the `VaultKey` with the message `verify:v1`; constant-time comparison. Allows verifying the key without decrypting data.
- **Master password change** re-encrypts only the `VaultKey` wrapper; the `VaultKey` itself does not change. The change is **staged** in `vault_meta.json.new`, committed via a journal (`vault_meta.journal`) with steps `rename_bak` → `promote_new`; on failure — rollback. `discardPasswordChange` deletes the staged files.
- **Recovery**: mnemonic → `VaultKey`; Shamir fragments → `VaultKey`; emergency access → `VaultKey`. On recovery, the key is **rotated**: `resetMasterPasswordWithRotation` creates a new wrapper for the new key and a new mnemonic; the old `VaultKey` becomes useless.
- **Vault files** are encrypted with AES-GCM with AAD bound to the file's purpose (`CryptoPurpose`: `vaultMasterKey`, `vaultMnemonic`, `vaultPasswords`, `vaultCards`, `vaultNotes`, `vaultIdentities`, `vaultOtp`, `vaultHistory`, `vaultSettings`, `share`), which protects against tampering and rollback.
- **Metafile** (`vault_meta.json`) survives failures: on startup it is recovered from `.bak`/`.new`/journal. If all copies are invalid, artifacts are preserved and no new vault is created.
- **Sync** — ECDH (P-256) → HKDF → SAS (6 digits); the channel is encrypted with AES-GCM with AAD bound to the route (anti-reflection).
- **Shamir** — secret sharing over a large prime field; `threshold >= 2`, `totalShares >= threshold`.

Contracts — `core/crypto/` (`MasterKeyService`, `VaultCipher`, `RecoveryCrypto`, `SyncCrypto`); implementations — `data/crypto/adapters/` and `data/sync/crypto/`.

### 3.7. Anti-brute-force (`BruteForceProtector`)

- **Threshold**: 3 free attempts, then progressive backoff — 30 s, 5 min, 30 min, then 2 h (maximum tier).
- **State** — `security_state.json` in `appSupportDir`: `data` + `mac` (HMAC-SHA256). The signing key is 32 bytes in `flutter_secure_storage` (DPAPI / Keychain / Android Keystore). Moving the file to another machine or forging it does not pass verification.
- **Fail-closed**: file present, key lost → state is forced to "locked to maximum"; key present, file deleted → same; keystore unavailable → `StorageException`, no silent reset.
- **Monotonic clock**: `_now` does not go backwards if the system time is rolled back (advancing forward is an accepted limitation).
- **Serialization**: public operations are serialized by an internal gate (no lost updates).
- **Audit**: `unlockFailure`, `lockoutTriggered`, `unlockSuccess`.

### 3.8. Storage

- `EncryptedFileStorage` — encrypted file storage with per-file AAD and a cache; the key is taken from the session (only in `SessionUnlocked`).
- `PlainJsonStorage` — plaintext JSON for settings and service files (contains no secrets).
- `VaultFiles` — file name constants; `VaultIntegrityServiceImpl` — integrity check.
- `SyncAware*` decorators wrap repositories, record changes into the sync state, and notify `vaultRevisionProvider`.

### 3.9. Sync

Three phases: **discovery → pairing → exchange**.

1. **Discovery** — UDP multicast on the local network (`224.0.0.167:53317`) + broadcast fallback; announce every 3 s; peers without packets for 10 s are removed. One's own packet is filtered by fingerprint (two instances on the same host are allowed).
2. **Pairing** — ECDH → HKDF → SAS (6 digits) → two-sided confirmation. Session TTL 60 s, max 3 SAS attempts. Trusted peers (`paired_devices.json`) reconnect silently, without SAS.
3. **Exchange** — HTTP server (`SyncServer`, port 53318 or OS-assigned) and client (`SyncHttpClient`). Exchange has three phases: **push** (change batches), **pull** (only in `fullSync`), **commit**. Application is idempotent by `(id, VC)`, cursors advance only on `commit`. The `sendOnly` mode skips pull.
4. **Merge** — `SyncMergeEngine` + vector clocks; tombstones with 30-day retention; LWW.
5. **State** — `sync_state.json` (cursors, tombstones), `paired_devices.json` (trusted), peer cursors — in settings.
6. **Lifecycle** — the server starts on unlock and stops on lock (`syncBootstrapProvider`). The server accepts requests only from private addresses.

Key components: `DiscoveryServiceImpl`, `PairingServiceImpl`, `SyncServer`, `SyncHttpClient`, `SyncSessionRegistry`, `SyncService` (exchange orchestration), `SyncMergeEngine`, `SyncChangeCollector`, `SyncExchangeHandler`, `SyncPayloadMapper` + `SyncItemAdapters`.

### 3.10. Autofill

#### Desktop (Windows/Linux)

The app is the **server** of the local IPC for `safebox_bridge`. `AutofillController`:

- listens to the `autofillEnabled` setting and the session state;
- when the setting is on, starts the server via `createAutofillServer(...)` from `safebox_bridge` (named pipe on Windows / Unix socket);
- writes discovery/install files via `AutofillPaths` and deletes the launch-stamp (the signal to the bridge that autostart has completed);
- handles `lookup` (URL filtering via `AutofillMatcher`, limit `kAutofillMaxResults = 50`, `locked` when the session is locked), `unlock` (throttled to 1500 ms), `status`, `show`;
- on tray exit, `shutdown()` stops the server and removes discovery/install.

Statuses — `disabled` / `stopped` / `running` / `error`; UI — `AutofillSection` in settings.

#### Android

`AutofillSyncChannel` (MethodChannel `safebox/autofill`) — the only channel between Dart and the native `AutofillService` (Kotlin). The app passes the base64 `VaultKey` + vault path on unlock, clears it on lock, and invalidates the cache on repository mutations. The native part sends `requestSave` (a `PasswordItem` is created) and `requestUnlock` (navigation to `/login`). On non-Android — `NoopAutofillSync`.

### 3.11. Session and locking

- `SessionController` — `unlock(key)` / `lock(reason)`; the key is `zeroize()`d on change/lock. `LockReason`: `initial`, `manual`, `timeout`, `background`, `passwordChanged`.
- `InactivityShell` — auto-lock on inactivity; wraps `MaterialApp.builder`.
- `VaultBusyController` — critical section flag; auto-lock and manual lock respect it.
- `VaultRevisionController` — revision counters by type and history; the only allowed "feature → feature" channel (sync uses it for its counter).
- `AppResetEpoch` — full reset counter.

### 3.12. Deferred operations (Undo)

`UndoController` — a queue of deferred operations (LIFO). `schedule(...)` with `commit`/`undo`/`onDiscard` and a default window of 5 s. When the window expires — automatic commit; `flushAll()` — commit everything (the app's responsibility before lock/exit). On error, the operation stays on top in error mode; there is no auto-commit — the user decides. `schedule()` from commit/undo/flushAll is forbidden. UI — `UndoBanner` in `AppShell`.

### 3.13. Extension points

**New record type**: entity (Freezed) → DTO + codec in `VaultJson` → repository (subclass of `VaultItemRepositoryBase<T>`) → `SyncAware` decorator + adapter → provider in `contracts.dart`/`bindings.dart` → branch in `app_router.dart` + item in `AppShell`/`NavSection` → feature `features/<name>/` → add to export/import, sharing, full backup.

**New feature**: screen in `features/<name>/presentation/`, controller in `features/<name>/application/`, route in `app_router.dart`.

**New provider**: contract in `contracts.dart`, implementation in `bindings.dart`.

### 3.14. Localization

`app/l10n/`: ARB (`app_en.arb`, `app_ru.arb`), generated `AppLocalizations`, `l10n_extension.dart` (`context.l10n`), `app_locales.dart`. User locale — `appLocaleProvider` (from settings; `null` = system). For the tray — `trayLabelsFor(locale)`; for notifications — `resolveNotificationL10n`.

### 3.15. Logging and performance

`AppLogger` — `info/warning/error`; audit screen and debug log. `PerfProbe` — labeled measurements (e.g. `json.encode <passwords>` in `VaultItemRepositoryBase`).

### 3.16. Build and run

**Android**: `applicationId = "com.aes.safebox"`, `minSdk = 30`, `compileSdk = 37`, `jvmTarget = 17`, `ndkVersion = "28.2.13676358"`. Dependencies: `androidx.appcompat`, `androidx.biometric`, `androidx.security:security-crypto`. Release signing is not yet configured (builds use the debug config).

```bash
flutter pub get
flutter build apk        # Android
flutter build windows    # Windows (requires a built safebox_bridge)
flutter build linux      # Linux
```

**Run**: `flutter run` (mobile) or `flutter run -d windows|linux`. The `--tray` flag hides the window at startup. Minimum window size — 360×500. On desktop, `acquireInstanceLock` prevents a second instance from starting.

**Entry point** (`main.dart`): `ensureInitialized` → `appSupportDirProvider` override → `ProviderContainer` with `appOverrides` → mobile: splash + portrait orientation + `ScreenshotProtection` from settings; desktop: `TrayService.init`, `hotKeyManager.unregisterAll()`, `_setMinWindowSize`, on `--tray` — hide the window → `container.listen(autofillControllerProvider)` → `notificationService.setup(...)` → `runApp(UncontrolledProviderScope(... SafeBoxApp))`.

**CI and releases**: no CI, builds are manual. Signing for publication is not yet configured.

### 3.17. Testing

There are no tests in the repository yet; the `test/` directory is absent. Adding tests is on the team's roadmap.

---

## 4. Interoperation with other subprojects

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

The app is the **server** for the bridge: it starts a local IPC (named pipe on Windows / Unix socket), writes discovery and install files via `AutofillPaths` from `safebox_bridge`, handles `lookup`/`unlock`, and returns `passwords`/`ok`/`error`. The bridge is a transparent proxy: it reads a single frame from stdin, passes it to the app, and returns the response on stdout. Frame format, discovery/install files, error codes — in [`../safebox_bridge/README.md`](../safebox_bridge/README.md).

### 4.2. `browser_extension`

The extension calls `chrome.runtime.sendNativeMessage('com.safebox.bridge', ...)`; it handles `locked`/`starting`, shows the list of records, and fills fields. After a successful `unlock`, it sends `safebox_unlocked` to the originating tab — content repeats `lookup`. Details — in [`../browser_extension/README.md`](../browser_extension/README.md).

### 4.3. Android native (inside `safebox`)

`AutofillSyncChannel` is the only channel between Dart and `AutofillService` in Kotlin. The app passes the vault key on unlock, clears it on lock, and invalidates the cache on mutations; the native part sends `requestSave` and `requestUnlock`.

## 5. Related Documents

- [SafeBoxApp monorepo overview](../README.md)
- [`safebox_bridge` autofill bridge](../safebox_bridge/README.md)
- [`browser_extension` extension](../browser_extension/README.md)
- Версия на русском: [README.ru.md](README.ru.md)
