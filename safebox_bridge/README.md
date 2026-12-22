# SafeBox Bridge — native messaging host for autofill

`com.safebox.bridge` is a native messaging host through which the [`browser_extension`](../browser_extension/README.md) browser extension communicates with the main [`safebox`](../safebox/README.md) application. The bridge accepts a single request from the browser via stdin, forwards it to the application over a local channel (named pipe on Windows or Unix socket on Linux), and returns the response via stdout. If necessary, the bridge starts the application in the tray by itself.

Version — **2.0.1** (see `pubspec.yaml`).

## Table of Contents

- [1. Purpose and Place in the Monorepo](#1-purpose-and-place-in-the-monorepo)
- [2. Requirements and Compatibility](#2-requirements-and-compatibility)
- [3. Architecture and Data Flow](#3-architecture-and-data-flow)
- [4. Protocol](#4-protocol)
- [5. Code Structure and Entry Points](#5-code-structure-and-entry-points)
- [6. Build, Run, and Host Registration](#6-build-run-and-host-registration)
- [7. Debugging and Diagnostics](#7-debugging-and-diagnostics)
- [8. Security](#8-security)
- [9. Interaction with safebox and browser_extension](#9-interaction-with-safebox-and-browser_extension)
- [10. Related Documents](#10-related-documents)

---

## 1. Purpose and Place in the Monorepo

`safebox_bridge` is an internal SafeBoxApp component that implements the native messaging host named `com.safebox.bridge`. The package is not published separately (`publish_to: 'none'`).

The role of the bridge:

- accept a single message (a JSON frame) from the browser via stdin;
- locate the running SafeBox application through the discovery file and forward the request to it;
- if the application is not running, attempt to start it in the tray and return `starting` to the browser;
- return exactly one message to the browser via stdout.

The bridge **does not interpret** the request payload (`action`, `url`, `masterPassword`, etc.): it proxies the original JSON object to the application and returns the application's response. The semantics of `lookup`/`unlock` are defined by the application and described in the application and extension READMEs. The only errors synthesized by the bridge itself are `not_running`, `starting`, and `response too large` (see section 4.6).

The bridge does not store credentials or the master password.

---

## 2. Requirements and Compatibility

- **Platforms**: Windows and Linux. The code contains a Windows-specific module `windows_pipe_io.dart` (Win32 FFI) and a Unix branch (`Socket.connect` with `InternetAddressType.unix`).
- **Dart SDK**: `^3.14.0` (see `pubspec.yaml`).
- **Dependencies**: `ffi` (for Win32 FFI).
- **Browser**: the `browser_extension` extension (Manifest V3). Host registration is performed by `register_host.ps1` / `register_host.sh`.
- **Protocol**: version `1` (`kAutofillProtocolVersion`).

---

## 3. Architecture and Data Flow

```mermaid
flowchart LR
  subgraph Browser["Browser"]
    EXT["browser_extension<br/>(sendNativeMessage)"]
  end
  subgraph Bridge["safebox_bridge (stdio)"]
    STDIN["stdin: 1 frame"]
    CORE["main(): discovery → transport"]
    LAUNCH["_tryLaunchApp()"]
    STDOUT["stdout: 1 frame"]
  end
  subgraph FS["State files"]
    DISC["autofill-&lt;instance&gt;.json"]
    INST["autofill-install-&lt;instance&gt;.json"]
    STAMP["autofill-launch-&lt;instance&gt;.stamp"]
  end
  subgraph App["safebox"]
    SOCK["Unix socket or named pipe"]
    TRAY["Application in tray (--tray)"]
  end

  EXT -- "stdin (frame)" --> STDIN
  STDIN --> CORE
  CORE -- "reads" --> DISC
  CORE -- "reads on launch" --> INST
  CORE -- "cooldown" --> STAMP
  CORE -- "request/response" --> SOCK
  SOCK --> App
  CORE -- "on not_running" --> LAUNCH
  LAUNCH -- "Process.start --tray" --> TRAY
  CORE --> STDOUT
  STDOUT -- "stdout (frame)" --> EXT
```

Key properties:

- **One request — one response.** The host reads exactly one frame from stdin and writes exactly one frame to stdout, then exits. This matches the semantics of `chrome.runtime.sendNativeMessage`. Parallel calls are not supported and not expected.
- **The discovery file is created by the application**, not by the bridge. The bridge only reads it and switches between the `pipe` and `unix` transports.
- **Auto-launch** is performed when the discovery file is missing or when the application responds `not_running` (stale discovery), with a 20 s cooldown.
- **Logs** are written to `stderr` only; `stdout` is reserved for the protocol frame.

---

## 4. Protocol

### 4.1. Transport and Message Framing

Communication with the browser uses native messaging over stdio. Every message is a frame:

```text
+----------------+----------------------------------+
| 4-byte length  |  UTF-8 JSON (payload)            |
| Endian.host    |  length = payload.length         |
+----------------+----------------------------------+
```

- The length is a `uint32` in **native byte order** (`Endian.host`), covering only the payload, excluding the 4-byte header.
- The message size limit is `kMaxAutofillMessageBytes = 1024 * 1024` (1 MiB). The limit applies to the **host → Chrome response**; if exceeded, the bridge substitutes the response with `{ "error": "response too large" }`.
- An empty frame (`len == 0`) or a length above the limit is considered invalid; reading returns `null`.
- Implementation: `encodeFrame` / `readFrameFromStream` in `lib/src/autofill_protocol.dart`.

The same frame format is used when communicating with the application over the Unix socket (`readFrameFromStream` / `encodeFrame`) and over the named pipe (`readPipeFrame` / `writePipeFrame` in `windows_pipe_io.dart`).

### 4.2. State Files: discovery, install, launch stamp

All paths are computed in `AutofillPaths` (without `path_provider`) and depend on the "instance".

**Instance** (`AutofillPaths.instance`):

- taken from the `SAFEBOX_INSTANCE` environment variable;
- stripped of characters outside `[A-Za-z0-9_-]`;
- an empty value is replaced with `default`.

**Base directory** (`AutofillPaths.baseDir()`):

| Platform | Directory |
| --- | --- |
| Windows | `%APPDATA%\SafeBox` |
| Linux | `$XDG_RUNTIME_DIR/safebox` if `XDG_RUNTIME_DIR` is set; otherwise `$HOME/.safebox` |

If `APPDATA` / `HOME` is not set, a `StateError` is thrown.

**Files and addresses** (in the base directory):

| Method | Name | Purpose |
| --- | --- | --- |
| `discoveryFile()` | `autofill-<instance>.json` | Address of the running application (`AutofillEndpoint`). Created by the application. |
| `installFile()` | `autofill-install-<instance>.json` | Path to the application executable (`AutofillInstall`). Created by the application. |
| `launchStampFile()` | `autofill-launch-<instance>.stamp` | Time of the last launch attempt (ISO-8601), used for the cooldown. |
| `socketPath()` | `autofill-<instance>.sock` | Unix socket path. |
| `newPipeName()` | `\\.\pipe\safebox_autofill_<instance>_<8 hex nonce>` | Named pipe name (Windows), random nonce. |

**`AutofillEndpoint`** (discovery):

```json
{
  "version": 1,
  "transport": "pipe" | "unix",
  "address": "<pipe name or socket path>",
  "pid": 12345,
  "instance": "default"
}
```

**`AutofillInstall`** (install):

```json
{
  "version": 1,
  "appPath": "<absolute path to the safebox executable>",
  "instance": "default"
}
```

### 4.3. Communication with the Application over Pipe / Unix Socket

The bridge reads the discovery file and selects the transport based on the `transport` field.

**Unix socket** (`_viaUnix`):

- `Socket.connect(InternetAddress(path, type: unix), 0, timeout: 3s)`;
- send the frame `encodeFrame(req)`, `flush`;
- read one frame with `readFrameFromStream`;
- on `null` or an exception — `{ "error": "not_running" }`; the socket is closed in `finally`.

**Named pipe** (`_viaPipe`, Windows):

- `openPipeClient(name, timeoutMs: 2000)` — `CreateFileW` with `GENERIC_READ | GENERIC_WRITE`, `OPEN_EXISTING`; on `ERROR_PIPE_BUSY` (231), retry in 50 ms steps until the timeout expires;
- `writePipeFrame` + `flushPipe` (`FlushFileBuffers`);
- `readPipeFrame`;
- on `null` or an error — `{ "error": "not_running" }`; the handle is closed in `finally`.

In both cases the bridge forwards the **original JSON request object** unchanged (a copy via `Map<String, dynamic>.from(request)`).

**Server side (implemented in `safebox`)**. For completeness of the protocol:

- **Unix**: `ServerSocket.bind` on `AutofillPaths.socketPath()`; the directory is created with `0700` permissions, the socket with `0600`. A stale socket file is deleted before `bind`. For each connection the server reads one frame, calls the handler, and writes one response frame.
- **Windows**: the named pipe is created in a separate isolate; the loop is `connectPipe` → `readPipeFrame` → handler → `writePipeFrame` → `disconnectPipe`. The service action `{ "action": "__shutdown" }` is used for graceful server shutdown.
- The server handles connections sequentially; parallel requests are not expected.

### 4.4. Auto-launching the Application

`_tryLaunchApp()` is called when the discovery file is missing or the application responds `not_running`.

Algorithm:

1. Read `installFile()`. If the file is missing — return `null` (autofill is disabled in the application; the bridge will respond `not_running`).
2. Parse `AutofillInstall`; if `appPath` does not exist — return `null`.
3. Check `launchStampFile()`: if the file exists and less than `_launchCooldown = 20 s` has elapsed since its modification — return `{ "error": "starting" }` without starting a new process.
4. Write the current time (ISO-8601) into the stamp file, creating parent directories.
5. `Process.start(appPath, ['--tray'], mode: ProcessStartMode.detached)` — a detached process so that Chrome does not kill the application along with the host.
6. Return `{ "error": "starting" }`.

Exceptions are logged to `stderr` and result in `null`.

### 4.5. Messages and Directions

The bridge is a transparent proxy. Directions and content:

| Direction | Frame | Produced by |
| --- | --- | --- |
| `browser_extension → bridge` | `{ "action": "lookup", "url": "..." }` | extension |
| `browser_extension → bridge` | `{ "action": "unlock", "masterPassword": "..." }` | extension |
| `bridge → safebox` | the same object received from the extension | bridge (passthrough) |
| `safebox → bridge` | `{ "passwords": [...] }` / `{ "ok": true }` / `{ "error": "..." }` | application |
| `bridge → browser_extension` | the application response or a bridge-synthesized error | bridge |

The semantics of `action` and the format of `passwords` are defined by the application; see section [9](#9-interaction-with-safebox-and-browser_extension).

### 4.6. Error Handling and Response Codes

The bridge synthesizes the following responses itself:

| Condition | Response |
| --- | --- |
| Discovery file is missing and `_tryLaunchApp()` returned `null` | `{ "error": "not_running" }` |
| Discovery exists, the transport returned `not_running` (socket/pipe unavailable or empty response), and launch failed | `{ "error": "not_running" }` |
| Application is not running, auto-launch performed or cooldown active | `{ "error": "starting" }` |
| Any exception in `main()` | `{ "error": "not_running" }` |
| Response size > `kMaxAutofillMessageBytes` | `{ "error": "response too large" }` |

Responses from the application (including `{ "error": "locked" }`, `{ "error": "wrong_password" }`, `{ "error": "throttled" }`, etc.) are forwarded unchanged.

The branching logic in `main()`:

```text
request = readFrameFromStream(stdin)
if discoveryFile missing:
    response = _tryLaunchApp() ?? { error: not_running }
else:
    endpoint = parse(discovery)
    response = dispatch(endpoint.transport, endpoint.address, request)
    if response.error == "not_running":
        response = _tryLaunchApp() ?? response   // stale discovery
response = sizeCheck(response)
writeFrame(stdout, response); flush
```

### 4.7. URL Matching (`AutofillMatcher`)

`autofill_protocol.dart` provides the `AutofillMatcher.matches(pageUrl, itemUrl)` utility:

- extracts the host; if the scheme is absent, prepends `https://`;
- lowercases and strips the `www.` prefix;
- considers an exact host match or subdomain nesting in either direction a match: `p == i`, `p.endsWith('.' + i)`, `i.endsWith('.' + p)`.

The bridge does not call this function; it is intended for the application (filtering entries by URL).

---

## 5. Code Structure and Entry Points

```plaintext
safebox_bridge/
├── bin/
│   └── safebox_bridge.dart        # Entry point: stdin → discovery → transport → stdout
├── lib/
│   ├── autofill_ipc.dart          # Barrel export: protocol + windows_pipe_io
│   └── src/
│       ├── autofill_protocol.dart # Constants, AutofillPaths, Install, Endpoint, frames, Matcher
│       └── windows_pipe_io.dart   # Win32 FFI: named pipe server/client, SDDL, frame read/write
├── register_host.ps1              # Host registration for Chrome (Windows, registry)
├── register_host.sh               # Host registration for Chrome/Chromium (Linux)
├── pubspec.yaml                   # name: safebox_bridge, version: 2.0.1, sdk ^3.14.0, publish_to: none
├── pubspec.lock
├── analysis_options.yaml
├── .metadata
└── .gitignore
```

Entry point — `bin/safebox_bridge.dart`, the `main(List<String> args)` function:

1. `readFrameFromStream(stdin)` — if `null`, log `no request on stdin` and exit.
2. Read discovery, select the transport, auto-launch if necessary.
3. Check the response size and write the frame to `stdout`.

`lib/autofill_ipc.dart` is a re-export only:

```dart
export 'src/autofill_protocol.dart';
export 'src/windows_pipe_io.dart';
```

Key constants (`autofill_protocol.dart`):

| Constant | Value | Purpose |
| --- | --- | --- |
| `kAutofillHostName` | `com.safebox.bridge` | Native messaging host name |
| `kAutofillProtocolVersion` | `1` | Protocol version in state files |
| `kMaxAutofillMessageBytes` | `1024 * 1024` | Message size limit host → Chrome |
| `kAutofillMaxResults` | `50` | Entry count cap; used by the application |

`windows_pipe_io.dart` exposes the public API:

- server: `createServerPipe(name)`, `connectPipe(h)`, `flushPipe(h)`, `disconnectPipe(h)`, `closePipeHandle(h)`, `pipeLastError()`;
- client: `openPipeClient(name, {timeoutMs = 2000})`;
- frames: `readPipeFrame(h)`, `writePipeFrame(h, msg)`.

The server part is used by the application; the bridge uses the client part.

---

## 6. Build, Run, and Host Registration

### 6.1. Build

Compiling to a native executable:

```bash
# Linux
dart compile exe bin/safebox_bridge.dart -o safebox_bridge

# Windows
dart compile exe bin/safebox_bridge.dart -o safebox_bridge.exe
```

Dependencies are fetched via `dart pub get`.

### 6.2. Native Messaging Host Registration

**Windows** (`register_host.ps1`):

```powershell
.\register_host.ps1 -ExtensionId <chrome-extension-id> `
  [-BridgePath .\safebox_bridge.exe] `
  [-ManifestPath .\com.safebox.bridge.json]
```

The script:

- produces `com.safebox.bridge.json` with the fields `name`, `description`, `path`, `type: "stdio"`, `allowed_origins: ["chrome-extension://<ExtensionId>/"]`;
- writes to the registry `HKCU\Software\Google\Chrome\NativeMessagingHosts\com.safebox.bridge` with the default value = path to the manifest.

`BridgePath` defaults to `safebox_bridge.exe` next to the script; the path is resolved via `Resolve-Path`.

**Linux** (`register_host.sh`):

```bash
./register_host.sh <extension-id> [bridge-path]
```

The script:

- runs `chmod +x` on the bridge;
- produces a manifest with the same content;
- copies `com.safebox.bridge.json` to:
  - `~/.config/google-chrome/NativeMessagingHosts`;
  - `~/.config/chromium/NativeMessagingHosts`.

`bridge-path` defaults to `safebox_bridge` next to the script; the path is normalized via `realpath`.

### 6.3. Run

The bridge is not launched manually: the browser starts it when the extension calls `chrome.runtime.sendNativeMessage('com.safebox.bridge', ...)`.

---

## 7. Debugging and Diagnostics

- **Bridge logs** are written to `stderr` with the `[safebox_bridge]` prefix: `no request on stdin`, `unix connect failed: <Type>`, `pipe open failed: <code>`, `launch failed: <Type>`, `error: <Type>`.
- **stdout** must contain only one protocol frame; any other stdout output will break the exchange.
- **Discovery check**: ensure the file `autofill-<instance>.json` exists in the base directory (see 4.2) and contains a valid `transport`/`address`.
- **Install check**: the file `autofill-install-<instance>.json` must point to an existing `appPath`; otherwise auto-launch will not work and the bridge will respond `not_running`.
- **Launch cooldown**: if `starting` does not give way to success, inspect `autofill-launch-<instance>.stamp` — a repeat launch is possible no more than once per 20 s.
- **Windows pipe**: `openPipeClient` returns `-1` on failure; `pipeLastError()` returns the Win32 code (`ERROR_PIPE_BUSY = 231` is handled by retries).
- **Empty application response** is treated as `not_running` (`readFrameFromStream`/`readPipeFrame` returned `null`).

---

## 8. Security

- **Named pipe permissions (Windows).** The server pipe is created with the SDDL security descriptor `D:P(D;;GA;;;NU)(A;;GA;;;$sid)`: denies access to `NETWORK` and grants full access (`GENERIC_ALL`) only to the current user (`$sid` is obtained via `OpenProcessToken` → `GetTokenInformation(TokenUser)` → `ConvertSidToStringSidW`). This excludes connections from the network and from other users.
- **Unix socket permissions.** The directory is created with `0700` permissions, the socket with `0600`.
- **Origin restriction.** The host manifest contains `allowed_origins: ["chrome-extension://<ExtensionId>/"]` — the browser starts the host only for the specified extension.
- **Size limit.** Incoming frames are bounded by `kMaxAutofillMessageBytes`; a response above the limit is replaced with `response too large`.
- **No secret storage.** The bridge does not retain requests or responses; the master password passes through and is not logged.
- **Detached launch.** The application starts in `detached` mode so that it does not depend on the host process lifetime.

---

## 9. Interaction with safebox and browser_extension

### 9.1. With the `safebox` Application

- The application creates `autofill-<instance>.json` (endpoint) and `autofill-install-<instance>.json` (path to the executable).
- The application runs a named pipe server (Windows, `createServerPipe`/`connectPipe`) or a Unix socket at `AutofillPaths.socketPath()`.
- The application handles `lookup` and `unlock` requests and produces responses; the semantics and format of `passwords` are described in [`../safebox/README.md`](../safebox/README.md).
- The constant `kAutofillMaxResults = 50` and the `AutofillMatcher` utility are intended for use by the application.

### 9.2. With the `browser_extension` Extension

- The extension calls `chrome.runtime.sendNativeMessage('com.safebox.bridge', request)`; the bridge returns one response frame.
- The extension expects responses of the form `{ passwords: [...] }`, `{ ok: true }`, `{ error: "locked" | "starting" | ... }`; handling of the `locked` and `starting` states, retries, and UI are described in [`../browser_extension/README.md`](../browser_extension/README.md).
- `starting` may be either synthesized by the bridge during auto-launch (section 4.4) or returned by the application.
- `not_running` is a bridge-level error; the extension treats it as the application being unavailable.

### 9.3. Error Summary

| Code | Source | Meaning |
| --- | --- | --- |
| `not_running` | bridge | The application is not running and could not be started; or the transport is unavailable |
| `starting` | bridge | Auto-launch performed or 20 s cooldown active |
| `response too large` | bridge | The application response exceeded 1 MiB |
| `locked` | safebox | The vault is locked |
| `wrong_password` | safebox | Wrong master password |
| `throttled` | safebox | Unlock attempt limit exceeded |
| other strings | safebox | Application errors, forwarded unchanged |

---

## 10. Related Documents

- [SafeBoxApp monorepo overview](../README.md)
- [`safebox` main application](../safebox/README.md)
- [`browser_extension` extension](../browser_extension/README.md)
- Версия на русском: [README.ru.md](README.ru.md)
