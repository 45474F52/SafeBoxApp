import 'dart:convert';
import 'dart:typed_data';

import 'package:safebox/core/errors/vault_error.dart';

final class VaultEnvelope {
  static const int currentVersion = 1;

  const VaultEnvelope({
    required this.version,
    required this.iv,
    required this.ciphertext,
  });

  final int version;
  final Uint8List iv;
  final Uint8List ciphertext;

  String encode() {
    final builder = BytesBuilder()
      ..addByte(version)
      ..addByte(iv.length)
      ..add(iv)
      ..add(ciphertext);

    return base64Encode(builder.toBytes());
  }

  static VaultEnvelope decode(String raw) {
    final bytes = base64Decode(raw);

    if (bytes.length < 3) {
      throw const VaultCorruptedException('Envelope too short');
    }

    final version = bytes[0];
    final ivLength = bytes[1];

    if (version != currentVersion) {
      throw VaultCorruptedException('Unknown envelope version: $version');
    }

    if (bytes.length < 2 + ivLength) {
      throw const VaultCorruptedException('Envelope truncated');
    }

    return VaultEnvelope(
      version: version,
      iv: bytes.sublist(2, 2 + ivLength),
      ciphertext: bytes.sublist(2 + ivLength),
    );
  }

  static bool looksLikeV1(String raw) {
    try {
      final bytes = base64Decode(raw);

      return bytes.length > 2 &&
          bytes[0] == currentVersion &&
          bytes[1] == 12;
    } catch (_) {
      return false;
    }
  }
}