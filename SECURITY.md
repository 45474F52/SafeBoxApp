# SECURITY.md

<p align="center">
  <a href="#-security-policy--english">🇺🇸 English</a> | <a href="#-политика-безопасности--русский">🇷🇺 Русский</a>
</p>

---

# 🔐 Security Policy — English

## 1. Scope
This document defines the security architecture, threat model, vulnerability reporting process, and user security guidelines for **SafeBox** — an offline-first, P2P-synchronized password manager.

**Applies to:**
- SafeBox application (Linux, Windows, Android)
- Browser extension for autofill (Manifest V3)
- Local HTTP bridge (`safebox_bridge`)
- P2P synchronization protocol over LAN

**Out of scope:**
- Third-party dependencies (reported to maintainers directly)
- User environment security (OS compromise, malware, physical access)
- Social engineering attacks targeting end users

---

## 2. Security Architecture

### 2.1 Cryptographic Specifications
| Component | Algorithm / Standard | Parameters |
|-----------|---------------------|------------|
| Data encryption | AES-256-GCM | 256-bit key, 12-byte IV per record, authenticated encryption |
| Key derivation | PBKDF2-HMAC-SHA256 | 300,000 iterations, unique cryptographic salt per user |
| Password validation | HMAC-SHA256 | Master key verification without exposure |
| Transit encryption | Hybrid (AES-256-GCM + ephemeral key exchange) | QR-based pairing or manual IP discovery |
| Secure storage | Platform-native: Android Keystore / Windows DPAPI / Linux keyring | Hardware-backed where available |

### 2.2 Key Management
- **Master Key**: Derived from user master password via PBKDF2; never stored on disk.
- **Session Keys**: Volatile in-memory storage; cleared on app termination, OS lock, or inactivity timeout.
- **Recovery**: BIP39 mnemonic (12 words) or Shamir Secret Sharing (configurable M-of-N, default 3-of-5).

### 2.3 Attack Surface Mitigation
| Vector | Mitigation |
|--------|------------|
| Brute-force on master password | Progressive delay + hard lockout after 5 failed attempts |
| Memory scraping | Sensitive keys zeroed after use; no swap/file caching |
| Screen capture / recording | OS-level `FLAG_SECURE` (Android)|
| Local network eavesdropping | End-to-end encryption; no plaintext transmission |
| Extension privilege escalation | Manifest V3 isolation; localhost-only bridge communication |

---

## 3. Vulnerability Reporting

### 3.1 Responsible Disclosure
I encourage security researchers to report vulnerabilities responsibly. Please follow this process:

