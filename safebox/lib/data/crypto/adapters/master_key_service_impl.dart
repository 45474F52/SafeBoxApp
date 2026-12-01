import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart';
import 'package:safebox/core/crypto/master_key_service.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/crypto/vault_metadata.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

final class MasterKeyServiceImpl implements MasterKeyService {
  MasterKeyServiceImpl({required Directory appSupportDir})
    : _appSupportDir = appSupportDir;

  final Directory _appSupportDir;
  VaultMetadata? _cachedMetadata;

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
  Future<void> createMasterPassword(String password) async {
    if (await hasMasterPassword()) {
      throw const AuthException('vault already exists');
    }

    final salt = Uint8List(32);
    final random = Random.secure();
    for (int i = 0; i < salt.length; i++) {
      salt[i] = random.nextInt(256);
    }

    final keyBytes = _deriveKey(password, salt, 300000);
    final verifier = _computeVerifier(keyBytes);

    final metadata = VaultMetadata(
      version: 1,
      kdf: 'pbkdf2-sha256',
      iterations: 300000,
      salt: salt,
      verifier: verifier,
    );

    await _atomicWrite(await _metaFile, jsonEncode(metadata.toJson()));

    // Zeroize local key copy
    keyBytes.fillRange(0, keyBytes.length, 0);
    AppLogger.info('vault created');
  }

  @override
  Future<VaultKey> unlockWithPassword(String password) async {
    if (!await hasMasterPassword()) {
      throw const AuthException('no vault');
    }

    final file = await _metaFile;
    VaultMetadata? meta = _cachedMetadata;
    if (meta == null) {
      final content = await file.readAsString();
      meta = VaultMetadata.fromJson(
        jsonDecode(content) as Map<String, dynamic>,
      );
      _cachedMetadata = meta;
    }

    final keyBytes = _deriveKey(password, meta.salt, meta.iterations);
    final computed = _computeVerifier(keyBytes);

    if (!_constantTimeEqual(computed, meta.verifier)) {
      keyBytes.fillRange(0, keyBytes.length, 0);
      throw const AuthException('wrong password');
    }

    AppLogger.info('vault unlocked');
    return VaultKey(keyBytes);
  }

  @override
  void lock() {
    _cachedMetadata = null;
  }

  Uint8List _deriveKey(String password, Uint8List salt, int iterations) {
    final pbkdf2 = PBKDF2(HMAC(sha256), iterations, salt: salt, keyLength: 32);
    return pbkdf2.convert(utf8.encode(password)).bytes;
  }

  Uint8List _computeVerifier(Uint8List keyBytes) {
    final mac = HMAC(sha256).sign(keyBytes, utf8.encode('verify:v1'));
    return mac.bytes;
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
}
