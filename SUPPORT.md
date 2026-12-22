# SafeBoxApp Support

## Table of Contents

- [1. Scope](#1-scope)
- [2. Channels](#2-channels)
- [3. Response Times](#3-response-times)
- [4. Out of Scope](#4-out-of-scope)
- [5. Related Documents](#5-related-documents)

---

## 1. Scope

This document describes how to get help with the **SafeBoxApp** project — an
offline-first password manager with P2P synchronization over a local network.

The project is maintained by a single developer on a best-effort basis.
There is no commercial support.

---

## 2. Channels

| What you need | Where to go |
| --- | --- |
| Report a bug | [GitHub Issues](https://github.com/45474F52/SafeBoxApp/issues) — use the bug report template |
| Suggest a feature | [GitHub Issues](https://github.com/45474F52/SafeBoxApp/issues) — label `enhancement` |
| Ask a usage question | [GitHub Issues](https://github.com/45474F52/SafeBoxApp/issues) |
| Report a vulnerability | **Only** via [`SECURITY.md`](SECURITY.md). Do not use public channels |
| Discuss the project | [GitHub Discussions](https://github.com/45474F52/SafeBoxApp/discussions) — if enabled |

Do not use public channels for anything security-sensitive.

---

## 3. Response Times

- **Issues:** triaged within 5 business days.
- **Discussions:** community-driven; the maintainer responds when possible.
- **Vulnerabilities:** per [`SECURITY.md`](SECURITY.md) — Critical ≤ 24 h, High ≤ 48 h, Medium ≤ 5 days, Low ≤ 10 days.

These are targets, not guarantees. The project is maintained by a single
developer and no SLA is offered.

---

## 4. Out of Scope

- **Individual environment setup** — OS, router, corporate policies.
- **Third-party dependencies** — contact their maintainers. The list of
  dependencies is in [`THIRD_PARTY_LICENSES.md`](THIRD_PARTY_LICENSES.md).
- **Data recovery** — if the master password, BIP39 mnemonic, or Shamir
  shares are lost, recovery is impossible by design.
- **iOS and macOS** — these platforms are not supported (see [`README.md`](README.md#subprojects)).

---

## 5. Related Documents

- [`README.md`](README.md) — project overview and build instructions.
- [`SECURITY.md`](SECURITY.md) — security policy and vulnerability reporting.
- [`LICENSE`](LICENSE) — MIT license text.
- Версия на русском: [`SUPPORT.ru.md`](SUPPORT.ru.md).
