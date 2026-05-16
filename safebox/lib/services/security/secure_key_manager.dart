import 'dart:convert';
import 'dart:math';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/recover/mnemonics_service.dart';

abstract final class SecureKeyManager {
  static const _storage = FlutterSecureStorage();

  static final _biometricStorage = FlutterSecureStorage(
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

  static const _testData = 'Love_Is_Everywhere';
  static const _saltKey = 'sb_secure_key_salt';
  static const _validationDataKey = 'sb_validation_data';
  static const _wrappedKeyKey = 'sb_wrapped_master_key';
  static const _biometricWrappedKeyKey = 'sb_biometric_wrapped_key';
  static const _mnemonicWrappedKeyKey = 'sb_mnemonic_wrapped_key';
  static const _mnemonicUsedKey = 'sb_mnemonic_was_used';

  static encrypt.Key? _currentKey;

  static Future<Uint8List> _getOrCreateSalt() async {
    final storedSalt = await _storage.read(key: _saltKey);
    if (storedSalt != null) {
      return base64Decode(storedSalt);
    }

    final newSalt = Uint8List.fromList(
      List.generate(32, (_) => Random.secure().nextInt(256)),
    );
    await _storage.write(key: _saltKey, value: base64Encode(newSalt));
    return newSalt;
  }

  static Future<encrypt.Key> _deriveKeyFromPasswordAsync(
    String password,
    Uint8List salt,
  ) async {
    return await compute(_deriveKeySync, (password: password, salt: salt));
  }

  static encrypt.Key _deriveKeySync(dynamic params) {
    final String password = params.password;
    final Uint8List salt = params.salt;
    final passwordBytes = utf8.encode(password);
    final pbkdf2Params = Pbkdf2Parameters(salt, 300000, 32);
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(pbkdf2Params);
    final key = derivator.process(passwordBytes);
    return encrypt.Key(key);
  }

  static encrypt.Key _generateRandomMasterKey() {
    return encrypt.Key.fromSecureRandom(32);
  }

  // ==================== Обёртывание ключа паролем ====================

  static Future<String> _wrapKeyWithPassword(
    encrypt.Key key,
    String password,
    Uint8List salt,
  ) async {
    final passwordKey = await _deriveKeyFromPasswordAsync(password, salt);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(passwordKey, mode: encrypt.AESMode.gcm),
    );
    final iv = encrypt.IV.fromSecureRandom(12);
    final encrypted = encrypter.encryptBytes(key.bytes, iv: iv);
    final combined = {'iv': iv.base64, 'data': encrypted.base64};
    return base64Encode(utf8.encode(jsonEncode(combined)));
  }

  static Future<encrypt.Key?> _unwrapKeyWithPassword(
    String wrappedBase64,
    String password,
    Uint8List salt,
  ) async {
    try {
      final jsonStr = utf8.decode(base64Decode(wrappedBase64));
      final Map<String, dynamic> data = jsonDecode(jsonStr);

      final iv = encrypt.IV.fromBase64(data['iv']);
      final encrypted = encrypt.Encrypted.fromBase64(data['data']);

      final passwordKey = await _deriveKeyFromPasswordAsync(password, salt);
      final encrypter = encrypt.Encrypter(
        encrypt.AES(passwordKey, mode: encrypt.AESMode.gcm),
      );

      final decrypted = encrypter.decryptBytes(encrypted, iv: iv);
      return encrypt.Key(Uint8List.fromList(decrypted));
    } catch (e) {
      AppLogger.error('Unwrap key error: $e');
      return null;
    }
  }

  // ==================== HMAC ====================

  static Uint8List _computeHMAC(encrypt.Key key, String data) {
    final hmac = HMac(SHA256Digest(), 64);
    hmac.init(KeyParameter(key.bytes));
    return hmac.process(utf8.encode(data));
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) {
      AppLogger.debug('Length mismatch: ${a.length} vs ${b.length}');
      return false;
    }

    var result = 0;
    for (int i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }

    if (result != 0) {
      // Логируем первые несколько байт для сравнения
      AppLogger.debug(
        'HMAC mismatch. First 16 bytes of a: ${a.take(16).map((b) => b.toRadixString(16)).join(' ')}',
      );
      AppLogger.debug(
        'HMAC mismatch. First 16 bytes of b: ${b.take(16).map((b) => b.toRadixString(16)).join(' ')}',
      );
    }

