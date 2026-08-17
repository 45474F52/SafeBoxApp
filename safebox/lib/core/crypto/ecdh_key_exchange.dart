import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

final class EcdhKeyPair {
  const EcdhKeyPair({
    required this.privateKey,
    required this.publicKeyBytes,
  });

  final ECPrivateKey privateKey;
  final Uint8List publicKeyBytes;

  String get publicKeyBase64 => base64Encode(publicKeyBytes);
}

final class EcdhKeyExchange {
  EcdhKeyExchange() : _domain = ECDomainParameters('secp256r1');

  final ECDomainParameters _domain;

  EcdhKeyPair generateKeyPair() {
    final generator = ECKeyGenerator();

    generator.init(
      ParametersWithRandom(
        ECKeyGeneratorParameters(_domain),
        _secureRandom(),
      ),
    );

    final pair = generator.generateKeyPair();

    final publicKey = pair.publicKey as ECPublicKey;
    final privateKey = pair.privateKey as ECPrivateKey;

    return EcdhKeyPair(
      privateKey: privateKey,
      publicKeyBytes: publicKey.Q!.getEncoded(false),
    );
  }

  ECPublicKey decodePublicKey(String base64Key) {
    final bytes = base64Decode(base64Key);
    final point = _domain.curve.decodePoint(bytes);

    if (point == null) {
      throw ArgumentError('Invalid EC public key');
    }

    return ECPublicKey(point, _domain);
  }

  Uint8List deriveSessionKey({
    required ECPrivateKey privateKey,
    required ECPublicKey remotePublicKey,
    Uint8List? info,
  }) {
    final agreement = ECDHBasicAgreement()
      ..init(PrivateKeyParameter(privateKey) as ECPrivateKey);

    final sharedSecret = _bigIntToBytes(
      agreement.calculateAgreement(
        PublicKeyParameter(remotePublicKey) as ECPublicKey,
      ),
      32,
    );

    final hkdf = HKDFKeyDerivator(SHA256Digest())
      ..init(
        HkdfParameters(
          sharedSecret,
          32,
          info ?? Uint8List.fromList(utf8.encode('safebox-sync-session-key-v1')),
        ),
      );

    return hkdf.process(Uint8List(0));
  }

  SecureRandom _secureRandom() {
    final random = Random.secure();

    final seed = Uint8List.fromList(
      List.generate(32, (_) => random.nextInt(256)),
    );

    return SecureRandom('Fortuna')..seed(KeyParameter(seed));
  }

  Uint8List _bigIntToBytes(BigInt number, int length) {
    final result = Uint8List(length);

    var value = number;

    for (var i = length - 1; i >= i; i--) {
      result[i] = (value & BigInt.from(0xff)).toInt();
      value = value >> 8;
    }

    return result;
  }
}