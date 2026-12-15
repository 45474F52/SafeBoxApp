import 'dart:io';

import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

/// Ключ текущей сессии. null = vault заблокирован.
typedef VaultKeyGetter = VaultKey? Function();

/// Один зашифрованный файл vault.
/// Atomic write: tmp → (current → bak) → rename. Чтение: current → bak.
/// JSON/DTO — не его зона, оперирует plaintext-строкой.
final class EncryptedFileStorage {
  EncryptedFileStorage({
    required this.purpose,
    required String fileName,
    required Directory directory,
    required VaultCipher cipher,
    required VaultKeyGetter keyGetter,
  }) : _file = File('${directory.path}${Platform.pathSeparator}$fileName'),
       _cipher = cipher,
       _keyGetter = keyGetter;

  final String purpose;
  final File _file;
  final VaultCipher _cipher;
  final VaultKeyGetter _keyGetter;

  File get _bak => File('${_file.path}.bak');
  File get _tmp => File('${_file.path}.tmp');
  File get _staged => File('${_file.path}.new');

  /// true = сессия locked (ключ недоступен), чтение вернёт null не из-за
  /// повреждения, а из-за отсутствия ключа. Кэшировать результат нельзя.
  bool get isLocked => _keyGetter() == null;

  /// Plaintext JSON или null (первый запуск / пустой файл).
  /// current битый + bak валиден → warning + восстановление current.
  /// Оба биты → VaultException, файлы не трогаем.
  Future<String?> read() async {
    if (_keyGetter() == null) return null;

    final current = await _readRawOrNull(_file);
    if (current != null && current.isNotEmpty) {
      try {
        return await _decrypt(current);
      } on VaultException {
        AppLogger.warning(
          'Vault <$purpose>: current unreadable, trying backup',
        );
      }
    }

    final backup = await _readRawOrNull(_bak);
    if (backup != null && backup.isNotEmpty) {
      final plaintext = await _decrypt(
        backup,
      ); // VaultException, если и bak битый
      try {
        await _restoreCurrentRaw(backup);
        AppLogger.warning('Vault <$purpose>: restored from backup');
      } on StorageException {
        AppLogger.warning('Vault <$purpose>: backup ok, restore write failed');
      }
      return plaintext;
    }

    if (current == null || current.isEmpty) return null;
    throw VaultException('Vault <$purpose>: data is corrupt, no backup');
  }

  Future<void> write(String plaintext) async {
    final key = _keyGetter();
    if (key == null) {
      throw VaultException('Vault <$purpose>: write while locked');
    }
    final String payload;
    try {
      payload = await _cipher.encrypt(plaintext, key: key, purpose: purpose);
    } catch (e) {
      AppLogger.error('Vault <$purpose>: encrypt failed (${e.runtimeType})');
      throw VaultException('Vault <$purpose>: encryption failed');
    }
    await _writeAtomicRaw(payload);
  }

  /// Raw ciphertext current без расшифровки (для rekey).
  Future<String?> readRaw() => _readRawOrNull(_file);

  /// Rekey фаза 1: новый ciphertext в .new, основные файлы не трогаем.
  Future<void> stage(String rawPayload) async {
    try {
      await _staged.writeAsString(rawPayload, flush: true);
    } on FileSystemException {
      throw StorageException('Vault <$purpose>: staging failed');
    }
  }

  /// Rekey фаза 2: current → bak, .new → current.
  Future<void> commitStaged() async {
    try {
      final bak = _bak;
      if (await bak.exists()) await bak.delete();
      if (await _file.exists()) await _file.rename(bak.path);
      await _staged.rename(_file.path);
      await _applySecurePermissions();
    } on FileSystemException {
      throw StorageException('Vault <$purpose>: commit failed');
    }
  }

