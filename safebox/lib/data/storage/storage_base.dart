import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/errors/vault_error.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/services/reset_service.dart';
import 'package:safebox/core/crypto/encryptor.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';

abstract class StorageBase<T extends StorableItem<T>> {
  static const _deleteTimeout = Duration(days: 30);

  final Encryptor _encryptor;
  final File _file;

  const StorageBase(this._encryptor, this._file);

  Directory get fileDir => _file.parent;

  File get _backupFile => File('${_file.path}.bak');
  File get _tempFile => File('${_file.path}.tmp');

  Future<List<T>> load() async {
    if (ResetService.wasDataReset()) {
      await clear();
      return [];
    }

    try {
      return await _loadFrom(_file);
    } on VaultError {
      // Основной файл повреждён или не расшифровывается —
      // пробуем резервную копию.
      if (await _backupFile.exists()) {
        try {
          final items = await _loadFrom(_backupFile);

          await save(items); // восстанавливаем основной файл

          AppLogger.warning('Vault <$T> restored from backup copy');

          return items;
        } on VaultError {
          // backup тоже непригоден — пробрасываем исходную ошибку
        }
      }

      rethrow;
    }
  }

  Future<List<T>> _loadFrom(File file) async {
    if (!await file.exists()) {
      return [];
    }

    final raw = await file.readAsString();

    if (raw.isEmpty) {
      return [];
    }

    final result = _encryptor.decryptString(raw);

    final List jsonList = jsonDecode(result.plaintext);
    final items = jsonList.map(parseJson).toList();

    if (result.legacyFormat) {
      // Прозрачная миграция v0 → v1.
      await save(items);
      AppLogger.warning('Vault <$T> migrated to envelope v1');
    }

    return items;
  }

  Future<void> save(List<T> items) async {
    final jsonString = jsonEncode(items.map((item) => item.toJson()).toList());

    await _writeAtomic(_encryptor.encryptString(jsonString));
  }

  Future<void> _writeAtomic(String data) async {
    final tmp = _tempFile;

    // 1. Пишем во временный файл и форсируем на диск.
    await tmp.writeAsString(data, flush: true);

    // 2. Текущий файл откатываем в .bak (это и есть backup).
    final bak = _backupFile;

    if (await bak.exists()) {
      await bak.delete();
    }

    if (await _file.exists()) {
      await _file.rename(bak.path);
    }

    // 3. Временный файл становится основным.
    //    На Windows rename на существующий файл падает,
    //    но здесь цель уже свободна.
    await tmp.rename(_file.path);

    await _applySecurePermissions();
  }

  Future<void> _applySecurePermissions() async {
    if (!Platform.isLinux && !Platform.isMacOS) return;

    try {
      await Process.run('chmod', ['700', fileDir.path]);
      await Process.run('chmod', ['600', _file.path]);

      if (await _backupFile.exists()) {
        await Process.run('chmod', ['600', _backupFile.path]);
      }
    } catch (_) {
      // best effort
    }
  }

  Future<List<T>> loadActive() async {
    final items = await load();
    return items.where((item) => !item.isDeleted).toList();
  }

  Future<T?> find(String id) async {
    final items = await loadActive();
    return items.where((i) => i.id == id).firstOrNull;
  }

  Future<void> addItem(T item) async {
    final items = await load();
    items.add(item);
    await save(items);
  }

  Future<void> updateItem(T item) async {
    final items = await load();
    final index = items.indexOf(item);

    if (index >= 0) {
      items[index] = item.copyWith(updatedAt: DateTime.now());
      await save(items);
    }
  }

  Future<void> markAsDeleted(String id) async {
    if (id.isEmpty) return;

    final items = await load();
    final index = items.indexWhere((item) => item.id == id);

    if (index == -1) return;

    final now = DateTime.now().toUtc();

    items[index] = items[index].copyWith(deletedAt: now, updatedAt: now);

    await save(items);
  }

  Future<void> cleanExpired() async {
    try {
      final items = await load();
      final count = items.length;
      final now = DateTime.now().toUtc();

      items.removeWhere(
        (item) =>
            item.isDeleted &&
            item.deletedAt != null &&
            now.difference(item.deletedAt!) > _deleteTimeout,
      );

      if (items.length != count) {
        await save(items);
      }
    } catch (e) {
      AppLogger.error('Clean expired for <$T> error: $e');
    }
  }

  Future<void> clear() async {
    for (final file in [_file, _backupFile, _tempFile]) {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  T parseJson(dynamic json);
}
