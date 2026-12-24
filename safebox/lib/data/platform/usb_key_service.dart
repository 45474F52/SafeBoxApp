import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/data/platform/usb_key_storage.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

typedef _PinKdfArgs = ({Uint8List pin, Uint8List salt, int iterations});

Uint8List _pinKdfWorker(_PinKdfArgs args) {
  final pbkdf2 = PBKDF2(
    HMAC(sha256),
    args.iterations,
    salt: args.salt,
    keyLength: 32,
  );
  final key = pbkdf2.convert(args.pin).bytes;
  args.pin.fillRange(0, args.pin.length, 0);
  return key;
}

/// USB-ключ: VaultKey на флешке, зашифрованный PIN (PBKDF2 + AES-GCM).
/// IO делегируется [UsbKeyStorage]; крипто/lockout/аудит — общие для платформ.
final class UsbKeyService {
  UsbKeyService({
    required VaultCipher cipher,
    required MasterKeyService masterKey,
    required AuditLogRepository audit,
    required UsbKeyStorage storage,
  }) : _cipher = cipher,
       _masterKey = masterKey,
       _audit = audit,
       _storage = storage;

  static const int _fileVersion = 1;
  static const int _kdfIterations = 100000;
  static const String _kdfName = 'pbkdf2-sha256';
  static final RegExp _pinPattern = RegExp(r'^\d{6,64}$');

  final VaultCipher _cipher;
  final MasterKeyService _masterKey;
  final AuditLogRepository _audit;
  final UsbKeyStorage _storage;

  Future<void> _gate = Future<void>.value();

  static bool get isSupported =>
      Platform.isWindows || Platform.isLinux || Platform.isAndroid;

  Future<List<UsbDrive>> findUsbDrives() => _storage.findDrives();

  Future<void> createUsbKey({
    required String drivePath,
    required VaultKey key,
    required String pin,
    required String label,
  }) => _synchronized(() async {
    if (!isSupported) {
      throw const AuthException(AuthErrorCode.usbKeyNotFound);
    }
    if (!_pinPattern.hasMatch(pin)) {
      throw const AuthException(AuthErrorCode.usbPinInvalid);
    }

    final salt = _randomBytes(32);
    final pinKey = VaultKey(await _derivePin(pin, salt, _kdfIterations));
    final String encryptedKey;
    try {
      encryptedKey = await _cipher.encrypt(
        base64Encode(key.bytes),
        key: pinKey,
        purpose: CryptoPurpose.usbKey,
      );
    } finally {
      pinKey.zeroize();
    }

    final trimmed = label.trim();
    final payload = jsonEncode({
      'version': _fileVersion,
      'kdf': _kdfName,
      'iterations': _kdfIterations,
      'salt': base64Encode(salt),
      'encryptedKey': encryptedKey,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'label': trimmed.length > 64 ? trimmed.substring(0, 64) : trimmed,
    });

    await _storage.write(drivePath, payload);
    await _audit.log(AuditEventType.usbKeyCreated);
  });

  Future<UsbKeyInfo?> readUsbKey(String drivePath) async {
    final raw = await _storage.read(drivePath);
    if (raw == null) return null;
    final data = _parse(raw);
    return UsbKeyInfo(
      label: data.label,
      createdAt: data.createdAt,
      version: _fileVersion,
    );
  }

