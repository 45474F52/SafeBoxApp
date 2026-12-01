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
      // Фаза 1: decrypt(old) → encrypt(new) → .new.
      // Сбой здесь: current и .bak не тронуты.
      for (final p in _participants) {
        final s = p.storage;
        final raw = await s.readRaw();
        if (raw == null || raw.isEmpty) continue;
        final plaintext = await _cipher.decrypt(
          raw,
          key: oldKey,
          purpose: s.purpose,
        );
        final next = await _cipher.encrypt(
          plaintext,
          key: newKey,
          purpose: s.purpose,
        );
        await s.stage(next);
        staged.add(p);
      }
      // Фаза 2: commit. IO-сбой — best-effort rollback из .bak.
      for (final p in staged) {
        await p.storage.commitStaged();
        committed.add(p);
      }
    } catch (e) {
      for (final p in committed.reversed) {
        await p.storage.rollbackCommitted();
      }
      for (final p in _participants) {
        await p.storage.discardStaged();
      }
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
}
