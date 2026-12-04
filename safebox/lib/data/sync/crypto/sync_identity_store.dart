import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

/// Долговременный приватный ключ identity (P-256, scalar d, base64).
/// Только secure storage: в plain-JSON и в vault-файлы не попадает.
final class SyncIdentityStore {
  SyncIdentityStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static final _key =
      'sb_sync_identity_sk${Platform.environment['SAFEBOX_INSTANCE'] ?? ''}';

  final FlutterSecureStorage _storage;

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (e) {
      AppLogger.error('Sync identity read failed (${e.runtimeType})');
      throw const SyncStorageException();
    }
  }

  Future<void> write(String privateKeyBase64) async {
    try {
      await _storage.write(key: _key, value: privateKeyBase64);
    } catch (e) {
      AppLogger.error('Sync identity write failed (${e.runtimeType})');
      throw const SyncStorageException();
    }
  }

  Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } catch (e) {
      AppLogger.error('Sync identity delete failed (${e.runtimeType})');
      throw const SyncStorageException();
    }
  }
}