  Future<VaultKey> decryptKey({
    required String drivePath,
    required String pin,
  }) async {
    if (!isSupported) throw const AuthException(AuthErrorCode.usbKeyNotFound);

    final lockout = await _masterKey.passwordLockoutRemaining();
    if (lockout != null) {
      throw AuthException(AuthErrorCode.lockedOut, retryAfter: lockout);
    }

    final raw = await _storage.read(drivePath);
    if (raw == null) throw const AuthException(AuthErrorCode.usbKeyNotFound);
    final data = _parse(raw);

    final pinKey = VaultKey(await _derivePin(pin, data.salt, data.iterations));
    final String keyBase64;
    try {
      keyBase64 = await _cipher.decrypt(
        data.encryptedKey,
        key: pinKey,
        purpose: CryptoPurpose.usbKey,
      );
    } catch (_) {
      pinKey.zeroize();
      throw await _recordPinFailure();
    }
    pinKey.zeroize();

    final Uint8List keyBytes;
    try {
      keyBytes = base64Decode(keyBase64);
    } on FormatException {
      throw const AuthException(AuthErrorCode.usbKeyInvalid);
    }
    if (keyBytes.length != 32) {
      keyBytes.fillRange(0, keyBytes.length, 0);
      throw const AuthException(AuthErrorCode.usbKeyInvalid);
    }
    final key = VaultKey(keyBytes);
    keyBytes.fillRange(0, keyBytes.length, 0);

    if (!await _masterKey.verifyKey(key)) {
      key.zeroize();
      throw const AuthException(AuthErrorCode.usbKeyMismatch);
    }

    await _masterKey.recordExternalUnlockSuccess();
    await _audit.log(AuditEventType.usbUnlockSuccess);
    return key;
  }

  Future<void> deleteUsbKey(String drivePath) => _synchronized(() async {
    final existed = await _storage.delete(drivePath);
    if (existed) await _audit.log(AuditEventType.usbKeyDeleted);
  });

  // --- Internals ---

  Future<AuthException> _recordPinFailure() async {
    final error = await _masterKey.recordExternalUnlockFailure();
    await _audit.log(AuditEventType.usbUnlockFailure);
    if (error.retryAfter != null) {
      await _audit.log(AuditEventType.lockoutTriggered);
    }
    return AuthException(
      AuthErrorCode.usbKeyWrongPin,
      retryAfter: error.retryAfter,
      remainingAttempts: error.remainingAttempts,
    );
  }

  _UsbKeyFile _parse(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) throw const FormatException();
      final version = map['version'];
      final kdf = map['kdf'];
      final iterations = map['iterations'];
      final saltB64 = map['salt'];
      final encryptedKey = map['encryptedKey'];
      final createdAt = map['createdAt'];
      final label = map['label'];

      if (version != _fileVersion || kdf != _kdfName) {
        throw const FormatException();
      }
      if (iterations is! int || iterations < 10000 || iterations > 1000000) {
        throw const FormatException();
      }
      if (saltB64 is! String ||
          encryptedKey is! String ||
          encryptedKey.isEmpty ||
          createdAt is! String ||
          label is! String) {
        throw const FormatException();
      }
      final salt = base64Decode(saltB64);
      if (salt.length < 16 || salt.length > 64) {
        throw const FormatException();
      }
      final created = DateTime.tryParse(createdAt);
      if (created == null) throw const FormatException();

      return _UsbKeyFile(
        iterations: iterations,
        salt: salt,
        encryptedKey: encryptedKey,
        createdAt: created.toUtc(),
        label: label,
      );
    } on FormatException {
      throw const AuthException(AuthErrorCode.usbKeyInvalid);
    } on TypeError {
      throw const AuthException(AuthErrorCode.usbKeyInvalid);
    }
  }

  Future<Uint8List> _derivePin(
    String pin,
    Uint8List salt,
    int iterations,
  ) async {
    final pinBytes = Uint8List.fromList(utf8.encode(pin));
    try {
      return await Isolate.run(
        () =>
            _pinKdfWorker((pin: pinBytes, salt: salt, iterations: iterations)),
      );
    } finally {
      pinBytes.fillRange(0, pinBytes.length, 0);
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

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final previous = _gate;
    final completer = Completer<void>();
    _gate = completer.future;
    return previous
        .then((_) => action())
        .whenComplete(() => completer.complete());
  }
}

final class _UsbKeyFile {
  const _UsbKeyFile({
    required this.iterations,
    required this.salt,
    required this.encryptedKey,
    required this.createdAt,
    required this.label,
  });

  final int iterations;
  final Uint8List salt;
  final String encryptedKey;
  final DateTime createdAt;
  final String label;
}
