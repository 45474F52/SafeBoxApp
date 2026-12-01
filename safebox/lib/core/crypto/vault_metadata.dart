import 'dart:convert';
import 'dart:typed_data';

final class VaultMetadata {
  const VaultMetadata({
    required this.version,
    required this.kdf,
    required this.iterations,
    required this.salt,
    required this.verifier,
  });

  final int version;
  final String kdf;
  final int iterations;
  final Uint8List salt;
  final Uint8List verifier;

  Map<String, dynamic> toJson() => {
    'version': version,
    'kdf': kdf,
    'iterations': iterations,
    'salt': base64Encode(salt),
    'verifier': base64Encode(verifier),
  };

  factory VaultMetadata.fromJson(Map<String, dynamic> json) {
    return VaultMetadata(
      version: json['version'] as int,
      kdf: json['kdf'] as String,
      iterations: json['iterations'] as int,
      salt: base64Decode(json['salt'] as String),
      verifier: base64Decode(json['verifier'] as String),
    );
  }
}
