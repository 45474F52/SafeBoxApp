import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/crypto/vault_metadata.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/crypto/brute_force_protector.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/brute_force_state.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

typedef _KdfArgs = ({Uint8List password, Uint8List salt, int iterations});

Uint8List _kdfWorker(_KdfArgs args) {
  final pbkdf2 = PBKDF2(
    HMAC(sha256),
    args.iterations,
    salt: args.salt,
    keyLength: 32,
  );
  final key = pbkdf2.convert(args.password).bytes;
  args.password.fillRange(0, args.password.length, 0);
  return key;
}

final class MasterKeyServiceImpl implements MasterKeyService {
  MasterKeyServiceImpl({
    required Directory appSupportDir,
    required RecoveryCrypto recoveryCrypto,
    required VaultCipher vaultCipher,
    required BruteForceProtector bruteForce,
    required AuditLogRepository audit,
  }) : _appSupportDir = appSupportDir,
       _recoveryCrypto = recoveryCrypto,
       _vaultCipher = vaultCipher,
       _bruteForce = bruteForce,
       _audit = audit;

  static const int _kdfIterations = 300_000;
  static const String _kdfName = 'pbkdf2-sha256';

  final Directory _appSupportDir;
  final RecoveryCrypto _recoveryCrypto;
  final VaultCipher _vaultCipher;
  final BruteForceProtector _bruteForce;
  final AuditLogRepository _audit;

  VaultMetadata? _cachedMetadata;
  VaultMetadata? _pendingMetadata;
  bool _metadataRecoveryChecked = false;