    return result == 0;
  }

  // ==================== Управление мастер-паролем ====================

  static Future<bool> hasMasterPassword() async {
    final wrappedKey = await _storage.read(key: _wrappedKeyKey);
    return wrappedKey != null;
  }

  static Future<void> setupMasterPassword(
    String password, {
    String? mnemonic,
  }) async {
    final salt = await _getOrCreateSalt();
    final masterKey = _generateRandomMasterKey();

    final wrappedByPassword = await _wrapKeyWithPassword(
      masterKey,
      password,
      salt,
    );
    await _storage.write(key: _wrappedKeyKey, value: wrappedByPassword);

    if (mnemonic != null && mnemonic.isNotEmpty) {
      final wrappedByMnemonic = await _wrapKeyWithPassword(
        masterKey,
        mnemonic,
        salt,
      );
      await _storage.write(
        key: _mnemonicWrappedKeyKey,
        value: wrappedByMnemonic,
      );
    }

    final signature = _computeHMAC(masterKey, _testData);

    await _storage.write(
      key: _validationDataKey,
      value: base64Encode(signature),
    );

    _currentKey = masterKey;
  }

  static Future<bool> loginWithPassword(String password) async {
    final salt = await _getOrCreateSalt();
    final wrappedKeyBase64 = await _storage.read(key: _wrappedKeyKey);

    if (wrappedKeyBase64 == null) {
      return false;
    }

    final masterKey = await _unwrapKeyWithPassword(
      wrappedKeyBase64,
      password,
      salt,
    );
    if (masterKey == null) {
      return false;
    }

    final storedSignature = await _storage.read(key: _validationDataKey);
    if (storedSignature == null) {
      return false;
    }

    final actualSignature = _computeHMAC(masterKey, _testData);
    final isValid = _constantTimeEquals(
      actualSignature,
      base64Decode(storedSignature),
    );

    if (!isValid) {
      return false;
    }

    _currentKey = masterKey;
    return true;
  }

  // ==================== Мнемоника ====================

  @Deprecated('Unused')
  static Future<encrypt.Key?> generateKeyFromMnemonic(String mnemonic) async {
    if (!MnemonicsService.validateMnemonic(mnemonic)) {
      AppLogger.error('Invalid mnemonic phrase');
      return null;
    }

    final wrappedKeyBase64 = await _storage.read(key: _wrappedKeyKey);
    if (wrappedKeyBase64 == null) {
      AppLogger.error('No master key found. Setup master password first.');
      return null;
    }

    final salt = await _getOrCreateSalt();

    final masterKey = await _unwrapKeyWithPassword(
      wrappedKeyBase64,
      mnemonic,
      salt,
    );
    if (masterKey == null) {
      AppLogger.error('Failed to derive key from mnemonic');
      return null;
    }

    return masterKey;
  }

  static Future<bool> setupMnemonicBackup(String mnemonic) async {
    final currentKey = _currentKey;
    if (currentKey == null) {
      AppLogger.error('Setup mnemonic backup error: No active session');
      return false;
    }

    final salt = await _getOrCreateSalt();
    final wrappedByMnemonic = await _wrapKeyWithPassword(
      currentKey,
      mnemonic,
      salt,
    );
    await _storage.write(key: _mnemonicWrappedKeyKey, value: wrappedByMnemonic);

    return true;
  }

  static Future<encrypt.Key?> recoverFromMnemonic(String mnemonic) async {
    final salt = await _getOrCreateSalt();

    final wrappedByMnemonic = await _storage.read(key: _mnemonicWrappedKeyKey);
    if (wrappedByMnemonic == null) return null;

    final masterKey = await _unwrapKeyWithPassword(
      wrappedByMnemonic,
      mnemonic,
      salt,
    );
    if (masterKey == null) return null;

    final storedSignature = await _storage.read(key: _validationDataKey);
    if (storedSignature == null) return null;

    final actualSignature = _computeHMAC(masterKey, _testData);
    if (!_constantTimeEquals(actualSignature, base64Decode(storedSignature))) {
      return null;
    }

    _currentKey = masterKey;
    return masterKey;
  }

  static Future<bool> resetMasterPasswordWithMnemonic(
    String mnemonic,
    String newPassword,
  ) async {
    final wasUsed = await _storage.read(key: _mnemonicUsedKey);
    if (wasUsed == 'true') {
      AppLogger.error('Mnemonic already used. Cannot reset password again');
      return false;
    }

    if (!MnemonicsService.validateMnemonic(mnemonic)) {
      AppLogger.error('Invalid mnemonic phrase');
      return false;
    }

    final wrappedByMnemonic = await _storage.read(key: _mnemonicWrappedKeyKey);
    if (wrappedByMnemonic == null) {
      AppLogger.error('No mnemonic backup found');
      return false;
    }

    final salt = await _getOrCreateSalt();

    final masterKey = await _unwrapKeyWithPassword(
      wrappedByMnemonic,
      mnemonic,
      salt,
    );
    if (masterKey == null) {
      AppLogger.error('Failed to derive key from mnemonic');
      return false;
    }

    final storedSignature = await _storage.read(key: _validationDataKey);
    if (storedSignature == null) {
      AppLogger.error('Stored signature is null');
      return false;
    }

    final actualSignature = _computeHMAC(masterKey, _testData);
    if (!_constantTimeEquals(actualSignature, base64Decode(storedSignature))) {
      AppLogger.error('Invalid mnemonic: signature mismatch');
      return false;
    }

    final newWrappedKey = await _wrapKeyWithPassword(
      masterKey,
      newPassword,
      salt,
    );
    await _storage.write(key: _wrappedKeyKey, value: newWrappedKey);
    await _storage.write(key: _mnemonicUsedKey, value: 'true');
    await _storage.delete(key: _mnemonicWrappedKeyKey);

    final hadBiometrics = await _biometricStorage.containsKey(
      key: _biometricWrappedKeyKey,
    );
    if (hadBiometrics) {
      await _biometricStorage.write(
        key: _biometricWrappedKeyKey,
        value: base64Encode(masterKey.bytes),
      );
    }

    _currentKey = masterKey;
    return true;
  }

  static Future<bool> hasMnemonicBackup() async {
    final wrappedByMnemonic = await _storage.read(key: _mnemonicWrappedKeyKey);
    return wrappedByMnemonic != null;
  }

  static Future<bool> canUseMnemonicBackup() async {
    final wasUsed = await _storage.read(key: _mnemonicUsedKey);
    if (wasUsed == 'true') return false;
    
    final hasBackup = await _storage.containsKey(key: _mnemonicWrappedKeyKey);
    return hasBackup;
  }

  static Future<void> deleteMnemonicBackup() async {
    await _storage.delete(key: _mnemonicWrappedKeyKey);
  }

  // ==================== Биометрия ====================

  static Future<bool> setupBiometrics() async {
    if (_currentKey == null) return false;

    try {
      await _biometricStorage.write(
        key: _biometricWrappedKeyKey,
        value: base64Encode(_currentKey!.bytes),
      );
      return true;
    } catch (e) {
      AppLogger.error('Biometric setup error: $e');
      return false;
    }
  }

  static Future<bool> isBiometricsAvailable() async {
    try {
      AppLogger.debug('Try get key from biometricsStrorage');
      final hasKey = await _biometricStorage.containsKey(
        key: _biometricWrappedKeyKey,
      );
      if (!hasKey) {
        AppLogger.debug(
          'Storage doesnt contain biometrics wrapped key. Return false',
        );
        return false;
      }

      final value = await _biometricStorage.read(key: _biometricWrappedKeyKey);
      AppLogger.debug('Read key value. Value is null = ${value == null}');
      return value != null;
    } catch (e) {
      AppLogger.error('Exception in isBiometricsAvailable: $e');
      return false;
    }
  }

  static Future<bool> loginWithBiometrics() async {
    try {
      final wrappedBase64 = await _biometricStorage.read(
        key: _biometricWrappedKeyKey,
      );
      if (wrappedBase64 == null) return false;

      final keyBytes = base64Decode(wrappedBase64);
      final masterKey = encrypt.Key(keyBytes);

      final storedSignature = await _storage.read(key: _validationDataKey);
      if (storedSignature == null) return false;

      final actualSignature = _computeHMAC(masterKey, _testData);
      if (!_constantTimeEquals(
        actualSignature,
        base64Decode(storedSignature),
      )) {
        return false;
      }

      _currentKey = masterKey;
      return true;
    } catch (e) {
      AppLogger.error('Biometric login error: $e');
      return false;
    }
  }

  static Future<void> removeBiometrics() async {
    await _biometricStorage.delete(key: _biometricWrappedKeyKey);
  }

  /// Чтение ключа из биометрического хранилища
  static Future<encrypt.Key?> readStoredKey() async {
    try {
      final wrappedBase64 = await _biometricStorage.read(
        key: _biometricWrappedKeyKey,
      );
      if (wrappedBase64 == null) return null;

      final keyBytes = base64Decode(wrappedBase64);
      return encrypt.Key(keyBytes);
    } catch (e) {
      AppLogger.error('Read stored key error: $e');
      return null;
    }
  }

  /// Валидация ключа
  static Future<bool> validateKey(encrypt.Key key) async {
    final storedSignature = await _storage.read(key: _validationDataKey);
    if (storedSignature == null) return false;

    final actualSignature = _computeHMAC(key, _testData);
    return _constantTimeEquals(actualSignature, base64Decode(storedSignature));
  }

  /// Сохранение ключа в память
  static Future<void> saveKeyToMemory(encrypt.Key key) async {
    _currentKey = key;
  }

  // ==================== Работа с ключом в памяти ====================

  static encrypt.Key? getCurrentKey() => _currentKey;

  static void clearCurrentKey() {
    _currentKey = null;
  }

  static Future<void> saveEncryptionKey(Uint8List keyBytes) async {
    _currentKey = encrypt.Key(keyBytes);
  }

  static Future<encrypt.Key?> loadEncryptedKey({String? mnemonic}) async {
    if (mnemonic != null && mnemonic.isNotEmpty) {
      final recovered = await recoverFromMnemonic(mnemonic);
      if (recovered != null) {
        return recovered;
      }
    }
    return _currentKey;
  }

  static Future<void> deleteEncryptedKey() async {
    await _storage.delete(key: _wrappedKeyKey);
    clearCurrentKey();
  }

  static Future<void> deleteValidationSignature() async {
    await _storage.delete(key: _validationDataKey);
  }
}
