# SafeBox Autofill — Browser Extension

A Manifest V3 extension that adds autofill of logins and passwords from SafeBox on web pages. Credentials are not stored in the extension: it requests them from the local SafeBox application through the native messaging host `com.safebox.bridge` (subproject [`safebox_bridge`](../safebox_bridge/README.md)).

Extension version — **2.0.1**.

## Table of Contents

- [1. Purpose and Scope](#1-purpose-and-scope)
- [2. Requirements and Compatibility](#2-requirements-and-compatibility)
- [3. Installing the Extension](#3-installing-the-extension)
- [4. User Scenarios](#4-user-scenarios)
- [5. Permissions and Rationale](#5-permissions-and-rationale)
- [6. Extension Architecture](#6-extension-architecture)
- [7. Manifest: Structure and Key Fields](#7-manifest-structure-and-key-fields)
- [8. Scripts: background, content, popup](#8-scripts-background-content-popup)
- [9. Browser APIs Used](#9-browser-apis-used)
- [10. Protocol with safebox_bridge](#10-protocol-with-safebox_bridge)
- [11. Build, Load, and Debug](#11-build-load-and-debug)
- [12. Security and Limitations](#12-security-and-limitations)
- [13. Repository Structure](#13-repository-structure)
- [14. Related Documents](#14-related-documents)

---

## 1. Purpose and Scope

`browser_extension` is a subproject of the SafeBoxApp monorepo that implements the **SafeBox Autofill** browser extension.

Functions:

- detect login and password fields on web pages;
- request saved credentials from SafeBox through native messaging;
- show a dropdown list of entries under the active field and fill the selected entry;
- handle the “application locked” and “application starting” states.

The extension does not store the master password or credentials: they are passed to SafeBox through the native host `com.safebox.bridge`.

---

## 2. Requirements and Compatibility

- **Manifest V3** — tested only in Microsoft Edge. Support for non-Chromium browsers is currently absent but planned.
- **Native messaging host** `com.safebox.bridge`. Host registration scripts are in the [`safebox_bridge`](../safebox_bridge/README.md) subproject; without a registered host, `lookup`/`unlock` requests fail.
- **Localization**: Russian and English, selected by `navigator.language` (prefix `ru` → Russian, otherwise English). The `_locales` directory is not used.

---

## 3. Installing the Extension

The extension is distributed as an unpacked directory (no build is provided in the repository — see section [11](#11-build-load-and-debug)).

1. Ensure that the native host `com.safebox.bridge` is installed and registered.
2. Open the browser extensions page (for example, `edge://extensions`).
3. Enable developer mode.
4. Click “Load unpacked” and select the `browser_extension` directory.
5. Ensure that the **SafeBox Autofill** extension version 2.0.1 appears in the list and is enabled.

---

## 4. User Scenarios

### 4.1. Focusing an Input Field

`content.js` listens for `focusin` and identifies the field:

- **password** — `<input type="password">`;
- **login** — `<input>` with type `text`, `email`, `tel`, or no type, if it has `autocomplete="username"`/`email` or if the same form/document contains a password field and the login field comes before it in the DOM.

When a suitable field is focused, the extension sends `safebox_lookup` with the page URL.

### 4.2. Dropdown List and Filling

When `passwords` is non-empty, a list of entries opens under the field. A row shows `title` (otherwise `username`, otherwise “(no title)”) and the `username` subtitle.

When an entry is selected:

- `username` and `password` are written to the login and password fields;
- values are set through the native `value` setter with `input` and `change` events (compatible with React/Vue and similar);
- focus moves to the password field;
- the list closes.

For a password field, the login is found as the nearest preceding visible and enabled field of a suitable type in the same form/document; for a login field, the password is found in the same form/document.

### 4.3. Locked and Starting States

- `error: "locked"` → the list shows “SafeBox is locked” and “Unlock”. Clicking opens the `unlock.html` window.
- `error: "starting"` → the list shows “Starting SafeBox…” and retries the request after 1.5 s, no more than 10 attempts in a row; retry only if the field is still focused. On a successful response, the counter resets.

### 4.4. Closing the List and Positioning

The list closes on `Escape`, on `pointerdown` outside the list and anchor field, and when another field is requested. On scroll and window resize, the list is repositioned under the field.

### 4.5. Behavior After Unlock

After a successful unlock, `background.js` sends `safebox_unlocked` to the original tab. If the anchor field still exists, `content.js` closes the list and repeats `safebox_lookup`.

---

## 5. Permissions and Rationale

| Permission / manifest field | Purpose in code |
| --- | --- |
| `nativeMessaging` | Exchange with `com.safebox.bridge` via `chrome.runtime.sendNativeMessage` (`background.js`). |
| `tabs` | Send `safebox_unlocked` to the original tab (`background.js`). |
| `content_scripts.matches` (`http://*/*`, `https://*/*`) | Inject `content.js` and `styles.css` into all HTTP/HTTPS pages. |
| `content_scripts.all_frames: true` | The script runs in all frames. |
| `content_scripts.run_at: document_idle` | Injection after the document loads. |
| `content_security_policy.extension_pages` | `script-src 'self'`, `object-src 'self'`, `connect-src 'self' http://127.0.0.1:1104 ws://127.0.0.1:1104`. |

Declared in the manifest but unused in code and planned for removal: `activeTab`, `scripting`, `storage`, `host_permissions: http://127.0.0.1:1104/*`.

---

## 6. Extension Architecture

```mermaid
flowchart LR
  subgraph Page["Web page"]
    CS["content.js"]
    UI["DOM: .safebox-autofill-dropdown"]
  end
  subgraph Ext["Extension"]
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

- **`content.js` + `styles.css`** — run in the page context: detect fields, show the list, fill values.
- **`background.js`** — service worker: receives messages, calls the native host, manages the unlock window.
- **`unlock.html` + `unlock.js`** — master password window opened via `chrome.windows.create({ type: 'popup' })`.

There is no `action` key in the manifest — there is no separate browser popup panel.

---

## 7. Manifest: Structure and Key Fields

File `manifest.json`:

- `manifest_version: 3`
- `name: "SafeBox Autofill"`
- `version: "2.0.1"`
- `description: "SafeBox autofill via native messaging."`
- `permissions: ["nativeMessaging", "activeTab", "scripting", "storage", "tabs"]`
- `host_permissions: ["http://127.0.0.1:1104/*"]`
- `content_security_policy.extension_pages`: `script-src 'self'; object-src 'self'; connect-src 'self' http://127.0.0.1:1104 ws://127.0.0.1:1104`
- `background.service_worker: "background.js"`
- `content_scripts`: one block — `matches: ["http://*/*", "https://*/*"]`, `js: ["content.js"]`, `css: ["styles.css"]`, `run_at: "document_idle"`, `all_frames: true`

---

## 8. Scripts: background, content, popup

### `background.js` (service worker)

- `HOST = 'com.safebox.bridge'`; the `native(req, cb)` wrapper over `sendNativeMessage` returns `{ error: message }` on `lastError` and `{ error: 'empty' }` on an empty response.
- `safebox_lookup` → `native({ action: 'lookup', url })`, response via `sendResponse`.
- `safebox_unlock` → stores `sender.tab.id`, opens `unlock.html` (`type: 'popup'`, 380×260, `focused: true`), responds `{ ok: true }`.
- `safebox_unlock_submit` → `native({ action: 'unlock', masterPassword })`; on `resp.ok`, closes the unlock window and sends `safebox_unlocked` to the original tab. If the original tab is unknown (`unlockTabId == null`), sending is skipped — a no-op.

### `content.js` (content script)

- Localization by `navigator.language`; `USER_TYPES = {text, email, tel, ''}`, `MAX_RETRIES = 10`.
- Field detection: `isPw`, `isUser`, `findUsernameField`.
- `suppressBrowserAutofill` sets `autocomplete="new-password"` for passwords and `off` for others.
- `setNativeValue` — native `value` setter + `input` and `change` events; `fill` fills the login/password pair and moves focus.
- `render`/`position`/`row` create and position `.safebox-autofill-dropdown` (`.safebox-autofill-item`, `-title`, `-sub`) under the field, accounting for scrolling.
- `lookup` handles bridge responses (`starting` → retry, `locked` → unlock row, empty list → close, non-empty → list).
- `scheduleRetry` — 1.5 s timer, at most 10 attempts, retry only while focus remains.
- Global listeners: `focusin`, `pointerdown` (capture), `keydown` (`Escape`), `scroll`/`resize`.
- On `safebox_unlocked` from background — close the list and repeat `lookup` for the anchor field.
- After filling, `focusin` is ignored for 500 ms (`suppressUntil`).

### `unlock.html` / `unlock.js` (unlock window)

A page with a master password field, a button, and an error area; styles are embedded in the HTML. `unlock.js` localizes labels, sends `safebox_unlock_submit` on button click or `Enter`, disables the button during the request, and clears the field. Errors: `wrong_password` → “Wrong password”, `throttled` → “Too many attempts, wait”, otherwise → “App is not available”. `background.js` closes the window on success.

---

## 9. Browser APIs Used

- `chrome.runtime`: `sendMessage`, `onMessage`, `lastError`, `getURL`, `sendNativeMessage`.
- `chrome.windows`: `create`, `remove`.
- `chrome.tabs`: `sendMessage`.
- DOM/Web: `navigator.language`, `addEventListener` (`focusin`, `pointerdown`, `keydown`, `scroll`, `resize`), `createElement`, `getBoundingClientRect`, `requestAnimationFrame`, native `value` setter, `Event('input')`, `Event('change')`.

The reviewed scripts do not use `chrome.scripting`, `chrome.storage`, `chrome.action`, or `fetch`/`WebSocket` to `127.0.0.1:1104`.

---

## 10. Protocol with safebox_bridge

### Transport

Native messaging, host `com.safebox.bridge`; one-shot requests via `chrome.runtime.sendNativeMessage`; JSON objects. Transport errors are `{ error: <string> }`, including `{ error: 'empty' }` on an empty response.

### Extension → bridge

| `action` | Fields | Purpose |
| --- | --- | --- |
| `lookup` | `url: string` | Request entries for the URL. |
| `unlock` | `masterPassword: string` | Attempt to unlock the vault. |

### Bridge → extension

`lookup`:

- `{ passwords: Array<{ title?, username?, password? }> }` — list of entries; the `title`, `username`, and `password` fields are guaranteed by the host;
- `{ error: "locked" }` — vault is locked;
- `{ error: "starting" }` — application is starting;
- `{ error: <string> }` — other errors.

`unlock`:

- `{ ok: true }` — success;
- `{ error: "wrong_password" }` — wrong master password;
- `{ error: "throttled" }` — attempt limit exceeded;
- `{ error: <string> }` — other errors.

### Internal extension messages

| Type | Direction | Fields | Response |
| --- | --- | --- | --- |
| `safebox_lookup` | content → background | `url?: string` | bridge response for `lookup` |
| `safebox_unlock` | content → background | — | `{ ok: true }` |
| `safebox_unlock_submit` | unlock.html → background | `masterPassword: string` | bridge response for `unlock` |
| `safebox_unlocked` | background → content (tab) | — | none |

### Lookup and Unlock Sequence

```mermaid
sequenceDiagram
  participant U as User
  participant C as content.js
  participant B as background.js
  participant N as com.safebox.bridge
  U->>C: focus a field
  C->>B: safebox_lookup {url}
  B->>N: {action:"lookup", url}
  N-->>B: passwords | error
  B-->>C: response
  alt error = "locked"
    U->>C: “Unlock”
    C->>B: safebox_unlock
    B->>U: unlock.html window
    U->>B: safebox_unlock_submit {masterPassword}
    B->>N: {action:"unlock", masterPassword}
    N-->>B: {ok:true}
    B->>C: safebox_unlocked
    C->>B: safebox_lookup (repeat)
  end
```

---

## 11. Build, Load, and Debug

**Build.** There are no build scripts or dependencies: the extension is loaded as an unpacked directory. Packaging (zip/crx) has not been worked out.

**Load.** See section [3](#3-installing-the-extension).

**Debugging.**

- `background.js` — `edge://extensions` → extension card → “Inspect views: service worker”.
- `content.js` — page DevTools, console in the extension context; the list DOM is `.safebox-autofill-dropdown` in `document.body`.
- `unlock.html` — right-click the window → “Inspect”.
- Native host — ensure that `com.safebox.bridge` is registered and responds to `lookup`/`unlock`; `{ error: 'empty' }` means the host returned an empty response.

---

## 12. Security and Limitations

- **CSP** `extension_pages` allows scripts and objects only from `'self'`, and connections only from `'self'`, `http://127.0.0.1:1104`, and `ws://127.0.0.1:1104`.
- **Master password** is passed only via `chrome.runtime.sendMessage` and native messaging; the field is cleared after sending.
- **Credentials are not stored** in the extension; the list of entries exists only in the DOM and is removed when closed.
- **Injection into all HTTP/HTTPS pages and all frames** (`all_frames: true`) is the current intentional behavior; domain restrictions are not being considered.
- **Suppressing browser autofill** via `autocomplete` is not a security mechanism but prevents conflicts with the built-in password manager.
- **Retry limit**: no more than 10 `lookup` attempts while `starting`, with a 1.5 s interval.

---

## 13. Repository Structure

```plaintext
browser_extension/
├── manifest.json      # MV3 manifest: permissions, content_scripts, service worker, CSP
├── background.js      # Service worker: native messaging, unlock window, message routing
├── content.js         # Content script: field detection, dropdown, filling, retries
├── styles.css         # Dropdown styles (.safebox-autofill-*)
├── unlock.html        # Unlock window page
├── unlock.js          # Master password form logic, localization, error handling
└── .gitignore         # Git ignore rules
```

---

## 14. Related Documents

- [SafeBoxApp monorepo overview](../README.md)
- [`safebox` main application](../safebox/README.md)
- [`safebox_bridge` autofill bridge](../safebox_bridge/README.md)
- Версия на русском: [README.ru.md](README.ru.md)
