import 'dart:convert';
import 'dart:typed_data';

final class VaultMetadata {
  const VaultMetadata({
    required this.version,
    required this.kdf,
    required this.iterations,
    required this.salt,
    required this.verifier,
    required this.encryptedVaultKey,
    required this.encryptedMnemonic,
  });

  final int version;
  final String kdf;
  final int iterations;
  final Uint8List salt;
  final Uint8List verifier;
  final String encryptedVaultKey;
  final String encryptedMnemonic;

  Map<String, dynamic> toJson() => {
    'version': version,
    'kdf': kdf,
    'iterations': iterations,
    'salt': base64Encode(salt),
    'verifier': base64Encode(verifier),
    'encryptedVaultKey': encryptedVaultKey,
    'encryptedMnemonic': encryptedMnemonic,
  };

  factory VaultMetadata.fromJson(Map<String, dynamic> json) => VaultMetadata(
    version: json['version'] as int,
    kdf: json['kdf'] as String,
    iterations: json['iterations'] as int,
    salt: Uint8List.fromList(base64Decode(json['salt'] as String)),
    verifier: Uint8List.fromList(base64Decode(json['verifier'] as String)),
    encryptedVaultKey: json['encryptedVaultKey'] as String,
    encryptedMnemonic: json['encryptedMnemonic'] as String,
  );
}
