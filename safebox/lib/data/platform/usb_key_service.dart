import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:hashlib/hashlib.dart';
import 'package:safebox/core/crypto/crypto_purpose.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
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

/// USB-ключ: VaultKey на флешке, зашифрованный PIN-кодом (PBKDF2 + AES-GCM).
///
/// PIN не хранится. Неверный PIN идёт в общий brute-force счётчик
/// (MasterKeyService.recordExternalUnlockFailure) — единый lockout с паролем.
/// В логах — только runtimeType ошибок, без PIN/ключей/меток.
final class UsbKeyService {
  UsbKeyService({
    required VaultCipher cipher,
    required MasterKeyService masterKey,
    required AuditLogRepository audit,
  }) : _cipher = cipher,
       _masterKey = masterKey,
       _audit = audit;

  static const String keyFileName = 'safebox_usb_key.json';
  static const int _fileVersion = 1;
  static const int _kdfIterations = 100000;
  static const String _kdfName = 'pbkdf2-sha256';
  static final RegExp _pinPattern = RegExp(r'^\d{6,64}$');

  final VaultCipher _cipher;
  final MasterKeyService _masterKey;
  final AuditLogRepository _audit;

  Future<void> _gate = Future<void>.value();

  static bool get isSupported => Platform.isWindows || Platform.isLinux;

  // --- Public API ---

  Future<List<UsbDrive>> findUsbDrives() async {
    if (!isSupported) return const [];
    try {
      if (Platform.isWindows) return _WindowsDrives.list();
      return await _linuxDrives();
    } catch (e) {
      AppLogger.error('UsbKey: drive scan failed (${e.runtimeType})');
      return const [];
    }
  }

  /// Создаёт/перезаписывает ключ на флешке.
  /// [key] — ключ сессии; сервис его НЕ обнуляет (владение у вызывающего).
  Future<void> createUsbKey({
    required String drivePath,
    required VaultKey key,
    required String pin,
    required String label,
  }) => _synchronized(() async {
    if (!isSupported) {
      throw const StorageException('usb key unsupported platform');
    }
    if (!_pinPattern.hasMatch(pin)) {
      throw const AuthException(AuthErrorCode.usbPinInvalid);
    }
    if (!await Directory(drivePath).exists()) {
      throw const StorageException('usb drive not found');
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

    await _atomicWrite(_keyFile(drivePath), payload);
    await _audit.log(AuditEventType.usbKeyCreated);
  });

  /// Метаданные без расшифровки. null — файла нет.
  /// Бросает AuthException(usb_key_invalid), если файл битый.
  Future<UsbKeyInfo?> readUsbKey(String drivePath) async {
    final file = _keyFile(drivePath);
    if (!await file.exists()) return null;
    final data = await _readFile(file);
    return UsbKeyInfo(
      label: data.label,
      createdAt: data.createdAt,
      version: _fileVersion,
    );
  }

  /// PIN → VaultKey. Ключ валидируется против текущего vault (verifyKey).
  /// Владение ключом переходит вызывающему (SessionController.unlock).
  Future<VaultKey> decryptKey({
    required String drivePath,
    required String pin,
  }) async {
    if (!isSupported) throw const AuthException(AuthErrorCode.usbKeyNotFound);

    // Общий lockout: дешёвый отказ ДО KDF.
    final lockout = await _masterKey.passwordLockoutRemaining();
    if (lockout != null) {
      throw AuthException(AuthErrorCode.lockedOut, retryAfter: lockout);
    }

    final file = _keyFile(drivePath);
    if (!await file.exists()) {
      throw const AuthException(AuthErrorCode.usbKeyNotFound);
    }
    final data = await _readFile(file);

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
      // PIN верный, но ключ от другого хранилища / после recovery-ротации.
      // Это не подбор PIN — счётчик не трогаем.
      throw const AuthException(AuthErrorCode.usbKeyMismatch);
    }

    await _masterKey.recordExternalUnlockSuccess();
    await _audit.log(AuditEventType.usbUnlockSuccess);
    return key;
  }

