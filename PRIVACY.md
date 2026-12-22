# SafeBoxApp Privacy Policy

## Table of Contents

- [1. Scope](#1-scope)
- [2. Data Collection](#2-data-collection)
- [3. Local Storage](#3-local-storage)
- [4. Browser Extension](#4-browser-extension)
- [5. P2P Synchronization](#5-p2p-synchronization)
- [6. Third Parties](#6-third-parties)
- [7. User Rights](#7-user-rights)
- [8. Changes](#8-changes)
- [9. Contact](#9-contact)
- [10. Related Documents](#10-related-documents)

---

## 1. Scope

This policy covers the **SafeBoxApp** project:

- the main `safebox` application (Android, Windows, Linux);
- the `browser_extension` browser extension (Manifest V3);
- the `safebox_bridge` native messaging host;
- the P2P synchronization protocol over a local network.

---

## 2. Data Collection

SafeBoxApp does **not** collect, store, or transmit personal data:

- no telemetry;
- no analytics;
- no accounts or registration;
- no cookies;
- no trackers;
- no advertising identifiers;
- no crash reports.

The only outbound network request is the **Have I Been Pwned** (HIBP)
breach check, performed at the user's explicit action. No other internet
requests are made by the application.

---

## 3. Local Storage

All user data — passwords, OTP accounts, bank cards, secure notes, profiles,
settings — is stored locally on the user's device:

- **Location:** application support directory (platform-specific).
- **Encryption at rest:** AES-256-GCM with a 256-bit `VaultKey`.
- **Key derivation:** PBKDF2-HMAC-SHA256, 300,000 iterations.
- **Long-term secrets** (synchronization identity key, brute-force signing
  key): stored in platform secure storage (Android KeyStore, Windows DPAPI,
  Linux keyring) via `flutter_secure_storage`.
- **Master key:** never persisted in plaintext; zeroed in memory on
  lock/logout.

The developer has no technical means to access, recover, or decrypt user
data. See [`SECURITY.md`](SECURITY.md) for the full cryptographic
specification.

---

## 4. Browser Extension

The `browser_extension` extension:

- **Does not collect** browsing history, page content, or any other data.
- **Does not store** credentials or the master password.
- **Does not use** cookies or browser storage for user data.
- **Reads page content only** to identify login/password fields for autofill
  (via `content_scripts` injected on `http://*/*` and `https://*/*`).
- **Communicates only** with the local application via the native messaging
  host `com.safebox.bridge` — no remote servers, no third parties.

Declared permissions and their rationale are documented in
[`browser_extension/README.md`](browser_extension/README.md#5-permissions-and-rationale).

---

## 5. P2P Synchronization

Synchronization happens directly between paired devices on the same local
network:

- **Transport:** HTTP server/client over LAN, no cloud relay.
- **Pairing:** ECDH P-256 key agreement + 6-digit SAS confirmation.
- **Channel encryption:** AES-256-GCM with per-session keys.
- **Server access:** only accepted from private (RFC 1918) addresses.

No developer-controlled server is involved. Traffic does not leave the
local network.

---

## 6. Third Parties

No user data is sold, shared, or transferred to third parties. No
advertising, tracking, or analytics services are integrated.

Third-party software components included in SafeBoxApp are listed in
[`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md). These components run
locally and do not transmit user data.

---

## 7. User Rights

All user data is stored on the user's devices only:

- **Access:** all data is accessible through the application.
- **Deletion:** removing the application removes all associated data.
- **Portability:** export/import via the application's backup features
  (see [`safebox/README.md`](safebox/README.md)).
- **No server-side copy:** there is no server-side data to request or
  delete.

---

## 8. Changes

This policy may be updated. The "Last updated" date below reflects the
most recent revision. Significant changes will be noted in release notes.

---

## 9. Contact

Questions about this policy: **<dev.aes.274@gmail.com>**

Security issues: see [`SECURITY.md`](SECURITY.md).

**Last updated:** 2026-12-22

---

## 10. Related Documents

- [`README.md`](README.md) — project overview.
- [`SECURITY.md`](SECURITY.md) — security policy and data handling details.
- [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md) — third-party components.
- Версия на русском: [`PRIVACY.ru.md`](PRIVACY.ru.md).
