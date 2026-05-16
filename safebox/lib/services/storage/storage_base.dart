import 'dart:convert';
import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/reset_service.dart';
import 'package:safebox/services/security/encryptor.dart';
import 'package:safebox/services/storage/storable_item.dart';

abstract class StorageBase<T extends StorableItem<T>> {
  static const _deleteTimeout = Duration(days: 30);

  final Encryptor _encryptor;
  final File _file;

  const StorageBase(this._encryptor, this._file);

  Directory get fileDir => _file.parent;

  Future<List<T>> load() async {
    if (ResetService.wasDataReset()) {
      await clear();
      return [];
    }

    final encryptedString = await _readFile();
    if (encryptedString.isEmpty) {
      return [];
    }

    final rawIV = encryptedString.substring(0, 24);
    final rawEncrypted = encryptedString.substring(24);

    final iv = encrypt.IV.fromBase64(rawIV);
    final encrypted = encrypt.Encrypted.fromBase64(rawEncrypted);

    final encryptedData = {
      'iv': iv,
      'enc': encrypted
    };

    final data = _encryptor.decryptData(encryptedData);
    if (data == null || data.isEmpty) {
      return [];
    }

    final List jsonList = jsonDecode(data);
    return jsonList.map(parseJson).toList();
  }

  Future<List<T>> loadActive() async {
    final items = await load();
    return items.where((item) => !item.isDeleted).toList();
  }

  Future<T?> find(String id) async {
    final items = await loadActive();
    return items.where((i) => i.id == id).firstOrNull;
  }

  Future<void> save(List<T> items) async {
    if (items.isEmpty) {
      await _file.writeAsString('');
      return;
    }

    final jsonString = jsonEncode(items.map((item) => item.toJson()).toList());
    final encryptedResult = _encryptor.encryptData(jsonString);

    final iv = encryptedResult['iv'] as encrypt.IV;
    final encrypted = encryptedResult['enc'] as encrypt.Encrypted;

    final dataToSave = '${iv.base64}${encrypted.base64}';

    await _file.writeAsString(dataToSave);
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
    final items = await load();
    if (id.isNotEmpty) {
      final item = items.firstWhere((item) => item.id == id);
      final index = items.indexOf(item);
      items[index] = item.copyWith(deletedAt: DateTime.now());
      await save(items);
    }
  }

  Future<void> cleanExpired() async {
    try {
      final items = await load();
      final count = items.length;
      final now = DateTime.now().toUtc();
      items.removeWhere(
        (item) =>
            item.isDeleted && now.difference(item.deletedAt!) > _deleteTimeout,
      );
      final newCount = items.length;
      if (newCount != count) {
        await save(items);
      }
    } catch (e) {
      AppLogger.error('Clean expired for <$T> error: $e');
    }
  }

  Future<void> clear() async {
    if (await _file.exists()) {
      await _file.delete();
    }
  }

  Future<String> _readFile() async {
    if (!await _file.exists()) {
      return '';
    }
    return await _file.readAsString();
  }

  T parseJson(dynamic json);
}
