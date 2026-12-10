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

  Future<File> get _metaFile async {
    final dir = _appSupportDir;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}${Platform.pathSeparator}vault_meta.json');
  }

  @override
  Future<bool> hasMasterPassword() async {
    return await (await _metaFile).exists();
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
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (name.startsWith('vault-') ||
          name.endsWith('.bak') ||
          name.endsWith('.new') ||
          name.endsWith('.tmp')) {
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

    try {
      if (!await staged.exists()) {
        throw const StorageException('staged master key missing');
      }
      if (await bak.exists()) await bak.delete();
      if (await meta.exists()) await meta.rename(bak.path);
      await staged.rename(meta.path);
    } on FileSystemException {
      try {
        if (!await meta.exists() && await bak.exists()) {
          await bak.rename(meta.path);
        }
      } catch (_) {}
      throw const StorageException('master key commit failed');
    }

    try {
      if (await bak.exists()) await bak.delete();
    } catch (_) {}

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
  }

  // --- Internals ---

  Future<VaultMetadata> _requireMetadata() async {
    if (!await hasMasterPassword()) throw const AuthException('no vault');
    final cached = _cachedMetadata;
    if (cached != null) return cached;
    final content = await (await _metaFile).readAsString();
    final meta = VaultMetadata.fromJson(
      jsonDecode(content) as Map<String, dynamic>,
    );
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