1. **Do not** disclose publicly before coordinated fix release.
2. Send details to: **egor.dev1312@gmail.com** or via [GitHub Security Advisories](https://github.com/45474F52/SafeBoxApp/security/advisories).
3. Include:
   - Vulnerability type and affected component
   - Steps to reproduce (minimal, isolated)
   - Potential impact assessment
   - Suggested mitigation (optional)

### 3.2 Response Timeline
| Severity | Acknowledgement | Fix Target |
|----------|----------------|------------|
| Critical (RCE, key extraction) | ≤ 24 hours | ≤ 7 days |
| High (auth bypass, data leak) | ≤ 48 hours | ≤ 14 days |
| Medium (logic flaw, DoS) | ≤ 5 days | Next release |
| Low (UI/UX, minor info leak) | ≤ 10 days | Backlog |

### 3.3 Recognition
Contributors who report valid, previously undisclosed vulnerabilities may be acknowledged in release notes (with consent).

---

## 4. User Security Guidelines

### 4.1 Mandatory Practices
✅ Use a high-entropy master password (≥12 characters, mixed character sets).  
✅ Store BIP39 mnemonic on **physical, offline media only**.  
✅ Enable biometric authentication where supported.  
✅ Configure Digital Legacy parameters during initial setup.  
✅ Keep application updated to receive security patches.

### 4.2 Prohibited Actions
🚫 Never transmit master credentials, recovery phrases, or key shards via email, messaging apps, or cloud storage.  
🚫 Do not disable inactivity lock, screenshot protection, or integrity checks.  
🚫 Avoid running SafeBox on rooted/jailbroken devices or compromised OS environments.  
🚫 Do not modify application binaries or inject code into the autofill bridge.

### 4.3 Incident Response (User Side)
If you suspect compromise:
1. Immediately change your master password (if still accessible).
2. Revoke all active sessions via app settings.
3. Regenerate BIP39 mnemonic or Shamir shards.
4. Reinstall application from official source.
5. Audit synchronized devices for unauthorized access.

---

## 5. Data Handling Policy

| Data Type | Storage Location | Encryption | Retention |
|-----------|-----------------|------------|-----------|
| Passwords | Local encrypted JSON | AES-256-GCM | Until user deletion |
| Master key derivative | Volatile RAM only | N/A (never persisted) | Session lifetime |
| Biometric template | Platform secure enclave | Hardware-bound | OS-managed |
| Sync metadata | Local cache | AES-256-GCM | Until sync completion |
| Telemetry / analytics | **None collected** | N/A | N/A |

**Zero-knowledge guarantee**: SafeBox developer cannot access, recover, or decrypt user data under any circumstances.

---

## 6. Legal & Compliance

- This policy supplements the [MIT License](LICENSE).
- SafeBox is provided "AS IS" without warranty; users assume responsibility for secure deployment.
- Jurisdiction: Applicable local data protection laws (GDPR, CCPA, etc.) govern user data; SafeBox processes no personal data externally.

---

# 🔐 Политика безопасности — Русский

## 1. Область применения
Настоящий документ определяет архитектуру безопасности, модель угроз, процесс сообщения об уязвимостях и рекомендации для пользователей приложения **SafeBox** — автономного менеджера паролей с P2P-синхронизацией.

**Применяется к:**
- Приложению SafeBox (Linux, Windows, Android)
- Браузерному расширению для автозаполнения (Manifest V3)
- Локальному HTTP-мосту (`safebox_bridge`)
- Протоколу P2P-синхронизации через локальную сеть

**Не применяется к:**
- Сторонним зависимостям (сообщайте напрямую разработчикам)
- Безопасности пользовательской среды (компрометация ОС, вредоносное ПО, физический доступ)
- Атакам социальной инженерии, направленным на конечных пользователей

---

## 2. Архитектура безопасности

### 2.1 Криптографические спецификации
| Компонент | Алгоритм / Стандарт | Параметры |
|-----------|---------------------|-----------|
| Шифрование данных | AES-256-GCM | Ключ 256 бит, уникальный 12-байтный IV на запись, аутентифицированное шифрование |
| Вывод ключа | PBKDF2-HMAC-SHA256 | 300 000 итераций, уникальная криптографическая соль на пользователя |
| Валидация пароля | HMAC-SHA256 | Проверка мастер-ключа без его раскрытия |
| Шифрование при передаче | Гибридное (AES-256-GCM + эфемерный обмен ключами) | Сопряжение через QR-код или ручной ввод IP |
| Безопасное хранение | Нативные механизмы платформы: Android Keystore / Windows DPAPI / Linux keyring | Аппаратная защита при наличии |

### 2.2 Управление ключами
- **Мастер-ключ**: Выводится из мастер-пароля пользователя через PBKDF2; никогда не сохраняется на диске.
- **Сессионные ключи**: Хранение только в оперативной памяти; очистка при завершении приложения, блокировке ОС или таймауте бездействия.
- **Восстановление**: Мнемоника BIP39 (12 слов) или схема разделения секрета Шамира (настраиваемая M-из-N, по умолчанию 3-из-5).

### 2.3 Защита от векторов атак
| Вектор | Мера защиты |
|--------|-------------|
| Брутфорс мастер-пароля | Прогрессивная задержка + жёсткая блокировка после 5 неудачных попыток |
| Чтение памяти | Обнуление чувствительных ключей после использования; отсутствие в swap/файлах |
| Скриншоты / запись экрана | Защита на уровне ОС: `FLAG_SECURE` (Android) |
| Прослушивание локальной сети | Сквозное шифрование; передача данных только в зашифрованном виде |
| Эскалация привилегий расширения | Изоляция Manifest V3; связь с мостом только через localhost |

---

## 3. Сообщение об уязвимостях

### 3.1 Ответственное раскрытие
Я приветствую сообщения от исследователей безопасности. Пожалуйста, следуйте этому процессу:

1. **Не публикуйте** информацию об уязвимости до согласованного выпуска исправления.
2. Отправьте детали на: **egor.dev1312@gmail.com** или через [GitHub Security Advisories](https://github.com/45474F52/SafeBoxApp/security/advisories).
3. Укажите:
   - Тип уязвимости и затронутый компонент
   - Шаги для воспроизведения (минимальные, изолированные)
   - Оценка потенциального воздействия
   - Предложения по устранению (опционально)

### 3.2 Сроки реагирования
| Критичность | Подтверждение | Цель исправления |
|-------------|---------------|------------------|
| Критическая (удалённое выполнение кода, извлечение ключей) | ≤ 24 часов | ≤ 7 дней |
| Высокая (обход аутентификации, утечка данных) | ≤ 48 часов | ≤ 14 дней |
| Средняя (логическая ошибка, отказ в обслуживании) | ≤ 5 дней | Следующий релиз |
| Низкая (интерфейс, незначительная утечка метаданных) | ≤ 10 дней | Бэклог |

### 3.3 Признание заслуг
Авторы сообщений о действительных, ранее неизвестных уязвимостях могут быть упомянуты в примечаниях к релизу (с их согласия).

---

## 4. Рекомендации по безопасности для пользователей

### 4.1 Обязательные практики
✅ Используйте мастер-пароль высокой энтропии (≥12 символов, смешанный набор символов).  
✅ Храните мнемонику BIP39 **только на физических, офлайн-носителях**.  
✅ Включите биометрическую аутентификацию при поддержке платформой.  
✅ Настройте параметры аварийного доступа (Digital Legacy) при первоначальной настройке.  
✅ Поддерживайте приложение в актуальном состоянии для получения исправлений безопасности.

### 4.2 Запрещённые действия
🚫 Никогда не передавайте учётные данные, фразы восстановления или фрагменты ключей через электронную почту, мессенджеры или облачные хранилища.  
🚫 Не отключайте блокировку по таймауту, защиту от скриншотов.  
🚫 Избегайте использования SafeBox на рутированных / взломанных устройствах или в скомпрометированных ОС.  
🚫 Не модифицируйте исполняемые файлы приложения и не внедряйте код в мост автозаполнения.

### 4.3 Реагирование на инциденты (со стороны пользователя)
При подозрении на компрометацию:
1. Немедленно смените мастер-пароль (если доступ ещё возможен).
2. Отозовите все активные сессии через настройки приложения.
3. Сгенерируйте новую мнемонику BIP39 или фрагменты Шамира.
4. Переустановите приложение из официального источника.
5. Проведите аудит синхронизированных устройств на предмет несанкционированного доступа.

---

## 5. Политика обработки данных

| Тип данных | Место хранения | Шифрование | Срок хранения |
|------------|----------------|------------|---------------|
| Пароли | Локальные зашифрованные JSON | AES-256-GCM | До удаления пользователем |
| Производная мастер-ключа | Только оперативная память | Н/Д (никогда не сохраняется) | Длительность сессии |
| Биометрический шаблон | Защищённый ансамбль платформы | Привязка к аппаратному обеспечению | Управляется ОС |
| Метаданные синхронизации | Локальный кэш | AES-256-GCM | До завершения синхронизации |
| Телеметрия / аналитика | **Не собирается** | Н/Д | Н/Д |

**Гарантия нулевого разглашения**: Разработчик SafeBox не имеет технической возможности получить доступ, восстановить или расшифровать данные пользователей ни при каких обстоятельствах.

---

## 6. Правовые положения и соответствие

- Данная политика дополняет [лицензию MIT](LICENSE).
- SafeBox предоставляется «КАК ЕСТЬ» без гарантий; пользователь несёт ответственность за безопасное развёртывание.
- Юрисдикция: применимые локальные законы о защите данных (GDPR, CCPA и др.) регулируют пользовательские данные; SafeBox не обрабатывает персональные данные внешним образом.

---

> **Последнее обновление**: Май 2026  
> **Контакты для вопросов безопасности**:  
>- [Email](egor.dev1312@gmail.com)  
>- [GitHub Security Advisories](https://github.com/45474F52/SafeBox/security/advisories)  
ㅤ