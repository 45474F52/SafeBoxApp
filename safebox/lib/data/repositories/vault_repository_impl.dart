import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';

/// Оркестрация всех purpose: прогрев, rekey, lock/reset.
final class VaultRepositoryImpl implements VaultRepository {
  VaultRepositoryImpl({
    required VaultCipher cipher,
    required List<VaultParticipant> participants,
  }) : _cipher = cipher,
       _participants = List.unmodifiable(participants);

  final VaultCipher _cipher;
  final List<VaultParticipant> _participants;

  @override
  Future<void> loadAllPurposes() async {
    try {
      for (final p in _participants) {
        await p.storage.cleanupTemp(); // crash-хвосты .tmp/.new
      }
      for (final p in _participants) {
        await p.warmUp();
      }
    } on VaultException {
      await clearAll(); // all-or-nothing
      rethrow;
    } on StorageException {
      await clearAll();
      rethrow;
    } catch (e) {
      await clearAll();
      AppLogger.error('Vault load failed (${e.runtimeType})');
      throw const VaultException('vault load failed');
    }
  }

  @override
  Future<void> reencryptAll({
    required VaultKey oldKey,
    required VaultKey newKey,
  }) async {
    final staged = <VaultParticipant>[];
    final committed = <VaultParticipant>[];
    try {
      // Crash-хвосты прошлой ротации не должны попасть в commit.
      for (final p in _participants) {
        await p.storage.cleanupTemp();
      }
      // decrypt(old) → encrypt(new) пофреймово → .new.
      // current и .bak не тронуты. Manifest пересобирается под newKey.
      for (final p in _participants) {
        final s = p.storage;
        final frames = await s.readRawFrames();
        if (frames == null) continue;
        final plains = await _cipher.decryptBatch(
          frames.map((f) => f.payload).toList(growable: false),
          key: oldKey,
          purpose: s.purpose,
        );
        final next = await _cipher.encryptBatch(
          plains,
          key: newKey,
          purpose: s.purpose,
        );
        await s.stageReencrypted(
          frames: [
            for (var i = 0; i < frames.length; i++)
              (id: frames[i].id, payload: next[i]),
          ],
          newKey: newKey,
        );
        staged.add(p);
      }
      // commit только если ВСЕ файлы staged.
      for (final p in staged) {
        await p.storage.commitStaged();
        committed.add(p);
      }
      // Кэши прогреем заново уже под новым ключом.
      await clearAll();
    } catch (e) {
      for (final p in committed.reversed) {
        await p.storage.rollbackCommitted();
      }
      for (final p in _participants) {
        await p.storage.discardStaged();
      }
      await clearAll();
      if (e is VaultException || e is StorageException) rethrow;
      AppLogger.error('Vault rekey failed (${e.runtimeType})');
      throw const VaultException('reencryption failed');
    }
  }

  @override
  Future<void> clearAll() async {
    for (final p in _participants) {
      p.clearCache();
    }
  }

  @override
  Future<void> destroyAll() async {
    await clearAll();
    for (final p in _participants) {
      await p.storage.destroy();
    }
  }

  @override
  Future<void> rollbackReencryption({required VaultKey oldKey}) async {
    for (final p in _participants.reversed) {
      await p.storage.rollbackCommitted(); // best effort внутри
      await p.storage.discardStaged();
    }
    await clearAll();
    // Верификация: каждый current обязан читаться СТАРЫМ ключом.
    for (final p in _participants) {
      await p.storage.verifyReadable(oldKey);
    }
  }

  @override
  Future<void> purgeBackups() async {
    for (final p in _participants) {
      await p.storage.discardBackup();
    }
  }
}