  /// Откат commit: bak (старый ключ) → current. Best effort.
  Future<void> rollbackCommitted() async {
    try {
      final bak = _bak;
      if (!await bak.exists()) return;
      if (await _file.exists()) await _file.delete();
      await bak.rename(_file.path);
      await _applySecurePermissions();
    } catch (e) {
      AppLogger.error('Vault <$purpose>: rollback failed (${e.runtimeType})');
    }
  }

  Future<void> discardStaged() async {
    try {
      if (await _staged.exists()) await _staged.delete();
    } catch (_) {
      // best effort
    }
  }

  /// Cleanup после crash: .tmp и .new. Вызывается при старте (loadAllPurposes).
  Future<void> cleanupTemp() async {
    for (final file in [_tmp, _staged]) {
      try {
        if (await file.exists()) await file.delete();
      } catch (e) {
        AppLogger.warning(
          'Vault <$purpose>: temp cleanup failed (${e.runtimeType})',
        );
      }
    }
  }

  /// Безвозвратное удаление всех файлов purpose.
  Future<void> destroy() async {
    for (final file in [_file, _bak, _tmp, _staged]) {
      try {
        if (await file.exists()) await file.delete();
      } on FileSystemException {
        throw StorageException('Vault <$purpose>: delete failed');
      }
    }
  }

  /// Удалить .bak. После смены мастера старая копия читается старым паролем.
  Future<void> discardBackup() async {
    try {
      if (await _bak.exists()) await _bak.delete();
    } catch (e) {
      AppLogger.warning(
        'Vault <$purpose>: backup purge failed (${e.runtimeType})',
      );
    }
  }

  Future<String> _decrypt(String raw) async {
    final key = _keyGetter();
    if (key == null) throw VaultException('Vault <$purpose>: locked');
    try {
      return await _cipher.decrypt(raw, key: key, purpose: purpose);
    } on VaultException {
      rethrow;
    } catch (e) {
      AppLogger.error('Vault <$purpose>: decrypt failed (${e.runtimeType})');
      throw VaultException('Vault <$purpose>: decryption failed');
    }
  }

  Future<String?> _readRawOrNull(File file) async {
    try {
      if (!await file.exists()) return null;
      return await file.readAsString();
    } on FileSystemException catch (e) {
      AppLogger.error(
        'Vault <$purpose>: read failed (${e.osError?.errorCode})',
      );
      throw StorageException('Vault <$purpose>: read failed');
    }
  }

  /// Логика StorageBase: tmp(flush) → current→bak → tmp→current → chmod.
  Future<void> _writeAtomicRaw(String data) async {
    try {
      final tmp = _tmp;
      await tmp.writeAsString(data, flush: true);
      final bak = _bak;
      if (await bak.exists()) await bak.delete();
      if (await _file.exists()) await _file.rename(bak.path);
      await tmp.rename(_file.path);
      await _applySecurePermissions();
    } on FileSystemException catch (e) {
      AppLogger.error(
        'Vault <$purpose>: write failed (${e.osError?.errorCode})',
      );
      throw StorageException('Vault <$purpose>: write failed');
    }
  }

  /// Restore current из валидного backup: tmp(flush) → tmp→current → chmod.
  /// В отличие от _writeAtomicRaw НЕ делает current→bak: current в этот
  /// момент битый, а валидный .bak остаётся нетронутым.
  Future<void> _restoreCurrentRaw(String data) async {
    try {
      final tmp = _tmp;
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(_file.path);
      await _applySecurePermissions();
    } on FileSystemException catch (e) {
      AppLogger.error(
        'Vault <$purpose>: restore failed (${e.osError?.errorCode})',
      );
      throw StorageException('Vault <$purpose>: restore failed');
    }
  }

  Future<void> _applySecurePermissions() async {
    if (!Platform.isLinux && !Platform.isMacOS) return;
    try {
      await Process.run('chmod', ['700', _file.parent.path]);
      await Process.run('chmod', ['600', _file.path]);
      if (await _bak.exists()) {
        await Process.run('chmod', ['600', _bak.path]);
      }
    } catch (_) {
      // best effort
    }
  }
}
