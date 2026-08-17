import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hashlib/hashlib.dart' as hl;
import 'package:pointycastle/export.dart';
import 'package:safebox/core/crypto/vault_generation.dart';

abstract final class SecureKeyManager {
  static const _wrappedKeyKey = 'sb_wrapped_master_key';
  static const _saltKey = 'sb_kdf_salt';
  static const _validationKey = 'sb_validation_signature';
  static const _kdfParamsKey = 'sb_kdf_params';
  static const _mnemonicKey = 'sb_mnemonic_backup';
  static const _mnemonicUsedKey = 'sb_mnemonic_used';
  static const _mnemonicKdfKey = 'sb_mnemonic_kdf_params';
  static const _biometricKey = 'sb_biometric_master_key';

  static const _validationMessage = 'safebox-key-validation';

  static const _storage = FlutterSecureStorage();

  // Хранилище с биометрической защитой — как было раньше
  // (AndroidOptions.biometric(enforceBiometrics: true) и т.п.).
  static const _biometricStorage = FlutterSecureStorage(
    aOptions: AndroidOptions.biometric(
      enforceBiometrics: true,
      resetOnError: true,
      migrateOnAlgorithmChange: true,
    ),
    iOptions: IOSOptions(
      accessControlFlags: [
        AccessControlFlag.biometryCurrentSet,
        AccessControlFlag.userPresence,
      ],
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static encrypt.Key? _currentKey;

  static const _legacyIterations = 300000;

  // ============================================================
  // KDF: версионированные параметры + Argon2id для новых установок
  // ============================================================

  static Map<String, dynamic> get _modernParams => {
    'algo': 'argon2id',
    'iterations': 3,
    'memory': 65536, // KiB
    'parallelism': 4,
  };

  static Future<Map<String, dynamic>> _readKdfParams() async {
    final raw = await _storage.read(key: _kdfParamsKey);

    if (raw == null) {
      // Старая установка: параметров нет, значит legacy PBKDF2.
      return {'algo': 'pbkdf2', 'iterations': _legacyIterations};
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Uint8List _deriveKey(
    String password,
    Uint8List salt,
    Map<String, dynamic> params,
  ) {
    if (params['algo'] == 'argon2id') {
      final digest = hl.Argon2(
        parallelism: params['parallelism'] as int,
        memorySizeKB: params['memory'] as int,
        iterations: params['iterations'] as int,
        hashLength: 32,
        salt: salt,
      ).convert(utf8.encode(password));

      return Uint8List.fromList(digest.bytes);
    }

    // Legacy PBKDF2-SHA256
    final deriv = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));

    deriv.init(Pbkdf2Parameters(salt, params['iterations'] as int, 32));

    return deriv.process(Uint8List.fromList(utf8.encode(password)));
  }

  static Uint8List _generateSalt() {
    final random = Random.secure();

    return Uint8List.fromList(List.generate(16, (_) => random.nextInt(256)));
  }

  // ============================================================
  // Разделение ключей: HMAC-валидация идёт через HKDF-подключ
  // ============================================================

  static Uint8List _hkdf(Uint8List ikm, String info) {
    final hkdf = HKDFKeyDerivator(SHA256Digest());

    hkdf.init(HkdfParameters(ikm, 32, null, utf8.encode(info)));

    return hkdf.process(Uint8List(0));
  }

  static Uint8List _macKey(encrypt.Key master) {
    return _hkdf(master.bytes, 'safebox-mac-v1');
  }

  static String _hmacBase64(Uint8List key, String message) {
    final hmac = Hmac(sha256, key);

    return base64Encode(hmac.convert(utf8.encode(message)).bytes);
  }

  // ============================================================
  // Память
  // ============================================================

  static encrypt.Key? getCurrentKey() => _currentKey;

  static Future<void> saveKeyToMemory(encrypt.Key key) async {
    _currentKey = key;
  }

  static void clearCurrentKey() {
    _currentKey = null;
  }

  // ============================================================
  // Setup / login
  // ============================================================

  static Future<bool> hasMasterPassword() async {
    return await _storage.read(key: _wrappedKeyKey) != null;
  }

  static Future<void> setupMasterPassword(String password) async {
    final masterKey = encrypt.Key.fromSecureRandom(32);

    final salt = _generateSalt();
    final params = _modernParams;

    final derived = _deriveKey(password, salt, params);

    await _storage.write(key: _saltKey, value: base64Encode(salt));
    await _storage.write(key: _kdfParamsKey, value: jsonEncode(params));

    await _writeWrappedKey(masterKey, derived);

    await _storage.write(
      key: _validationKey,
      value: _hmacBase64(_macKey(masterKey), _validationMessage),
    );

    // Generation id для AAD хранилища (rollback-защита).
    await VaultGeneration.getOrCreate();

    _currentKey = masterKey;
  }

  static Future<bool> loginWithPassword(String password) async {
    final wrapped = await _storage.read(key: _wrappedKeyKey);

    if (wrapped == null) return false;

    final saltRaw = await _storage.read(key: _saltKey);

    if (saltRaw == null) return false;

    final salt = base64Decode(saltRaw);
    final params = await _readKdfParams();

    final derived = _deriveKey(password, salt, params);

    final master = _unwrapKey(wrapped, derived);

    if (master == null) return false;

    if (!await validateKey(master)) return false;

    _currentKey = master;

    await _migrateKdfIfNeeded(password, params);

    return true;
  }

  /// Прозрачная миграция KDF после успешного логина:
  /// legacy PBKDF2 → Argon2id (новый salt, новые параметры).
  static Future<void> _migrateKdfIfNeeded(
    String password,
    Map<String, dynamic> params,
  ) async {
    final master = _currentKey;

    if (master == null) return;
    if (params['algo'] == 'argon2id') return;

    final newSalt = _generateSalt();
    final newParams = _modernParams;
    final derived = _deriveKey(password, newSalt, newParams);

    await _writeWrappedKey(master, derived);

    await _storage.write(key: _saltKey, value: base64Encode(newSalt));
    await _storage.write(key: _kdfParamsKey, value: jsonEncode(newParams));
  }

  // ============================================================
  // Валидация ключа (constant-time, без логов, с миграцией MAC)
  // ============================================================

  static Future<bool> validateKey(encrypt.Key key) async {
    final stored = await _storage.read(key: _validationKey);

    if (stored == null) return false;

    final storedBytes = base64Decode(stored);

    final fresh = _hmacBase64(_macKey(key), _validationMessage);

    if (_constantTimeEquals(base64Decode(fresh), storedBytes)) {
      return true;
    }

    // Legacy: HMAC считался напрямую от мастер-ключа.
    final legacy = _hmacBase64(key.bytes, _validationMessage);

    if (_constantTimeEquals(base64Decode(legacy), storedBytes)) {
      // Миграция на разделённый MAC-ключ.
      await _storage.write(key: _validationKey, value: fresh);
      return true;
    }

    return false;
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;

    var result = 0;

    for (var i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }

    return result == 0;
  }

  // ============================================================
  // Wrap / unwrap
  // ============================================================

  static Future<void> _writeWrappedKey(
    encrypt.Key master,
    Uint8List derived,
  ) async {
    final iv = encrypt.IV.fromSecureRandom(12);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key(derived), mode: encrypt.AESMode.gcm),
    );

    final wrapped = encrypter.encryptBytes(master.bytes, iv: iv);

    await _storage.write(
      key: _wrappedKeyKey,
      value: jsonEncode({'iv': iv.base64, 'data': wrapped.base64}),
    );
  }

