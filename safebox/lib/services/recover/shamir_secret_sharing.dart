import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:pointycastle/export.dart';
import 'package:safebox/models/data_types/bigint_point.dart';

final class ShamirSecretSharing {
  final int threshold;
  final int totalShares;

  const ShamirSecretSharing({
    required this.threshold,
    required this.totalShares,
  });

  /// Большое простое число (2^521 - 1, безопасная длина для секретов)
  static final BigInt _prime = BigInt.parse(
    '6864797660130609714981900799081393217269435300143305409394463459185543183397656052122559640661454554977296311391480858037121987999716643812574028291115057151',
  );

  List<String> split(String secret) {
    final secretBytes = utf8.encode(secret);

    final random = FortunaRandom()
      ..seed(
        KeyParameter(
          Uint8List.fromList(
            List.generate(32, (_) => Random.secure().nextInt(256)),
          ),
        ),
      );

    final secretInt = BigInt.parse(hex.encode(secretBytes), radix: 16);

    final coefficients = List<BigInt>.generate(
      threshold - 1,
      (_) => _randomBigInt(random),
    );

    final shares = <String>[];
    for (int i = 1; i <= totalShares; i++) {
      final x = BigInt.from(i);
      var y = secretInt;

      for (int j = 0; j < coefficients.length; j++) {
        y = (y + coefficients[j] * _modPow(x, j + 1, _prime)) % _prime;
      }

      shares.add('$i:${y.toRadixString(16)}');
    }

    return shares;
  }

  String? combine(List<String> shares) {
    if (shares.length < threshold) {
      return null;
    }

    final points = shares.map((share) {
      final parts = share.split(':');
      return BigIntPoint(
        BigInt.from(int.parse(parts[0])),
        BigInt.parse(parts[1], radix: 16),
      );
    }).toList();

    BigInt secret = BigInt.zero;

    for (int i = 0; i < points.length; i++) {
      BigInt numerator = BigInt.one;
      BigInt denominator = BigInt.one;

      for (int j = 0; j < points.length; j++) {
        if (i != j) {
          numerator = (numerator * (-points[j].x)) % _prime;
          denominator = (denominator * (points[i].x - points[j].x)) % _prime;
        }
      }

      final lagrange = points[i].y * numerator % _prime;
      final modInverse = _modInverse(denominator, _prime);
      final term = (lagrange * modInverse) % _prime;

      secret = (secret + term) % _prime;
    }

    try {
      final hexValue = secret.toRadixString(16);
      final hexPadded = hexValue.length.isEven ? hexValue : '0$hexValue';
      final bytes = hex.decode(hexPadded);
      final trimmedBytes = _trimLeadingZeros(bytes);
      return utf8.decode(trimmedBytes);
    } catch (e) {
      return null;
    }
  }

  BigInt _randomBigInt(FortunaRandom random) {
    final bytesLength = (_prime.bitLength + 7) ~/ 8;
    Uint8List rndBytes;
    BigInt rnd;

    do {
      rndBytes = Uint8List(bytesLength);
      for (int i = 0; i < bytesLength; i++) {
        rndBytes[i] = random.nextUint8();
      }
      rnd = BigInt.parse(hex.encode(rndBytes), radix: 16);
    } while (rnd >= _prime);

    return rnd;
  }

  BigInt _modPow(BigInt base, int exponent, BigInt modulus) {
    BigInt result = BigInt.one;
    BigInt b = base % modulus;
    int e = exponent;

    while (e > 0) {
      if (e.isOdd) {
        result = (result * b) % modulus;
      }
      b = (b * b) % modulus;
      e >>= 1;
    }
    return result;
  }

  BigInt _modInverse(BigInt a, BigInt m) {
    BigInt m0 = m;
    BigInt y = BigInt.zero;
    BigInt x = BigInt.one;

    if (m == BigInt.one) return BigInt.zero;

    BigInt aMod = a % m;
    while (aMod > BigInt.one) {
      BigInt q = aMod ~/ m;
      BigInt t = m;
      m = aMod % m;
      aMod = t;
      t = y;
      y = x - q * y;
      x = t;
    }

    if (x < BigInt.zero) x = x + m0;
    return x;
  }

  List<int> _trimLeadingZeros(List<int> bytes) {
    int i = 0;
    while (i < bytes.length && bytes[i] == 0) {
      i++;
    }
    return bytes.sublist(i);
  }
}