  Future<File> get _metaFile async {
    final dir = _appSupportDir;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}${Platform.pathSeparator}vault_meta.json');
  }

  @override
  Future<bool> hasMasterPassword() async {
    await _recoverMetadataOnce();
    final meta = await _metaFile;
    if (await meta.exists()) return true;
    if (await File('${meta.path}.bak').exists()) return true;
    return File('${meta.path}.new').exists();
  }

  @override
  Future<Sensitive<String>> createMasterPassword(String password) async {
    await _checkCanAttemptWithAudit();
    if (await hasMasterPassword()) {
      throw const AuthException('vault already exists');
    }

    await _purgeStaleVaultFiles();

    // 1. Генерируем мнемонику → VaultKey
    final mnemonic = await _recoveryCrypto.generateMnemonic();
    final vaultKey = await _recoveryCrypto.deriveKeyFromMnemonic(mnemonic);

    // 2. Derive password key
    final salt = _randomBytes(32);
    final passwordKeyBytes = await _deriveIsolated(
      password,
      salt,
      _kdfIterations,
    );
    final passwordKey = VaultKey(passwordKeyBytes);

    // 3. Шифруем VaultKey паролем
    final keyBase64 = base64Encode(vaultKey.bytes);
    final encryptedVaultKey = await _vaultCipher.encrypt(
      keyBase64,
      key: passwordKey,
      purpose: CryptoPurpose.vaultMasterKey,
    );
    passwordKey.zeroize();

    // 4. Шифруем мнемонику VaultKey'ом
    final encryptedMnemonic = await _vaultCipher.encrypt(
      mnemonic.value,
      key: vaultKey,
      purpose: CryptoPurpose.vaultMnemonic,
    );

    // 5. Verifier
    final verifier = _computeVerifier(vaultKey.bytes);

    // 6. Сохраняем
    final metadata = VaultMetadata(
      version: 1,
      kdf: _kdfName,
      iterations: _kdfIterations,
      salt: salt,
      verifier: verifier,
      encryptedVaultKey: encryptedVaultKey,
      encryptedMnemonic: encryptedMnemonic,
    );

    await _atomicWrite(await _metaFile, jsonEncode(metadata.toJson()));
    await _bruteForce.recordSuccess();
    await _audit.log(AuditEventType.masterPasswordCreated);
    vaultKey.zeroize();
    return mnemonic;
  }

  Future<void> _purgeStaleVaultFiles() async {
    final dir = _appSupportDir;
    if (!await dir.exists()) return;
    final currentValid = await _isValidMetadata(await _metaFile);
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      final recoverable = name.endsWith('.bak') || name.endsWith('.new');
      if (recoverable && !currentValid) continue;
      if (name.startsWith('vault-') || recoverable || name.endsWith('.tmp')) {
        try {
          await entity.delete();
        } catch (_) {}
      }
    }
  }

  @override
  Future<VaultKey> unlockWithPassword(String password) async {
    if (!await hasMasterPassword()) {
      throw const AuthException('no vault');
    }

    await _checkCanAttemptWithAudit();

    final meta = await _requireMetadata();
    final passwordKeyBytes = await _deriveIsolated(
      password,
      meta.salt,
      meta.iterations,
    );
    final passwordKey = VaultKey(passwordKeyBytes);

    final String keyBase64;
    try {
      keyBase64 = await _vaultCipher.decrypt(
        meta.encryptedVaultKey,
        key: passwordKey,
        purpose: CryptoPurpose.vaultMasterKey,
      );
    } catch (_) {
      passwordKey.zeroize();
      throw await _recordPasswordFailure();
    }
    passwordKey.zeroize();

    final vaultKeyBytes = base64Decode(keyBase64);
    final computed = _computeVerifier(vaultKeyBytes);
    if (!_constantTimeEqual(computed, meta.verifier)) {
      vaultKeyBytes.fillRange(0, vaultKeyBytes.length, 0);
      computed.fillRange(0, computed.length, 0);
      throw await _recordPasswordFailure();
    }
    computed.fillRange(0, computed.length, 0);

    await _bruteForce.recordSuccess();
    await _audit.log(AuditEventType.unlockSuccess);

    final key = VaultKey(vaultKeyBytes);
    vaultKeyBytes.fillRange(0, vaultKeyBytes.length, 0);
    return key;
  }

  @override
  Future<Duration?> passwordLockoutRemaining() =>
      _bruteForce.lockoutRemaining();

  @override
  Future<AuthException> recordExternalUnlockFailure() async =>
      _wrongPassword(await _bruteForce.recordFailure());

  @override
  Future<void> recordExternalUnlockSuccess() => _bruteForce.recordSuccess();

  @override
  Future<Sensitive<String>> getMnemonic(VaultKey key) async {
    final meta = await _requireMetadata();
    final mnemonicString = await _vaultCipher.decrypt(
      meta.encryptedMnemonic,
      key: key,
      purpose: CryptoPurpose.vaultMnemonic,
    );
    return Sensitive(mnemonicString);
  }

  @override
  Future<VaultKey> changeMasterPassword({
    required String current,
    required String next,
  }) async {
    final meta = await _requireMetadata();

    if (current.isEmpty) throw const AuthException('empty password');
    if (next.length < 8) throw const AuthException('weak password');
    if (current == next) throw const AuthException('password unchanged');

    await _checkCanAttemptWithAudit();

    // Расшифровываем VaultKey старым паролем
    final currentKeyBytes = await _deriveIsolated(
      current,
      meta.salt,
      meta.iterations,
    );
    final currentKey = VaultKey(currentKeyBytes);

    String keyBase64;
    try {
      keyBase64 = await _vaultCipher.decrypt(
        meta.encryptedVaultKey,
        key: currentKey,
        purpose: CryptoPurpose.vaultMasterKey,
      );
    } catch (_) {
      currentKey.zeroize();
      throw await _recordPasswordFailure();
    }
    currentKey.zeroize();

    final vaultKeyBytes = base64Decode(keyBase64);

    // Проверяем verifier
    final computed = _computeVerifier(vaultKeyBytes);
    if (!_constantTimeEqual(computed, meta.verifier)) {
      vaultKeyBytes.fillRange(0, vaultKeyBytes.length, 0);
      computed.fillRange(0, computed.length, 0);
      throw await _recordPasswordFailure();
    }
    computed.fillRange(0, computed.length, 0);
    await _bruteForce.recordSuccess();

    // Шифруем тот же ключ новым паролем
    final salt = _randomBytes(32);
    final newKeyBytes = await _deriveIsolated(next, salt, _kdfIterations);
    final newKey = VaultKey(newKeyBytes);

    final newEncryptedVaultKey = await _vaultCipher.encrypt(
      keyBase64,
      key: newKey,
      purpose: CryptoPurpose.vaultMasterKey,
    );
    newKey.zeroize();

    // Стаджим
    final pending = VaultMetadata(
      version: meta.version,
      kdf: _kdfName,
      iterations: _kdfIterations,
      salt: salt,
      verifier: meta.verifier,
      encryptedVaultKey: newEncryptedVaultKey,
      encryptedMnemonic: meta.encryptedMnemonic,
    );

    final staged = File('${(await _metaFile).path}.new');
    try {
      await staged.writeAsString(jsonEncode(pending.toJson()), flush: true);
    } on FileSystemException {
      vaultKeyBytes.fillRange(0, vaultKeyBytes.length, 0);
      throw const StorageException('master key staging failed');
    }

    _pendingMetadata = pending;
    final resultKey = VaultKey(vaultKeyBytes);
    vaultKeyBytes.fillRange(0, vaultKeyBytes.length, 0);

    return resultKey;
  }

  @override
  Future<void> resetMasterPasswordWithRotation({
    required VaultKey verifiedKey,
    required VaultKey newKey,
    required String newPassword,
    required String encryptedMnemonic,
  }) async {
    final verified = await verifyKey(verifiedKey);
    if (!verified) throw const AuthException('unverified recovery key');
    if (newPassword.length < 8) throw const AuthException('weak password');

    final salt = _randomBytes(32);
    final passwordKeyBytes = await _deriveIsolated(
      newPassword,
      salt,
      _kdfIterations,
    );
    final passwordKey = VaultKey(passwordKeyBytes);

    final keyBase64 = base64Encode(newKey.bytes);
    final newEncryptedVaultKey = await _vaultCipher.encrypt(
      keyBase64,
      key: passwordKey,
      purpose: CryptoPurpose.vaultMasterKey,
    );
    passwordKey.zeroize();

    final pending = VaultMetadata(
      version: 1,
      kdf: _kdfName,
      iterations: _kdfIterations,
      salt: salt,
      verifier: _computeVerifier(newKey.bytes),
      encryptedVaultKey: newEncryptedVaultKey,
      encryptedMnemonic: encryptedMnemonic,
    );

    final staged = File('${(await _metaFile).path}.new');
    try {
      await staged.writeAsString(jsonEncode(pending.toJson()), flush: true);
    } on FileSystemException {
      throw const StorageException('master key rotation staging failed');
    }

    _pendingMetadata = pending;
  }

  @override
  Future<void> commitPasswordChange() async {
    final pending = _pendingMetadata;
    if (pending == null) throw const AuthException('no staged master key');

    final meta = await _metaFile;
    final staged = File('${meta.path}.new');
    final bak = File('${meta.path}.bak');
    final journal = await _journalFile;

    try {
      if (!await staged.exists()) {
        throw const StorageException('staged master key missing');
      }
      await _writeJournal(journal, 'rename_bak');
      if (await bak.exists()) await bak.delete();
      if (await meta.exists()) await meta.rename(bak.path);
      await _writeJournal(journal, 'promote_new');
      await staged.rename(meta.path);
    } on FileSystemException {
      _metadataRecoveryChecked = false;
      try {
        if (!await meta.exists() && await bak.exists()) {
          await bak.rename(meta.path);
        }
      } catch (_) {}
      throw const StorageException('master key commit failed');
    }

    await _deleteQuiet(bak);
    await _deleteQuiet(journal);

    _cachedMetadata = pending;
    _pendingMetadata = null;
  }

  @override
  Future<void> discardPasswordChange() async {
    _pendingMetadata = null;
    final meta = await _metaFile;
    for (final file in [File('${meta.path}.new'), File('${meta.path}.tmp')]) {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }

  @override
  Future<bool> verifyKey(VaultKey key) async {
    final meta = await _requireMetadata();
    final computed = _computeVerifier(key.bytes);
    final matches = _constantTimeEqual(computed, meta.verifier);
    computed.fillRange(0, computed.length, 0);
    return matches;
  }

  @override
  void lock() {
    _cachedMetadata = null;
    _pendingMetadata = null;
    _metadataRecoveryChecked = false;
  }

  // --- Internals ---

  Future<File> get _journalFile async {
    final meta = await _metaFile;
    return File(
      '${meta.parent.path}${Platform.pathSeparator}vault_meta.journal',
    );
  }

  /// Startup-recovery: лениво при первом hasMasterPassword() (auth-gate).
  /// Решение принимается по состоянию файлов; journal.step — для лога.
  Future<void> _recoverMetadataOnce() async {
    if (_metadataRecoveryChecked) return;
    _metadataRecoveryChecked = true;

    final meta = await _metaFile;
    final bak = File('${meta.path}.bak');
    final staged = File('${meta.path}.new');
    final journal = await _journalFile;
    final step = await _journalStep(journal);

    if (await _isValidMetadata(meta)) {
      // current цел: брошенный staging / прерванный commit → откат к current
      // (старый пароль гарантированно рабочий).
      if (step != null || await staged.exists()) {
        AppLogger.warning(
          'MasterKey: rolled back to current (journal: ${step ?? '-'})',
        );
        await _deleteQuiet(staged);
        await _deleteQuiet(journal);
      }
      return;
    }

    // current отсутствует/битый: сначала завершаем commit из .new...
    if (await _isValidMetadata(staged)) {
      try {
        await staged.rename(meta.path);
        _cachedMetadata = null;
        await _deleteQuiet(journal);
        AppLogger.warning(
          'MasterKey: commit completed from .new (journal: ${step ?? '-'})',
        );
      } on FileSystemException {
        AppLogger.error('MasterKey: promote .new failed');
      }
      return;
    }

    // ...иначе restore из .bak: copy через tmp, .bak НЕ трогаем.
    if (await _isValidMetadata(bak)) {
      try {
        await _atomicWrite(meta, await bak.readAsString());
        _cachedMetadata = null;
        await _deleteQuiet(journal);
        AppLogger.warning(
          'MasterKey: metadata restored from .bak (journal: ${step ?? '-'})',
        );
      } on FileSystemException {
        AppLogger.error('MasterKey: restore from .bak failed');
      }
      return;
    }

    if (step != null ||
        await meta.exists() ||
        await bak.exists() ||
        await staged.exists()) {
      // Все копии невалидны: артефакты сохраняем, новый vault не создаём.
      AppLogger.error('MasterKey: metadata unrecoverable, artifacts preserved');
    }
  }

  /// Структурная валидность (JSON → VaultMetadata). Крипто-verifier — на unlock.
  Future<bool> _isValidMetadata(File file) async {
    try {
      if (!await file.exists()) return false;
      VaultMetadata.fromJson(
        jsonDecode(await file.readAsString()) as Map<String, dynamic>,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> _journalStep(File journal) async {
    try {
      if (!await journal.exists()) return null;
      final map =
          jsonDecode(await journal.readAsString()) as Map<String, dynamic>;
      return (map['step'] as String?) ?? 'unknown';
    } catch (_) {
      return 'unknown'; // журнал есть, но нечитаем
    }
  }

  Future<void> _writeJournal(File journal, String step) async {
    await _atomicWrite(
      journal,
      jsonEncode({
        'step': step,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  Future<void> _deleteQuiet(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }

  Future<VaultMetadata> _requireMetadata() async {
    if (!await hasMasterPassword()) throw const AuthException('no vault');
    final cached = _cachedMetadata;
    if (cached != null) return cached;

    final VaultMetadata meta;
    try {
      final content = await (await _metaFile).readAsString();
      meta = VaultMetadata.fromJson(
        jsonDecode(content) as Map<String, dynamic>,
      );
    } on FileSystemException {
      throw const StorageException('vault metadata read failed');
    } on FormatException {
      throw VaultException('vault metadata corrupt');
    } on TypeError {
      throw VaultException('vault metadata corrupt');
    }

    _cachedMetadata = meta;
    return meta;
  }

  Future<Uint8List> _deriveIsolated(
    String password,
    Uint8List salt,
    int iterations,
  ) async {
    final passBytes = Uint8List.fromList(utf8.encode(password));
    try {
      return await Isolate.run(
        () => _kdfWorker((
          password: passBytes,
          salt: salt,
          iterations: iterations,
        )),
      );
    } finally {
      passBytes.fillRange(0, passBytes.length, 0);
    }
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = random.nextInt(256);
    }
    return out;
  }

  Uint8List _computeVerifier(Uint8List keyBytes) {
    final mac = HMAC(sha256).sign(keyBytes, utf8.encode('verify:v1'));
    return mac.bytes;
  }

  AuthException _wrongPassword(BruteForceState state) {
    final until = state.lockoutUntil;
    final now = DateTime.now().toUtc();
    if (until != null && now.isBefore(until)) {
      return AuthException(
        AuthErrorCode.wrongPassword,
        retryAfter: until.difference(now),
        remainingAttempts: 0,
      );
    }
    final left = BruteForceProtector.freeAttempts - state.failedAttempts;
    return AuthException(
      AuthErrorCode.wrongPassword,
      remainingAttempts: left < 0 ? 0 : left,
    );
  }

  bool _constantTimeEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    int result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }
    return result == 0;
  }

  Future<void> _atomicWrite(File file, String data) async {
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(data, flush: true);
    await tmp.rename(file.path);
  }

  Future<AuthException> _recordPasswordFailure() async {
    final state = await _bruteForce.recordFailure();

    await _audit.log(AuditEventType.unlockFailure);

    if (state.lockoutUntil != null) {
      await _audit.log(AuditEventType.lockoutTriggered);
    }

    return _wrongPassword(state);
  }

  Future<void> _checkCanAttemptWithAudit() async {
    try {
      await _bruteForce.checkCanAttempt();
    } catch (_) {
      await _audit.log(AuditEventType.lockoutTriggered);
      rethrow;
    }
  }
}