  static encrypt.Key? _unwrapKey(String wrappedRaw, Uint8List derived) {
    try {
      final json = jsonDecode(wrappedRaw) as Map<String, dynamic>;

      final iv = encrypt.IV.fromBase64(json['iv'] as String);
      final data = encrypt.Encrypted.fromBase64(json['data'] as String);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(encrypt.Key(derived), mode: encrypt.AESMode.gcm),
      );

      final bytes = encrypter.decryptBytes(data, iv: iv);

      return encrypt.Key(Uint8List.fromList(bytes));
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // Биометрия: containsKey вместо read (без лишнего prompt)
  // ============================================================

  static Future<bool> isBiometricsAvailable() async {
    try {
      return await _biometricStorage.containsKey(key: _biometricKey);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setupBiometrics() async {
    final master = _currentKey;

    if (master == null) return false;

    try {
      await _biometricStorage.write(
        key: _biometricKey,
        value: base64Encode(master.bytes),
      );

      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<encrypt.Key?> readStoredKey() async {
    try {
      final raw = await _biometricStorage.read(key: _biometricKey);

      if (raw == null) return null;

      return encrypt.Key(base64Decode(raw));
    } catch (_) {
      return null;
    }
  }

  /// Вход по биометрии без внешнего провайдера:
  /// системную аутентификацию вызывающий уже прошёл.
  static Future<bool> loginWithBiometrics() async {
    final key = await readStoredKey();

    if (key == null) return false;
    if (!await validateKey(key)) return false;

    _currentKey = key;

    return true;
  }

  static Future<void> removeBiometrics() async {
    try {
      await _biometricStorage.delete(key: _biometricKey);
    } catch (_) {
      // ignore
    }
  }

  // ============================================================
  // Mnemonic: свои KDF-параметры на бэкап (не зависят от основных)
  // ============================================================

  static Future<bool> createMnemonicBackup(String mnemonic) async {
    final master = _currentKey;

    if (master == null) return false;

    final salt = _generateSalt();
    final params = _modernParams;

    final derived = _deriveKey(mnemonic, salt, params);

    await _writeWrappedMnemonic(master, derived);

    await _storage.write(
      key: _mnemonicKdfKey,
      value: jsonEncode({'salt': base64Encode(salt), 'params': params}),
    );

    await _storage.write(key: _mnemonicUsedKey, value: 'false');

    return true;
  }

  static Future<void> _writeWrappedMnemonic(
    encrypt.Key master,
    Uint8List derived,
  ) async {
    final iv = encrypt.IV.fromSecureRandom(12);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key(derived), mode: encrypt.AESMode.gcm),
    );

    final wrapped = encrypter.encryptBytes(master.bytes, iv: iv);

    await _storage.write(
      key: _mnemonicKey,
      value: jsonEncode({'iv': iv.base64, 'data': wrapped.base64}),
    );
  }

  static Future<bool> canUseMnemonicBackup() async {
    final wrapped = await _storage.read(key: _mnemonicKey);
    final used = await _storage.read(key: _mnemonicUsedKey);

    return wrapped != null && used != 'true';
  }

  static Future<bool> resetMasterPasswordWithMnemonic(
    String mnemonic,
    String newPassword,
  ) async {
    if (!await canUseMnemonicBackup()) return false;

    final metaRaw = await _storage.read(key: _mnemonicKdfKey);

    if (metaRaw == null) return false;

    final meta = jsonDecode(metaRaw) as Map<String, dynamic>;
    final salt = base64Decode(meta['salt'] as String);
    final params = meta['params'] as Map<String, dynamic>;

    final derived = _deriveKey(mnemonic, salt, params);

    final wrappedRaw = await _storage.read(key: _mnemonicKey);

    if (wrappedRaw == null) return false;

    final master = _unwrapKey(wrappedRaw, derived);

    if (master == null) return false;

    if (!await validateKey(master)) return false;

    // Перезаписываем wrapped key под НОВЫЙ пароль (с modern KDF).
    final newSalt = _generateSalt();
    final newParams = _modernParams;
    final newDerived = _deriveKey(newPassword, newSalt, newParams);

    await _writeWrappedKey(master, newDerived);

    await _storage.write(key: _saltKey, value: base64Encode(newSalt));
    await _storage.write(key: _kdfParamsKey, value: jsonEncode(newParams));

    await _storage.delete(key: _mnemonicKey);
    await _storage.delete(key: _mnemonicKdfKey);
    await _storage.write(key: _mnemonicUsedKey, value: 'true');

    _currentKey = master;

    return true;
  }

  static Future<void> deleteEncryptedKey() async {
    for (final key in [
      _wrappedKeyKey,
      _saltKey,
      _validationKey,
      _kdfParamsKey,
      _mnemonicKey,
      _mnemonicUsedKey,
      _mnemonicKdfKey,
    ]) {
      await _storage.delete(key: key);
    }

    await removeBiometrics();
    VaultGeneration.dropCache();
    _currentKey = null;
  }
}
