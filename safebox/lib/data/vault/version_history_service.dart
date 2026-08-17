import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:pointycastle/export.dart';
import 'package:safebox/core/crypto/encryptor.dart';
import 'package:safebox/core/errors/vault_error.dart';
import 'package:safebox/domain/vault/history/change_type.dart';
import 'package:safebox/domain/vault/history/item_version.dart';
import 'package:safebox/core/utils/path_helper.dart';
import 'package:safebox/core/utils/system_file_extensions.dart';
import 'package:safebox/domain/vault/contracts/storable_item.dart';

final class VersionHistoryService<T extends StorableItem<T>> {
  final String _versionsPath;
  final String _deviceId;
  final Encryptor _encryptor;

  VersionHistoryService(
    this._versionsPath,
    this._deviceId,
    encrypt.Key masterKey,
  ) : _encryptor = Encryptor(_deriveHistoryKey(masterKey), purpose: 'history') {
    Directory(_versionsPath).createSync(recursive: true);
  }

  /// Ключ истории выводится отдельно от мастер-ключа,
  /// чтобы шифртексты истории нельзя было подставить в vault и наоборот.
  static encrypt.Key _deriveHistoryKey(encrypt.Key masterKey) {
    final hkdf = HKDFKeyDerivator(SHA256Digest());

    hkdf.init(
      HkdfParameters(
        masterKey.bytes,
        32,
        null,
        utf8.encode('safebox-history-key-v1'),
      ),
    );

    return encrypt.Key(hkdf.process(Uint8List(0)));
  }

  Future<Directory> get _versionsDir =>
      Directory(_versionsPath).createIfNotExists(recursive: true);

  /// Права на директорию + разовая миграция legacy-plaintext.
  Future<void> init() async {
    if (Platform.isLinux || Platform.isMacOS) {
      try {
        await Process.run('chmod', ['700', _versionsPath]);
      } catch (_) {}
    }

    await _migrateLegacyPlaintext();
  }

  Future<void> _migrateLegacyPlaintext() async {
    final dir = await _versionsDir;

    for (final file in dir.listSync().whereType<File>()) {
      try {
        final raw = await file.readAsString();

        if (raw.isEmpty) continue;

        final json = jsonDecode(raw);

        if (json is Map<String, dynamic>) {
          // Legacy-plaintext: шифруем на месте.
          await _writeEnvelope(file, raw);
        }
      } catch (_) {
        // Уже зашифровано или повреждено — пропускаем.
      }
    }
  }

  Future<void> saveVersion(
    T item, {
    ChangeType type = ChangeType.manual,
  }) async {
    final version = ItemVersion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      itemId: item.id,
      snapshot: item.toJson(),
      timestamp: DateTime.now(),
      deviceId: _deviceId,
      changeType: type,
    );

    final file = File(
      PathHelper.combine(_versionsPath, '${item.id}_${version.id}.json'),
    );

    await _writeEnvelope(file, jsonEncode(version.toJson()));
  }

  Future<void> _writeEnvelope(File file, String plainJson) async {
    await file.writeAsString(_encryptor.encryptString(plainJson));
  }

  Future<ItemVersion?> _readVersionFile(File file) async {
    try {
      final raw = await file.readAsString();

      if (raw.isEmpty) return null;

      // 1. v1 или legacy v0 — Encryptor понимает оба.
      try {
        final result = _encryptor.decryptString(raw);

        return ItemVersion.fromJson(jsonDecode(result.plaintext));
      } on VaultError {
        // Это вообще не наш шифртекст — пробуем plaintext ниже.
      }

      // 2. Дос-шаг-3 plaintext-снепшот.
      final legacy = ItemVersion.fromJson(jsonDecode(raw));

      await _writeEnvelope(file, raw);

      return legacy;
    } catch (_) {
      return null;
    }
  }

  Future<void> removeVersion(ItemVersion version) async {
    final file = File(
      PathHelper.combine(_versionsPath, '${version.itemId}_${version.id}.json'),
    );

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> clear() async {
    final dir = await _versionsDir;

    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  Future<List<ItemVersion>> getVersions(String itemId) async {
    final dir = await _versionsDir;

    // фикс бага с contains(): фильтруем по префиксу 'itemId_',
    // чтобы 'abc' не матчил 'abcd_...'.
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => f.uri.pathSegments.last.startsWith('${itemId}_'))
            .toList()
          ..sort(
            (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
          );

    final versions = <ItemVersion>[];

    for (final file in files) {
      final version = await _readVersionFile(file);

      if (version != null) {
        versions.add(version);
      }
    }

    return versions;
  }

  Future<List<ItemVersion>> getAllVersions() async {
    final dir = await _versionsDir;

    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));

    final versions = <ItemVersion>[];

    for (final file in files) {
      final version = await _readVersionFile(file);

      if (version != null) {
        versions.add(version);
      }
    }

    return versions;
  }

  List<ItemVersion> getLatestSessionChanges(List<ItemVersion> versions) {
    if (versions.isEmpty) return [];

    final latestTime = versions
        .map((e) => e.timestamp)
        .reduce((a, b) => a.isAfter(b) ? a : b);

    return versions
        .where((item) => _isEqualTimeStamps(item.timestamp, latestTime))
        .toList();
  }

  bool _isEqualTimeStamps(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day &&
        a.hour == b.hour &&
        a.minute == b.minute;
  }

  Future<T?> rollback(
    String itemId,
    String versionId,
    T Function(Map<String, dynamic>) factory,
  ) async {
    final versionFile = File(
      PathHelper.combine(_versionsPath, '${itemId}_$versionId.json'),
    );

    if (!await versionFile.exists()) return null;

    final version = await _readVersionFile(versionFile);

    if (version == null) return null;

    return factory(version.snapshot);
  }

  Future<void> trimVersions(String itemId, {int keep = 10}) async {
    final versions = await getVersions(itemId);

    if (versions.length <= keep) return;

    for (final version in versions.skip(keep)) {
      final file = File(
        PathHelper.combine(_versionsPath, '${itemId}_${version.id}.json'),
      );

      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