  Future<void> deleteUsbKey(String drivePath) => _synchronized(() async {
    final file = _keyFile(drivePath);
    final bool existed;
    try {
      existed = await file.exists();
      if (existed) await file.delete();
    } on FileSystemException {
      throw const StorageException('usb key delete failed');
    }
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

  File _keyFile(String drivePath) {
    final sep = Platform.pathSeparator;
    final base = drivePath.endsWith(sep) ? drivePath : '$drivePath$sep';
    return File('$base$keyFileName');
  }

  Future<_UsbKeyFile> _readFile(File file) async {
    final String raw;
    try {
      raw = await file.readAsString();
    } on FileSystemException {
      throw const AuthException(AuthErrorCode.usbKeyNotFound);
    }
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
      // Диапазон — защита от DoS чужим файлом с гигантским iterations.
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

  Future<void> _atomicWrite(File file, String data) async {
    final tmp = File('${file.path}.tmp');
    try {
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(file.path);
    } on FileSystemException {
      try {
        if (await tmp.exists()) await tmp.delete();
      } catch (_) {}
      throw const StorageException('usb key write failed');
    }
  }

  Future<List<UsbDrive>> _linuxDrives() async {
    final user = Platform.environment['USER'] ?? '';
    final seen = <String>{};
    final drives = <UsbDrive>[];

    Future<void> scan(String root, {required bool userLevel}) async {
      try {
        final dir = Directory(root);
        if (!await dir.exists()) return;
        await for (final entity in dir.list(followLinks: false)) {
          if (entity is! Directory) continue;
          final path = entity.path;
          final name = path.split('/').last;
          if (name.isEmpty) continue;
          // /media/<user> и /run/media/<user> — не накопители, а каталоги
          // пользователя: внутрь них, сами в список не попадают.
          if (userLevel && user.isNotEmpty && name == user) {
            await scan(path, userLevel: false);
            continue;
          }
          if (seen.add(path)) {
            drives.add(UsbDrive(path: path, displayName: name));
          }
        }
      } catch (_) {
        // Нет доступа к каталогу — пропускаем.
      }
    }

    await scan('/media', userLevel: true);
    await scan('/run/media', userLevel: true);
    await scan('/mnt', userLevel: false);
    return drives;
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

/// Windows: kernel32 FFI, без новых зависимостей и без spawn процессов.
/// DRIVE_REMOVABLE = 2. Внешние HDD, определяющиеся как FIXED,
/// покрываются ручным выбором папки в UI.
final class _WindowsDrives {
  static final DynamicLibrary _lib = DynamicLibrary.open('kernel32.dll');

  static final _getLogicalDrives = _lib
      .lookupFunction<Uint32 Function(), int Function()>('GetLogicalDrives');

  static final _getDriveTypeW = _lib
      .lookupFunction<
        Uint32 Function(Pointer<Utf16>),
        int Function(Pointer<Utf16>)
      >('GetDriveTypeW');

  static final _getVolumeInformationW = _lib
      .lookupFunction<
        Int32 Function(
          Pointer<Utf16>,
          Pointer<Utf16>,
          Uint32,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Utf16>,
          Uint32,
        ),
        int Function(
          Pointer<Utf16>,
          Pointer<Utf16>,
          int,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Uint32>,
          Pointer<Utf16>,
          int,
        )
      >('GetVolumeInformationW');

  static const int _driveRemovable = 2;

  static List<UsbDrive> list() {
    final result = <UsbDrive>[];
    final mask = _getLogicalDrives();
    for (var i = 0; i < 26; i++) {
      if ((mask & (1 << i)) == 0) continue;
      final letter = String.fromCharCode(65 + i);
      final root = '$letter:\\';
      final rootPtr = root.toNativeUtf16(allocator: calloc);
      try {
        if (_getDriveTypeW(rootPtr) != _driveRemovable) continue;
        result.add(UsbDrive(path: root, displayName: _label(rootPtr, root)));
      } finally {
        calloc.free(rootPtr);
      }
    }
    return result;
  }

  static String _label(Pointer<Utf16> rootPtr, String root) {
    final nameBuf = calloc<Uint16>(256);
    final serial = calloc<Uint32>();
    final maxLen = calloc<Uint32>();
    final flags = calloc<Uint32>();
    try {
      final ok = _getVolumeInformationW(
        rootPtr,
        nameBuf.cast<Utf16>(),
        256,
        serial,
        maxLen,
        flags,
        nullptr,
        0,
      );
      if (ok == 0) return root;
      final name = nameBuf.cast<Utf16>().toDartString();
      return name.isEmpty ? root : '$name ($root)';
    } catch (_) {
      return root;
    } finally {
      calloc.free(nameBuf);
      calloc.free(serial);
      calloc.free(maxLen);
      calloc.free(flags);
    }
  }
}
