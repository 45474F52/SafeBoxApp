# SafeBox — self-contained password manager

## Table of Contents

- [What is SafeBox](#what-is-safebox)
- [Project architecture](#project-architecture)
- [Subprojects](#subprojects)
- [Requirements](#requirements)
- [Build and run](#build-and-run)
- [How to use](#how-to-use)
- [Security](#security)
- [License](#license)
- [Related documents](#related-documents)

---

## What is SafeBox

SafeBox is a self-contained password manager with direct device-to-device synchronization over a local network. All data is encrypted on the device and stored in local encrypted files; no cloud or third-party servers are used. A single vault holds passwords, OTP accounts, bank cards, secure notes, and profiles.

The **SafeBoxApp** repository brings together three subprojects: the main Flutter application `safebox`, the `browser_extension` browser extension for autofill, and `safebox_bridge` — a native messaging host that connects the extension to the application. On desktop, autofill is built on the "extension → bridge → application" chain; on Android, the system `AutofillService` is used.

---

## Project architecture

```mermaid
flowchart LR
  subgraph Browser["Browser"]
    EXT["browser_extension<br/>Manifest V3"]
  end

  subgraph Host["safebox_bridge"]
    NH["native messaging host<br/>com.safebox.bridge"]
  end

  subgraph App["safebox"]
    IPC["IPC server<br/>named pipe / Unix socket"]
    CORE["UI / storage / sync"]
  end

  EXT -- "sendNativeMessage<br/>JSON frame" --> NH
  NH -- "lookup / unlock<br/>over IPC" --> IPC
  IPC -- "passwords / ok / error" --> NH
  NH -- "stdout<br/>JSON frame" --> EXT
  IPC --- CORE
```

Data flow during autofill:

- `browser_extension` (service worker) calls `chrome.runtime.sendNativeMessage('com.safebox.bridge', …)` — the browser launches the native host and passes the request as a frame via `stdin`.
- `safebox_bridge` reads the application's discovery file, connects to its IPC server (a named pipe on Windows or a Unix socket on Linux), and proxies the request unchanged.
- `safebox` handles `lookup`/`unlock` and replies with `passwords` / `ok` / `error`; the bridge returns the response to the browser via `stdout`.
- If the application is not running, the bridge tries to bring it up in the tray and returns `starting` to the extension.

The remaining application subsystems (storage, synchronization, cryptography, UI) are described in [`safebox/README.md`](safebox/README.md). Frame format, discovery/install files, and bridge error codes are covered in [`safebox_bridge/README.md`](safebox_bridge/README.md). Extension protocol and behavior are covered in [`browser_extension/README.md`](browser_extension/README.md).

---

## Subprojects

| Subproject | Purpose | Stack | Version | Documentation |
| --- | --- | --- | --- | --- |
| [`safebox`](safebox/README.md) | Main application: local encrypted vault, item CRUD, P2P sync over LAN, autofill (desktop — via `safebox_bridge`, Android — via `AutofillService`), recovery and emergency access | Flutter (Dart `^3.9.0`), Riverpod, go_router, pointycastle, Freezed | 2.4.1 | [`safebox/README.md`](safebox/README.md) |
| [`safebox_bridge`](safebox_bridge/README.md) | Native messaging host `com.safebox.bridge`: proxies a single JSON frame between the browser and the application, and launches the application in the tray when necessary | Dart (`^3.14.0`), FFI (Win32) | 2.0.1 | [`safebox_bridge/README.md`](safebox_bridge/README.md) |
| [`browser_extension`](browser_extension/README.md) | Manifest V3 extension: detects login/password fields, shows a dropdown of entries, and provides the unlock window | JavaScript, Manifest V3, `chrome.runtime` / `chrome.windows` / `chrome.tabs` | 2.0.1 | [`browser_extension/README.md`](browser_extension/README.md) |

Application platforms: Android 11+, Windows 10, Linux (Ubuntu). iOS and macOS are not supported. `safebox` depends on `safebox_bridge` via the path dependency `../safebox_bridge`, so the bridge is built before the application.

---

## Requirements

- **Flutter SDK** with Dart `^3.9.0` — for `safebox`.
- **Dart SDK** `^3.14.0` — for `safebox_bridge` (the bridge is compiled to a native executable).
- **OS:** Android 11+, Windows 10, Linux (Ubuntu). Desktop builds require the platform's standard toolchain (MSVC on Windows, the standard Linux toolchain on Ubuntu); details are in [`safebox/README.md`](safebox/README.md).
- **Browser** with Manifest V3 support — for `browser_extension` (the exact supported browser version is in [`browser_extension/README.md`](browser_extension/README.md)).
- **Native host registration** — via `safebox_bridge/register_host.ps1` (Windows) and `safebox_bridge/register_host.sh` (Linux); autofill will not work without it.

---

## Build and run

No releases or install packages (`.deb`/`.rpm`/`.apk`/`.exe`) are available yet — the project is built from source manually. CI and release signing are not configured. There are no tests in the repository.

Cloning the repository:

```bash
git clone https://github.com/45474F52/SafeBoxApp.git
cd SafeBoxApp
```

### 1. Build `safebox_bridge`

```bash
cd safebox_bridge
dart pub get
dart compile exe bin/safebox_bridge.dart -o safebox_bridge      # Linux
# dart compile exe bin/safebox_bridge.dart -o safebox_bridge.exe   # Windows
```

The bridge is built first: `safebox` pulls it in as a path dependency and on desktop requires the compiled binary at build time. Details are in [`safebox_bridge/README.md`](safebox_bridge/README.md).

### 2. Register the native messaging host

Required for autofill from the browser:

```bash
# Linux
./register_host.sh <extension-id> [bridge-path]

# Windows (PowerShell)
.\register_host.ps1 -ExtensionId <extension-id> `
  [-BridgePath .\safebox_bridge.exe] `
  [-ManifestPath .\com.safebox.bridge.json]
```

Script parameters and behavior are described in [`safebox_bridge/README.md`](safebox_bridge/README.md).

### 3. Build and run `safebox`

```bash
cd ../safebox
flutter pub get
flutter run                    # mobile / desktop
flutter build apk              # Android
flutter build windows          # Windows (requires the built safebox_bridge)
flutter build linux            # Linux  (requires the built safebox_bridge)
```

The `--tray` flag hides the window on startup. Details on building, the entry point, and platform configuration are in [`safebox/README.md`](safebox/README.md).

### 4. Load `browser_extension`

The extension is distributed as an unpacked directory (no build step). Open the browser's extensions page, enable developer mode, and load the `browser_extension` directory as an unpacked extension. Browser-specific steps are in [`browser_extension/README.md`](browser_extension/README.md).

---

## How to use

In short: on first launch, `safebox` creates a master password and shows the BIP39 mnemonic (12 words) for recovery; items are grouped into sections — **Passwords**, **OTP**, **Cards**, **Notes**, **Profiles**; synchronization is configured in the "Sync" section (P2P over LAN, with SAS confirmation on pairing); browser autofill is enabled through the extension and the bridge, while on Android it works through the system `AutofillService`.

The full user guide is in [`safebox/README.md`](safebox/README.md) (the "For users" section). Instructions for the extension and the bridge are in [`browser_extension/README.md`](browser_extension/README.md) and [`safebox_bridge/README.md`](safebox_bridge/README.md).

---

## Security

The security architecture, cryptographic specifications, threat model, responsible disclosure procedure, and user guidelines are in a separate document — [`SECURITY.md`](SECURITY.md). The section on cryptography and key management in the context of the application is in [`safebox/README.md`](safebox/README.md).

Contact for vulnerability reports: **<dev.aes.274@gmail.com>**.

---

## License

The project is distributed under the [MIT](LICENSE) license. Copyright (c) 2025-2026 45474F52.

Third-party component licenses and copyright notices are in [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md).

---

## Related documents

- [`safebox/README.md`](safebox/README.md) — main application: user guide, architecture, synchronization, autofill.
- [`safebox_bridge/README.md`](safebox_bridge/README.md) — autofill bridge: protocol, state files, host registration.
- [`browser_extension/README.md`](browser_extension/README.md) — browser extension: scenarios, protocol, permissions.
- [`SECURITY.md`](SECURITY.md) — security policy.
- [`LICENSE`](LICENSE) — MIT license text.
- [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) — third-party component licenses.
- Версия на русском: [`README.ru.md`](README.ru.md).
