import 'dart:typed_data';

import 'package:safebox/core/crypto/vault_cipher.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/logging/perf_probe.dart';

/// Debug-декоратор для baseline-замера. В bindings подменяет AesGcmVaultCipher.
/// После подтверждения доминанта снять.
final class ProfilingVaultCipher implements VaultCipher {
  ProfilingVaultCipher({required VaultCipher inner}) : _inner = inner;

  final VaultCipher _inner;

  @override
  Future<String> encrypt(
    String plaintext, {
    required VaultKey key,
    required String purpose,
  }) async {
    final probe = PerfProbe.start('cipher.encrypt <$purpose>');
    try {
      return await _inner.encrypt(plaintext, key: key, purpose: purpose);
    } finally {
      probe?.stop({'chars': plaintext.length});
    }
  }

  @override
  Future<String> decrypt(
    String raw, {
    required VaultKey key,
    required String purpose,
  }) async {
    final probe = PerfProbe.start('cipher.decrypt <$purpose>');
    try {
      return await _inner.decrypt(raw, key: key, purpose: purpose);
    } finally {
      probe?.stop({'chars': raw.length});
    }
  }

  @override
  Future<List<String>> encryptBatch(
    List<Uint8List> plaintexts, {
    required VaultKey key,
    required String purpose,
  }) async {
    final probe = PerfProbe.start('cipher.encryptBatch <$purpose>');
    try {
      return await _inner.encryptBatch(plaintexts, key: key, purpose: purpose);
    } finally {
      probe?.stop({'blocks': plaintexts.length});
    }
  }

  @override
  Future<List<Uint8List>> decryptBatch(
    List<String> payloads, {
    required VaultKey key,
    required String purpose,
  }) async {
    final probe = PerfProbe.start('cipher.decryptBatch <$purpose>');
    try {
      return await _inner.decryptBatch(payloads, key: key, purpose: purpose);
    } finally {
      probe?.stop({'blocks': payloads.length});
    }
  }
}
