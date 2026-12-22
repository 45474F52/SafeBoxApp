import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/logging/perf_probe.dart';
import 'package:safebox/data/storage/vault_container.dart';

/// Ключ текущей сессии. null = vault заблокирован.
typedef VaultKeyGetter = VaultKey? Function();

/// Plaintext-запись для записи в контейнер.
typedef VaultEntryFrame = ({String id, String json});

/// Ciphertext-фрейм (rekey).
typedef VaultRawFrame = ({String id, String payload});

/// Результат read-only диагностики (integrity).
enum VaultContainerCheck {
  locked,
  missing,
  empty,
  ok,
  backupOk,
  corrupt,
  readFailed,
}

/// Зашифрованный контейнер vault: per-entry frames + manifest.
/// Мутация шифрует только delta; неизменённые фреймы берутся из кэша.
/// Atomic write: tmp → (current → bak) → rename. Чтение: current → bak.
/// JSON/DTO — не его зона; оперирует per-entry JSON-строками и байтами.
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

  static final GZipCodec _gzip = GZipCodec(level: 4);

  final String purpose;
  final File _file;
  final VaultCipher _cipher;
  final VaultKeyGetter _keyGetter;

  /// Кэш ciphertext на сессию. id → (json, payload, hash).
  /// Plaintext json здесь — та же строка, что в кэше репозитория (identical),
  /// дублирования памяти нет. На lock сбрасывается clearCache().
  Map<String, _CachedFrame>? _frames;

  File get _bak => File('${_file.path}.bak');
  File get _tmp => File('${_file.path}.tmp');
  File get _staged => File('${_file.path}.new');

  bool get isLocked => _keyGetter() == null;

  void clearCache() => _frames = null;

  /// Полная загрузка: per-entry JSON в порядке файла.
  /// null = первый запуск / пустой файл. current битый + bak валиден →
  /// warning + восстановление current. Оба биты → VaultException.
  Future<List<String>?> readEntries() async {
    final key = _keyGetter();
    if (key == null) return null;
    final probe = PerfProbe.start('vault.read <$purpose>');
    final current = await _readRawOrNull(_file);
    if (current != null && current.isNotEmpty) {
      try {
        final opened = await _open(current, key, updateCache: true);
        _frames = opened.cache;
        probe?.stop({'entries': opened.jsons.length, 'bytes': current.length});
        return opened.jsons;
      } on VaultException {
        AppLogger.warning(
          'Vault <$purpose>: current unreadable, trying backup',
        );
      }
    }
    final backup = await _readRawOrNull(_bak);
    if (backup != null && backup.isNotEmpty) {
      final opened = await _open(backup, key, updateCache: true);
      try {
        await _restoreCurrentRaw(backup);
        AppLogger.warning('Vault <$purpose>: restored from backup');
      } on StorageException {
        AppLogger.warning('Vault <$purpose>: backup ok, restore write failed');
      }
      _frames = opened.cache;
      probe?.stop({'entries': opened.jsons.length, 'from': 'bak'});
      return opened.jsons;
    }
    if (current == null || current.isEmpty) {
      _frames = {};
      probe?.stop({'entries': 0});
      return null;
    }
    throw VaultException('Vault <$purpose>: data is corrupt, no backup');
  }

  /// Запись полного следующего состояния. Шифруется только delta.
  /// Одна атомарная запись на операцию.
  Future<void> writeEntries(List<VaultEntryFrame> entries) async {
    final key = _keyGetter();
    if (key == null) {
      throw VaultException('Vault <$purpose>: write while locked');
    }
    final probe = PerfProbe.start('vault.write <$purpose>');
    if (_frames == null) await readEntries();
    final cache = _frames!;

    final seen = <String>{};
    final ordered = List<_CachedFrame?>.filled(entries.length, null);
    final newIndexes = <int>[];
    final newBlocks = <Uint8List>[];
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (!seen.add(entry.id)) {
        throw VaultException('Vault <$purpose>: duplicate frame id');
      }
      final cached = cache[entry.id];
      if (cached != null &&
          (identical(cached.json, entry.json) || cached.json == entry.json)) {
        ordered[i] = cached;
      } else {
        newIndexes.add(i);
        newBlocks.add(
          Uint8List.fromList(_gzip.encode(utf8.encode(entry.json))),
        );
      }
    }

    final List<String> encrypted;
    try {
      encrypted = await _cipher.encryptBatch(
        newBlocks,
        key: key,
        purpose: purpose,
      );
    } catch (e) {
      AppLogger.error('Vault <$purpose>: encrypt failed (${e.runtimeType})');
      throw VaultException('Vault <$purpose>: encryption failed');
    }
    for (var i = 0; i < newIndexes.length; i++) {
      final index = newIndexes[i];
      final payload = encrypted[i];
      ordered[index] = _CachedFrame(
        json: entries[index].json,
        payload: payload,
        hash: VaultContainer.frameHash(
          entries[index].id,
          Uint8List.fromList(utf8.encode(payload)),
        ),
      );
    }

    final frames = <({String id, String payload})>[];
    final hashes = <Uint8List>[];
    final nextCache = <String, _CachedFrame>{};
    for (var i = 0; i < entries.length; i++) {
      final frame = ordered[i]!;
      frames.add((id: entries[i].id, payload: frame.payload));
      hashes.add(frame.hash);
      nextCache[entries[i].id] = frame;
    }

    final container = await _seal(frames, hashes, key);
    await _writeAtomicRaw(container);
    _frames = nextCache;
    probe?.stop({
      'entries': entries.length,
      'encrypted': newIndexes.length,
      'bytes': container.length,
    });
  }

  /// Ciphertext-фреймы current без расшифровки (rekey фаза 1).
  Future<List<VaultRawFrame>?> readRawFrames() async {
    final bytes = await _readRawOrNull(_file);
    if (bytes == null || bytes.isEmpty) return null;
    final parsed = VaultContainer.parse(bytes);
    return parsed.frames;
  }

  /// Rekey фаза 1: контейнер под newKey в .new. current/bak не трогаем.
  Future<void> stageReencrypted({
    required List<VaultRawFrame> frames,
    required VaultKey newKey,
  }) async {
    final hashes = [
      for (final frame in frames)
        VaultContainer.frameHash(
          frame.id,
          Uint8List.fromList(utf8.encode(frame.payload)),
        ),
    ];
    final container = await _seal(frames, hashes, newKey);
    try {
      await _staged.writeAsBytes(container, flush: true);
    } on FileSystemException {
      throw StorageException('Vault <$purpose>: staging failed');
    }
  }

  /// Верификация: current обязан читаться данным ключом (rollback rekey).
  Future<void> verifyReadable(VaultKey key) async {
    final bytes = await _readRawOrNull(_file);
    if (bytes == null || bytes.isEmpty) return;
    await _open(bytes, key, updateCache: false);
  }

  /// Read-only диагностика. Диск не меняет, кэш не трогает.
  Future<VaultContainerCheck> inspect() async {
    final key = _keyGetter();
    if (key == null) return VaultContainerCheck.locked;
    try {
      final current = await _readRawOrNull(_file);
      if (current == null) return VaultContainerCheck.missing;
      if (current.isEmpty) return VaultContainerCheck.empty;
      try {
        await _open(current, key, updateCache: false);
        return VaultContainerCheck.ok;
      } on VaultException {
        final backup = await _readRawOrNull(_bak);
        if (backup != null && backup.isNotEmpty) {
          try {
            await _open(backup, key, updateCache: false);
            return VaultContainerCheck.backupOk;
          } on VaultException {
            return VaultContainerCheck.corrupt;
          }
        }
        return VaultContainerCheck.corrupt;
      }
    } on StorageException {
      return VaultContainerCheck.readFailed;
    } catch (e) {
      AppLogger.error('Vault <$purpose>: inspect failed (${e.runtimeType})');
      return VaultContainerCheck.readFailed;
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

  /// Cleanup после crash: .tmp и .new.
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
    _frames = null;
  }

  /// Удалить .bak после смены мастера.
  Future<void> discardBackup() async {
    try {
      if (await _bak.exists()) await _bak.delete();
    } catch (e) {
      AppLogger.warning(
        'Vault <$purpose>: backup purge failed (${e.runtimeType})',
      );
    }
  }

  // --- internals ---

  Future<_Opened> _open(
    Uint8List bytes,
    VaultKey key, {
    required bool updateCache,
  }) async {
    final parsed = VaultContainer.parse(bytes);
    final manifestPlain = await _cipher.decrypt(
      parsed.manifest,
      key: key,
      purpose: purpose,
    );
    final manifest = VaultContainer.parseManifest(manifestPlain);
    if (manifest.count != parsed.frames.length) {
      throw VaultException('Vault <$purpose>: manifest count mismatch');
    }
    final hashes = [
      for (final frame in parsed.frames)
        VaultContainer.frameHash(
          frame.id,
          Uint8List.fromList(utf8.encode(frame.payload)),
        ),
    ];
    if (VaultContainer.rootHash(hashes) != manifest.root) {
      throw VaultException('Vault <$purpose>: container integrity failed');
    }
    final plains = await _cipher.decryptBatch(
      parsed.frames.map((f) => f.payload).toList(growable: false),
      key: key,
      purpose: purpose,
    );
    final jsons = <String>[];
    final cache = <String, _CachedFrame>{};
    for (var i = 0; i < plains.length; i++) {
      final String json;
      try {
        json = utf8.decode(_gzip.decode(plains[i]));
      } catch (_) {
        throw VaultException('Vault <$purpose>: frame decompress failed');
      }
      jsons.add(json);
      if (updateCache) {
        final id = parsed.frames[i].id;
        if (cache.containsKey(id)) {
          throw VaultException('Vault <$purpose>: duplicate frame id');
        }
        cache[id] = _CachedFrame(
          json: json,
          payload: parsed.frames[i].payload,
          hash: hashes[i],
        );
      }
    }
    return _Opened(jsons, cache);
  }

  Future<Uint8List> _seal(
    List<({String id, String payload})> frames,
    List<Uint8List> hashes,
    VaultKey key,
  ) async {
    final manifestPlain = VaultContainer.manifestJson(
      count: frames.length,
      root: VaultContainer.rootHash(hashes),
    );
    final String manifestPayload;
    try {
      manifestPayload = await _cipher.encrypt(
        manifestPlain,
        key: key,
        purpose: purpose,
      );
    } catch (e) {
      AppLogger.error(
        'Vault <$purpose>: manifest encrypt failed (${e.runtimeType})',
      );
      throw VaultException('Vault <$purpose>: encryption failed');
    }
    return VaultContainer.build(
      frames: frames,
      manifestPayload: manifestPayload,
    );
  }

  Future<Uint8List?> _readRawOrNull(File file) async {
    try {
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } on FileSystemException catch (e) {
      AppLogger.error(
        'Vault <$purpose>: read failed (${e.osError?.errorCode})',
      );
      throw StorageException('Vault <$purpose>: read failed');
    }
  }

  /// Логика StorageBase: tmp(flush) → current→bak → tmp→current → chmod.
  Future<void> _writeAtomicRaw(Uint8List data) async {
    try {
      final tmp = _tmp;
      await tmp.writeAsBytes(data, flush: true);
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
  /// current в этот момент битый, валидный .bak остаётся нетронутым.
  Future<void> _restoreCurrentRaw(Uint8List data) async {
    try {
      final tmp = _tmp;
      await tmp.writeAsBytes(data, flush: true);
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

final class _CachedFrame {
  const _CachedFrame({
    required this.json,
    required this.payload,
    required this.hash,
  });

  final String json;
  final String payload;
  final Uint8List hash;
}

final class _Opened {
  const _Opened(this.jsons, this.cache);

  final List<String> jsons;
  final Map<String, _CachedFrame> cache;
}
