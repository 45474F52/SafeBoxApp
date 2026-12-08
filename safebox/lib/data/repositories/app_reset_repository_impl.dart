import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/repositories/app_reset_repository.dart';

/// Стирает app-private каталог состояния и весь keystore приложения.
/// Порядок: keystore → файлы. Ошибка удаления критичного файла = провал
/// сброса: молча оставить ключи на диске нельзя.
final class AppResetRepositoryImpl implements AppResetRepository {
  AppResetRepositoryImpl({
    required Directory directory,
    required FlutterSecureStorage secureStorage,
  }) : _directory = directory,
       _secureStorage = secureStorage;

  /// Подстроки, а не префиксы: plain-файлы могут иметь префикс инстанса.
  static const List<String> _critical = [
    'vault-',
    'vault_meta.json',
    'security_state.json',
    'emergency_access.json',
    'app_settings.json',
    'paired_devices.json',
    'sync_state.json',
  ];

  final Directory _directory;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<void> wipe() async {
    // 1. Keystore: мастер-пароль биометрии, MAC-ключ security_state,
    //    ключи sync-identity. Без этого сброс неполный.
    try {
      await _secureStorage.deleteAll();
    } catch (e) {
      AppLogger.error('Reset: keystore wipe failed (${e.runtimeType})');
      throw const StorageException('keystore wipe failed');
    }

    // 2. Файлы состояния. Каталог app-private, чужих данных там нет.
    final failed = <String>[];
    try {
      if (await _directory.exists()) {
        await for (final entity in _directory.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (e) {
            final name = entity.uri.pathSegments.last;
            AppLogger.warning('Reset: delete failed (${e.runtimeType})');
            if (_isCritical(name)) failed.add(name);
          }
        }
      }
    } on FileSystemException catch (e) {
      AppLogger.error('Reset: list failed (${e.osError?.errorCode})');
      throw const StorageException('reset listing failed');
    }

    if (failed.isNotEmpty) {
      throw StorageException('reset incomplete: ${failed.length} entries');
    }
  }

  bool _isCritical(String name) {
    for (final marker in _critical) {
      if (name.contains(marker)) return true;
    }
    return false;
  }
}
