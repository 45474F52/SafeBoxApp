import 'dart:typed_data';

import 'package:bip39/bip39.dart' as bip39;
import 'package:convert/convert.dart';
import 'package:safebox/core/crypto/recovery_crypto.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';

import 'shamir_secret_sharing.dart';

final class RecoveryCryptoImpl implements RecoveryCrypto {
  const RecoveryCryptoImpl();

  @override
  Future<Sensitive<String>> generateMnemonic() async {
    final mnemonic = bip39.generateMnemonic(strength: 128);
    return Sensitive<String>(mnemonic);
  }

  @override
  Future<bool> validateMnemonic(Sensitive<String> mnemonic) async {
    try {
      return bip39.validateMnemonic(mnemonic.value);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<VaultKey> deriveKeyFromMnemonic(Sensitive<String> mnemonic) async {
    if (!await validateMnemonic(mnemonic)) {
      throw AuthException('recovery_invalid_mnemonic');
    }

    Uint8List seed;

    try {
      seed = bip39.mnemonicToSeed(mnemonic.value);
    } catch (_) {
      throw AuthException('recovery_invalid_mnemonic');
    }

    final keyBytes = Uint8List(32)..setRange(0, 32, seed);
    seed.fillRange(0, seed.length, 0);

    final key = VaultKey(keyBytes);
    keyBytes.fillRange(0, keyBytes.length, 0);

    return key;
  }

  @override
  Future<List<Sensitive<String>>> splitKey(
    VaultKey key, {
    required int total,
    required int threshold,
  }) async {
    if (threshold < 2 || total < threshold) {
      throw VaultException('recovery_invalid_shamir_params');
    }

    final secret = hex.encode(key.bytes);
    final shamir = ShamirSecretSharing(
      threshold: threshold,
      totalShares: total,
    );

    final rawShares = shamir.split(secret);

    if (rawShares.length != total) {
      throw VaultException('recovery_split_failed');
    }

    return rawShares
        .map((share) => Sensitive<String>(share))
        .toList(growable: false);
  }

  @override
  Future<VaultKey> combineShares(List<Sensitive<String>> shares) async {
    if (shares.isEmpty) {
      throw AuthException('recovery_insufficient_shares');
    }

    final rawShares = shares
        .map((share) => share.value)
        .toList(growable: false);

    final threshold = ShamirSecretSharing.extractThreshold(rawShares.first);

    if (threshold == null) {
      throw AuthException('recovery_corrupt_shares');
    }

    if (rawShares.length < threshold) {
      throw AuthException('recovery_insufficient_shares');
    }

    final secretHex = ShamirSecretSharing.combine(rawShares);

    if (secretHex == null || secretHex.length != 64) {
      throw AuthException('recovery_corrupt_shares');
    }

    List<int> decoded;

    try {
      decoded = hex.decode(secretHex);
    } catch (_) {
      throw AuthException('recovery_corrupt_shares');
    }

    if (decoded.length != 32) {
      throw AuthException('recovery_corrupt_shares');
    }

    final keyBytes = Uint8List.fromList(decoded);
    final key = VaultKey(keyBytes);

    keyBytes.fillRange(0, keyBytes.length, 0);

    return key;
  }
}
