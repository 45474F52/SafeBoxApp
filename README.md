# SafeBox: Автономный менеджер паролей с P2P синхронизацией

<p align="center">
  <a href="#-english">🇺🇸 English</a> | <a href="#-русский">🇷🇺 Русский</a>
</p>

---

# 🇺🇸 English

## Overview
SafeBox is a self-hosted, offline-first credential manager engineered for maximum privacy and cryptographic security. It eliminates dependency on cloud infrastructure, third-party servers, and internet connectivity. All sensitive data is stored locally, encrypted with industry-standard algorithms, and synchronized directly between devices over a local area network (LAN).

## Key Capabilities

### 🔑 Credential Management
*   **Complete CRUD:** Full lifecycle management for passwords with hierarchical organization.
*   **Advanced Filtering:** Search by login, URL, tags, or security metrics. Multi-parameter sorting capabilities.
*   **Security Audit:** Built-in password strength analyzer, duplicate detection, and comprehensive security scoring.
*   **Generators:** Cryptographically secure random password generator and customizable human-readable passphrase engine.

### 🔄 Autofill Integration
SafeBox provides a robust ecosystem for seamless credential injection across platforms:
*   **Desktop (Linux/Windows):**
    *   Utilizes a dedicated browser extension (Manifest V3) communicating with the SafeBox bridge via a secure local HTTP bridge.
    *   Ensures passwords are never transmitted over the internet; all communication is restricted to `localhost`.
    *   *Compatibility:* Currently optimized and tested on **Opera**.
*   **Android (In Development):**
    *   Integration of the native `android.service.autofill.AutofillService` for system-level autofill in mobile applications and browsers.
    *   Supports biometric prompt fallback and secure dataset management.
*   **Distribution:**
    *   Official publication in the Chrome Web Store and Firefox Add-ons is planned for the near future.

## Security Architecture

| Layer | Implementation Specification |
| :--- | :--- |
| **Encryption**|AES-256-GCM for data at rest; versioned envelope with 12-byte IV and AAD bound to file purpose and vault generation (tamper & rollback protection).|
| **Key Derivation**|Argon2id (64 MiB, 3 iterations, parallelism 4) with unique salt. Legacy PBKDF2-HMAC-SHA256 (300,000 iterations) vaults are transparently re-wrapped on first successful login.|
| **Authentication**|Master key validation via HMAC-SHA256 with an HKDF-separated MAC key and constant-time comparison.|
| **Session Management**|Volatile in-memory key storage with full teardown on logout/lock (sync server stopped, bridge token invalidated). Auto-termination on inactivity, app switch, or OS lock.|
| **Anti-Brute Force**|Progressive backoff: 30 s / 5 min / 30 min / 2 h lockouts as failed attempts accumulate; enforced on UI login and local API unlock alike.|
| **Privacy Shield**|OS-level screenshot/screen recording protection and zero-telemetry policy.|
| **Storage Reliability**|Atomic writes with automatic previous-version backup and corruption recovery.|

## P2P Synchronization
* **Local Network Only**: Direct device-to-device communication over HTTP. No relay servers, no internet access.
* **Pairing**: QR-code exchange or UDP discovery, mutual user confirmation on both devices, and SAS code (short authentication string) comparison to detect man-in-the-middle attempts.
* **Transport Security**: Ephemeral ECDH (P-256) key exchange; payloads encrypted with AES-256-GCM under a per-session key with AAD bound to the session token and route.
* **Sessions**: Short-lived bearer tokens (5-minute TTL); unauthenticated requests rejected, handshake spam throttled with cooldowns.
* **Conflict Resolution**: Last-write-wins merge with tombstone propagation; encrypted version history with per-item rollback.
* **Rate Limiting**: Automated temporary ban mechanism to prevent network abuse.

## Backup, Recovery & Legacy

### Cryptographic Recovery
*   **BIP39 Mnemonic:** 12-word recovery phrase generation for master key restoration.
*   **Shamir Secret Sharing (SSS):**
    *   Configurable threshold scheme (M-of-N) for distributed key shards.
    *   *Default Configuration:* **3-of-5** threshold (3 fragments required to reconstruct the key from 5 generated).
    *   *One-Time Use:* Recovery seeds are cryptographically invalidated after successful restoration to prevent reuse attacks.

