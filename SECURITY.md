# SafeBoxApp Security Policy

## Table of Contents

- [1. Scope](#1-scope)
- [2. Security Architecture](#2-security-architecture)
  - [2.1. Cryptographic Specifications](#21-cryptographic-specifications)
  - [2.2. Key Management](#22-key-management)
  - [2.3. Attack Surface Mitigation](#23-attack-surface-mitigation)
- [3. Vulnerability Reporting](#3-vulnerability-reporting)
  - [3.1. Responsible Disclosure](#31-responsible-disclosure)
  - [3.2. Response Timeline](#32-response-timeline)
  - [3.3. Recognition](#33-recognition)
- [4. User Guidelines](#4-user-guidelines)
  - [4.1. Mandatory Practices](#41-mandatory-practices)
  - [4.2. Prohibited Actions](#42-prohibited-actions)
  - [4.3. Incident Response](#43-incident-response)
- [5. Data Handling Policy](#5-data-handling-policy)
- [6. Legal & Compliance](#6-legal--compliance)
- [7. Contacts and Last Updated](#7-contacts-and-last-updated)

---

## 1. Scope

This document defines the security architecture, threat model, vulnerability reporting process, and user guidelines for the **SafeBoxApp** project — an offline-first password manager with P2P synchronization over a local network.

**This policy applies to:**

- the main `safebox` application (Android, Windows, Linux);
- the `browser_extension` browser extension (Manifest V3);
- the `safebox_bridge` native messaging host;
- the P2P synchronization protocol over a local network (HTTP server/client, discovery, pairing).

**This policy does not apply to:**

- iOS and macOS — these platforms are not supported;
- third-party dependencies (reports should be sent to their maintainers);
- the security of the operating system and user environment (OS compromise, malware, physical access);
- social engineering attacks targeting end users.

---

## 2. Security Architecture

### 2.1. Cryptographic Specifications

| Component | Algorithm / Standard | Parameters |
| --- | --- | --- |
| Vault data encryption | AES-256-GCM | 32-byte key; 12-byte initialization vector (`Random.secure()`); 128-bit tag; AAD = `utf8(CryptoPurpose)`; `VaultEnvelope` version 1 |
| Master password key derivation | PBKDF2-HMAC-SHA256 | 300,000 iterations; 32-byte salt; 32-byte output; executed in `Isolate.run`; password zeroed in `finally` |
| Verifier (key check) | HMAC-SHA256 | Message `verify:v1`; constant-time comparison; no data decryption required |
| Recovery mnemonic | BIP39 | 12 words; encrypted with `VaultKey` (purpose `vault-mnemonic`) |
| Secret sharing | Shamir's scheme | Over a large prime field; `threshold >= 2`, `totalShares >= threshold`; coefficients — `FortunaRandom` (pointycastle) |
| Synchronization: key agreement | ECDH P-256 (long-term device key) | Long-term private key stored in `flutter_secure_storage`; freshness provided by one-time random numbers (nonces) |
| Synchronization: session key derivation | HKDF-SHA256 | Salt = `safebox-sync-v2\|<sorted nonces>`; info = `safebox-sync-session-key-v2\|<sessionId>`; 32-byte output |
| Synchronization: channel encryption | AES-256-GCM | 12-byte initialization vector; 128-bit tag; AAD = `safebox-sync-v2\|<sessionId>\|<route>` |
| Synchronization: SAS | SHA-256 | 6 digits derived from the hash of the session key and sorted public keys and nonces |
| Long-term secret storage | `flutter_secure_storage` | Android: RSA OAEP + AES-GCM (key in Android KeyStore); Windows: DPAPI (AES-GCM hybrid + Windows Credential Manager); Linux: libsecret / keyring (GNOME Keyring, KWallet) |

> Forward secrecy is intentionally absent in the synchronization protocol: the device key is long-term, and freshness of session keys is provided by one-time random numbers.

### 2.2. Key Management

**Master password and `VaultKey`.**

- The master password (minimum 8 characters) is transformed into `passwordKey` via PBKDF2-HMAC-SHA256 (300,000 iterations, 32-byte salt) in a separate isolate.
- `VaultKey` is a random 256-bit vault encryption key. It is encrypted with `passwordKey` (purpose `vault-master-key`) and stored in `vault_meta.json`.
- The BIP39 mnemonic is encrypted with the same `VaultKey` (purpose `vault-mnemonic`) and stored alongside.
- The verifier (`HMAC-SHA256(VaultKey, "verify:v1")`) allows verifying the key without decrypting data; comparison is performed in constant time.

**Changing the master password.**

- Only the `VaultKey` wrapper is re-encrypted; the `VaultKey` itself does not change.
- New metadata is staged in `vault_meta.json.new`; the commit is performed via the journal (`vault_meta.journal`) with steps `rename_bak` → `promote_new`. On failure, a rollback to the previous state is performed.
- `discardPasswordChange` removes the staged files.

**Recovery and rotation.**

- Recovery via mnemonic or Shamir shares grants access to `VaultKey`.
- `resetMasterPasswordWithRotation` creates a new `VaultKey` wrapper under a new key and a new mnemonic; the old `VaultKey` becomes useless.
- Password change and recovery are performed in a critical section (`VaultBusyController`), during which auto-lock skips a tick.

**Long-term synchronization key.**

- The long-term private ECDH P-256 key (scalar `d`) is stored only in `flutter_secure_storage` under the key `sb_sync_identity_sk<instance>`. It does not appear in plain JSON or vault files.
- If the record is corrupted, a new key is generated; existing pairings will need to be re-established.

**Session synchronization keys.**

- The session key is derived via HKDF-SHA256 from the ECDH shared secret and one-time random numbers; it lives for the duration of the synchronization session.
- When the session is destroyed (`destroy()`), the key bytes are zeroed (`fillRange(0, length, 0)`).
- The pairing session lifetime is 60 seconds; a maximum of 3 SAS attempts.

**Master password brute-force protection (`BruteForceProtector`).**

- 3 free attempts; then progressive delay: 30 s → 5 min → 30 min → 2 h (maximum tier at `attempts >= 6`).
- The state (`security_state.json`) is signed with HMAC-SHA256; the signing key (32 bytes) is stored in `flutter_secure_storage`. The file cannot be forged or transferred to another machine/user.
- **Fail-closed behavior**: file exists, key lost → state forcibly "locked at maximum"; key exists, file deleted → the same; key store unavailable → `StorageException`, no silent reset is performed.
- **Monotonic clock**: `_now` does not go backwards when the system time is rolled back (going forward is an accepted limitation).
- Public operations are serialized by an internal gate — lost updates are impossible.
- Audit: `unlockFailure`, `lockoutTriggered`, `unlockSuccess`.

### 2.3. Attack Surface Mitigation

| Vector | Mitigation |
| --- | --- |
| Master password brute-force | Progressive delay (see 2.2); `BruteForceProtector.checkCanAttempt()` is checked **before** KDF — a blocked rejection is cheap |
| Vault file tampering or rollback | AAD is bound to `CryptoPurpose` (file purpose) and authenticated by the GCM tag; corrupted metadata is recovered from `.bak`/`.new`/journal |
| Synchronization channel tampering (reflection) | AAD includes `sessionId` and `route`; frames transmitted along a different route or in a different session cannot be decrypted |
| Invalid curve points | When decoding a public key, it is verified that `n * P` is the point at infinity |
| Pairing spoofing | ECDH + SAS (6 digits); both parties confirm each other; passive LAN eavesdropping is neutralized by ECDH |
| Local autofill channel tampering | Windows: named pipe with SDDL `D:P(D;;GA;;;NU)(A;;GA;;;$sid)` (NETWORK denied, access only to the current user); Linux: Unix socket with `0700`/`0600` permissions |
| Unauthorized native host launch | The host manifest contains `allowed_origins: ["chrome-extension://<ExtensionId>/"]` |
| Autofill channel overflow | Limit `kMaxAutofillMessageBytes = 1 MiB`; a response exceeding the limit is replaced with `{ "error": "response too large" }` |
| Master password leakage via the extension | The master password is transmitted only via `chrome.runtime.sendMessage` and native messaging; the field is cleared after submission; it is not logged |
| Memory reading | Sensitive keys are zeroed after use (`zeroize`, `fillRange`); the password in the KDF isolate is zeroed in `finally` |
| Screen capture (Android) | `FLAG_SECURE` (enabled by default) |
| Screen capture (Windows/Linux) | Not supported at the OS level; protection is absent |
| LAN eavesdropping | End-to-end encryption of the synchronization channel (AES-256-GCM); the synchronization server accepts requests only from private addresses |
| Extension privilege escalation | Manifest V3 isolation; `extension_pages` CSP: `script-src 'self'`, `object-src 'self'` |

---

## 3. Vulnerability Reporting

### 3.1. Responsible Disclosure

Reports from security researchers are welcome. Please follow this process:

1. **Do not** disclose information about the vulnerability publicly before the coordinated fix release.
2. Send details to [dev.aes.274@gmail.com](mailto:dev.aes.274@gmail.com) or via [GitHub Security Advisories](https://github.com/45474F52/SafeBoxApp/security/advisories).
3. Include:
   - the vulnerability type and affected component (`safebox`, `safebox_bridge`, `browser_extension`, synchronization protocol...);
   - steps to reproduce (minimal, isolated);
   - an impact assessment;
   - suggested mitigation (optional).

### 3.2. Response Timeline

| Severity | Acknowledgement | Fix Target |
| --- | --- | --- |
| Critical (remote code execution, key extraction) | ≤ 24 hours | ≤ 7 days |
| High (authentication bypass, data leak) | ≤ 48 hours | ≤ 14 days |
| Medium (logic flaw, denial of service) | ≤ 5 days | Next release |
| Low (UI, minor metadata leak) | ≤ 10 days | Backlog |

### 3.3. Recognition

Authors of reports on valid, previously undisclosed vulnerabilities may be acknowledged in release notes (with their consent).

---

## 4. User Guidelines

### 4.1. Mandatory Practices

- Use a high-entropy master password (≥ 12 characters, mixed character sets).
- Store the BIP39 mnemonic **only on physical, offline media**.
- Configure Digital Legacy parameters during initial setup.
- Keep the application up to date.

### 4.2. Prohibited Actions

- Do not transmit the master password, mnemonic, or Shamir shares via email, messaging apps, or cloud storage.
- Do not disable inactivity lock or screenshot protection (on Android).
- Do not run SafeBox on rooted/jailbroken devices or in compromised OS environments.
- Do not modify the application binaries or inject code into `safebox_bridge` or the extension.

### 4.3. Incident Response

If you suspect compromise:

1. Immediately change the master password (if access is still possible).
2. Revoke active sessions and trusted devices via the synchronization settings.
3. Generate a new BIP39 mnemonic and/or new Shamir shares (recovery with rotation).
4. Reinstall the application from an official source.
5. Audit synchronized devices.

---

## 5. Data Handling Policy

| Data Type | Storage Location | Encryption | Retention |
| --- | --- | --- | --- |
| Vault records (passwords, OTP, cards, notes, identities) | Local files in the application support directory | AES-256-GCM (AAD = `CryptoPurpose`) | Until deleted by the user |
| `VaultKey` (wrapped) | `vault_meta.json` | AES-256-GCM under `passwordKey` | Until password change/reset |
| BIP39 mnemonic | `vault_meta.json` | AES-256-GCM under `VaultKey` | Until rotation/reset |
| Long-term synchronization key (P-256 private key) | `flutter_secure_storage` | Platform secure storage | Until key deletion |
| `security_state.json` signing key | `flutter_secure_storage` | Platform secure storage | Permanently |
| Brute-force state | `security_state.json` (HMAC-signed) | HMAC-SHA256; key in secure storage | Permanently |
| Synchronization metadata (`sync_state.json`, `paired_devices.json`) | Local directory | Plain JSON / HMAC-signed; contains no secrets | Until deletion/reset |
| Autofill discovery/install files | `AutofillPaths.baseDir()` directory | Plain JSON; contains no secrets | Until application termination |
| Telemetry / analytics | **Not collected** | N/A | N/A |

**Zero-knowledge guarantee.** The SafeBoxApp developer has no technical means to access, recover, or decrypt user data: all keys and secrets are stored only on the user's device, and no cloud services are used. The only internet request is the HIBP breach check, performed at the user's explicit action.

---

## 6. Legal & Compliance

- This policy supplements the [MIT License](LICENSE).
- SafeBoxApp is provided "AS IS" without warranty; the user is responsible for secure deployment.
- Applicable local data protection laws (GDPR, CCPA, etc.) govern user data; SafeBoxApp does not process personal data externally.
- Copyright (c) 2025–2026 AES.

---

## 7. Contacts and Last Updated

- **Email:** [dev.aes.274@gmail.com](mailto:dev.aes.274@gmail.com)
- **GitHub Security Advisories:** [https://github.com/45474F52/SafeBoxApp/security/advisories](https://github.com/45474F52/SafeBoxApp/security/advisories)

**Last updated:** December 22, 2026

---

- Версия на русском: [SECURITY.ru.md](SECURITY.ru.md)