### Digital Legacy (Dead Man's Switch)
*   Configurable inactivity threshold (7–90 days).
*   Designation of trusted contacts for emergency access workflows.
*   Automated activation of legacy mode upon threshold breach, allowing heirs to reconstruct access via SSS shards without exposing the original master key.

## Technical Stack
*   **Core Framework:** Flutter (Dart)
*   **Supported Platforms:** Linux (Stable), Android (Active), Windows (Experimental). *Note: iOS/macOS are not currently supported.*
*   **Storage:** Local encrypted JSON / Android Keystore / Windows DPAPI
*   **Sync Protocol:** HTTP/WebSocket over LAN

## Installation
Stable releases are available via the [Releases](https://github.com/45474F52/SafeBox/releases) page.
*   **Linux:** Install via `.deb` or `.rpm` (`sudo dpkg -i safebox.deb`).
*   **Android:** Download `.apk` and enable installation from unknown sources.
*   **Windows:** Execute `.exe` installer (bypass SmartScreen if necessary).

## Security Guidelines
1.  **Entropy:** Ensure the master password contains at least 12 characters with mixed character sets.
2.  **Offline Storage:** Store BIP39 mnemonics and Shamir shards exclusively on physical media. Never digitize recovery keys.
3.  **Updates:** Maintain the latest version to benefit from cryptographic patches and autofill compatibility updates.

## License
[MIT License](LICENSE) — Free for personal and commercial use with attribution.

## 📜 Third - party component licenses
The project uses open libraries. The full texts of the licenses and copyright notices are available in the file [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).

## 🛡️ Security policy
[Security_Policy.md](SECURITY.md)

---
# 🇷🇺 Русский

## О приложении
SafeBox — это безопасный, автономный менеджер паролей, разработанный с упором на конфиденциальность и криптографическую защиту. Архитектура приложения исключает зависимость от облачных сервисов, сторонних серверов и интернет-соединения. Все данные хранятся локально, шифруются по отраслевым стандартам и синхронизируются напрямую между устройствами через локальную сеть (LAN).

## Ключевые возможности

###  Управление учетными данными
*   **Полный цикл (CRUD):** Создание, редактирование и организация паролей.
*   **Продвинутый поиск:** Фильтрация по логину, URL, тегам и показателям безопасности. Многопараметрическая сортировка.
*   **Аудит безопасности:** Встроенный анализатор надежности паролей, обнаружение дубликатов и комплексная оценка безопасности.
*   **Генераторы:** Криптографически стойкий генератор случайных паролей и настраиваемый генератор человекочитаемых паролей (passphrase).

### 🔄 Интеграция автозаполнения (Autofill)
SafeBox обеспечивает надежную экосистему для автоматического ввода паролей на различных платформах:
*   **ПК (Linux/Windows):**
    *   Используется специальное браузерное расширение (Manifest V3), взаимодействующее с мостом SafeBox через безопасный локальный HTTP-мост.
    *   Гарантирует, что пароли никогда не передаются через интернет; вся связь ограничена `localhost`.
    *   *Совместимость:* В данный момент оптимизировано и протестировано на **Opera**.
*   **Android (В разработке):**
    *   Интеграция нативного `android.service.autofill.AutofillService` для системного автозаполнения в мобильных приложениях и браузерах.
    *   Поддержка биометрической аутентификации и безопасного управления датасетами.
*   **Дистрибуция:**
    *   Публикация расширения в Chrome Web Store и Firefox Add-ons запланирована в ближайшем будущем.

## Архитектура безопасности

| Уровень | Спецификация реализации |
| :--- | :--- |
| **Шифрование**|AES-256-GCM для данных на диске; версионированный конверт с 12-байтным IV и AAD, привязанным к назначению файла и поколению vault'а (защита от подмены и отката).|
| **Вывод ключа**|Argon2id (64 МиБ, 3 итерации, параллелизм 4) с уникальной солью. Vault'ы на legacy PBKDF2-HMAC-SHA256 (300 000 итераций) прозрачно перешифровываются при первом успешном входе.|
| **Аутентификация**|Валидация мастер-ключа через HMAC-SHA256 с разделённым MAC-ключом (HKDF) и constant-time сравнением.|
| **Управление сессией**|Ключи только в оперативной памяти с полным teardown при выходе/блокировке (sync-сервер останавливается, токен бриджа инвалидируется). Автоблокировка при бездействии, сворачивании или блокировке ОС.|
| **Защита от брутфорса**|Прогрессивный backoff: блокировки 30 с / 5 мин / 30 мин / 2 ч по мере накопления неудачных попыток; действует на UI-логин и локальный API разблокировки.|
| **Защита приватности**|Защита от скриншотов и записи экрана на уровне ОС, политика нулевой телеметрии.|
| **Надёжность хранения**|Атомарная запись с автоматическим резервом предыдущей версии и восстановлением при повреждении.|

## P2P Синхронизация
* **Только** локальная сеть: Прямая связь между устройствами по HTTP. Без серверов-ретрансляторов и интернета.
* **Сопряжение**: Обмен QR-кодами или UDP-обнаружение, взаимное подтверждение на обоих устройствах и сравнение SAS-кода для выявления MITM-атак.
* **Безопасность** транспорта: Эфемерный обмен ключами ECDH (P-256); данные шифруются AES-256-GCM на сессионном ключе с AAD, привязанным к токену сессии и роуту.
* **Сессии**: Короткоживущие bearer-токены (TTL 5 минут); неавторизованные запросы отклоняются, спам handshake ограничивается cooldown'ом.
* **Разрешение** конфликтов: Last-write-wins слияние с распространением удалений (tombstone); зашифрованная история версий с откатом по элементу.
* **Лимитирование**: Автоматический механизм временной блокировки для предотвращения злоупотреблений сетью.

## Резервное копирование, Восстановление и Наследие

### Криптографическое восстановление
*   **Мнемоника BIP39:** Генерация фразы из 12 слов для восстановления мастер-ключа.
*   **Схема разделения секрета Шамира (SSS):**
    *   Настраиваемая пороговая схема (M-of-N) для распределения фрагментов ключа.
    *   *Конфигурация по умолчанию:* Порог **3 из 5** (для восстановления ключа требуется 3 фрагмента из 5 сгенерированных).
    *   *Одноразовое использование:* Фразы восстановления криптографически аннулируются после успешного восстановления для предотвращения атак повторного использования.

### Digital Legacy (Аварийный доступ)
*   Настраиваемый порог неактивности (от 7 до 90 дней).
*   Назначение доверенных лиц для процедур экстренного доступа.
*   Автоматическая активация режима наследования при превышении порога, позволяющая наследникам восстановить доступ через фрагменты SSS без раскрытия исходного мастер-пароля.

## Технический стек
*   **Фреймворк:** Flutter (Dart)
*   **Поддерживаемые платформы:** Linux (Стабильная), Android (Активная), Windows (Экспериментальная). *Примечание: iOS и macOS в данный момент не поддерживаются.*
*   **Хранилище:** Локальные зашифрованные JSON / Android Keystore / Windows DPAPI
*   **Протокол синхронизации:** HTTP/WebSocket через LAN

## Установка
Стабильные релизы доступны на странице [Releases](https://github.com/45474F52/SafeBoxApp/releases).
*   **Linux:** Установка через `.deb` или `.rpm` (`sudo dpkg -i safebox.deb`).
*   **Android:** Скачайте `.apk` и разрешите установку из неизвестных источников.
*   **Windows:** Запустите установщик `.exe` (обойдите SmartScreen при необходимости).

## Рекомендации по безопасности
1.  **Энтропия:** Убедитесь, что мастер-пароль содержит не менее 12 символов со смешанными наборами символов (буквы, цифры, знаки).
2.  **Оффлайн-хранение:** Храните мнемонику BIP39 и фрагменты Шамира исключительно на физических носителях. Никогда не оцифровывайте ключи восстановления.
3.  **Обновления:** Поддерживайте актуальную версию для получения криптографических патчей и обновлений совместимости автозаполнения.

## Лицензия
[MIT License](LICENSE) — Свободное использование для личных и коммерческих целей при условии указания авторства.

## 📜 Лицензии сторонних компонентов
Проект использует открытые библиотеки. Полные тексты лицензий и уведомления об авторских правах доступны в файле [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).

## 🛡️ Политика безопасности
[Security_Policy.md](SECURITY.md)