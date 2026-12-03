import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:pointycastle/export.dart';

final class ShamirSecretSharing {
  final int threshold;
  final int totalShares;

  const ShamirSecretSharing({
    required this.threshold,
    required this.totalShares,
  }) : assert(threshold >= 2, 'threshold must be >= 2'),
       assert(totalShares >= threshold, 'totalShares must be >= threshold');

  static final BigInt _prime = BigInt.parse(
    '6864797660130609714981900799081393217269435300143305409394463459185543183397656052122559640661454554977296311391480858037121987999716643812574028291115057151',
  );

  List<String> split(String secret) {
    if (secret.isEmpty) {
      throw FormatException('Empty secret');
    }

    final secretBytes = utf8.encode(secret);
    final secretHex = hex.encode(secretBytes);
    final secretInt = BigInt.parse(secretHex, radix: 16);

    if (secretInt >= _prime) {
      throw FormatException('Secret too large');
    }

    final random = _createRandom();
    final coefficients = List<BigInt>.generate(
      threshold - 1,
      (_) => _randomBigInt(random),
      growable: false,
    );

    final shares = <String>[];

    for (var i = 1; i <= totalShares; i++) {
      final x = BigInt.from(i);
      var y = secretInt;

      for (var j = 0; j < coefficients.length; j++) {
        y = (y + coefficients[j] * _modPow(x, j + 1, _prime)) % _prime;
      }

      shares.add('$threshold:$totalShares:$i:${y.toRadixString(16)}');
    }

    return shares;
  }

  static int? extractThreshold(String share) {
    final parts = share.split(':');
    if (parts.length != 4) return null;

    final threshold = int.tryParse(parts[0]);
    if (threshold == null || threshold < 2) return null;

    return threshold;
  }

  static String? combine(List<String> shares) {
    if (shares.isEmpty) return null;

    int? commonThreshold;
    int? commonTotal;

    final points = <_Point>[];
    final usedX = <BigInt>{};

    for (final share in shares) {
      final parts = share.split(':');
      if (parts.length != 4) return null;

      final threshold = int.tryParse(parts[0]);
      final total = int.tryParse(parts[1]);
      final xIndex = int.tryParse(parts[2]);

      if (threshold == null || total == null || xIndex == null) return null;
      if (threshold < 2 || total < threshold) return null;
      if (xIndex < 1 || xIndex > total) return null;

      BigInt y;
      try {
        y = BigInt.parse(parts[3], radix: 16);
      } catch (_) {
        return null;
      }

      if (y < BigInt.zero || y >= _prime) return null;

      commonThreshold ??= threshold;
      commonTotal ??= total;

      if (threshold != commonThreshold || total != commonTotal) return null;

      final x = BigInt.from(xIndex);
      if (!usedX.add(x)) return null;

      points.add(_Point(x, y));
    }

    final threshold = commonThreshold!;
    if (points.length < threshold) return null;

    points.sort((a, b) => a.x.compareTo(b.x));

    final usedPoints = points.take(threshold).toList(growable: false);

    BigInt secret = BigInt.zero;

    for (var i = 0; i < usedPoints.length; i++) {
      var numerator = BigInt.one;
      var denominator = BigInt.one;

      for (var j = 0; j < usedPoints.length; j++) {
        if (i == j) continue;

        numerator = (numerator * (-usedPoints[j].x)) % _prime;
        denominator =
            (denominator * (usedPoints[i].x - usedPoints[j].x)) % _prime;
      }

      if (denominator == BigInt.zero) return null;

      final inverse = denominator.modInverse(_prime);
      final term = ((usedPoints[i].y * numerator) % _prime * inverse) % _prime;

      secret = (secret + term) % _prime;
    }

    try {
      var hexValue = secret.toRadixString(16);

      if (hexValue.length.isOdd) {
        hexValue = '0$hexValue';
      }

      final bytes = hex.decode(hexValue);
      final trimmed = _trimLeadingZeros(bytes);

      return utf8.decode(trimmed);
    } catch (_) {
      return null;
    }
  }

  FortunaRandom _createRandom() {
    final seed = Uint8List(32);
    final random = Random.secure();

    for (var i = 0; i < seed.length; i++) {
      seed[i] = random.nextInt(256);
    }

    return FortunaRandom()..seed(KeyParameter(seed));
  }

  BigInt _randomBigInt(FortunaRandom random) {
    final bytesLength = (_prime.bitLength + 7) ~/ 8;

    Uint8List rndBytes;
    BigInt rnd;

    do {
      rndBytes = Uint8List(bytesLength);

      for (var i = 0; i < bytesLength; i++) {
        rndBytes[i] = random.nextUint8();
      }

      rnd = BigInt.parse(hex.encode(rndBytes), radix: 16);
    } while (rnd >= _prime);

    return rnd;
  }

  static BigInt _modPow(BigInt base, int exponent, BigInt modulus) {
    var result = BigInt.one;
    var b = base % modulus;
    var e = exponent;

    while (e > 0) {
      if (e.isOdd) {
        result = (result * b) % modulus;
      }

      b = (b * b) % modulus;
      e >>= 1;
    }

    return result;
  }

  static List<int> _trimLeadingZeros(List<int> bytes) {
    var i = 0;

    while (i < bytes.length && bytes[i] == 0) {
      i++;
    }

    return bytes.sublist(i);
  }
}

final class _Point {
  final BigInt x;
  final BigInt y;

  const _Point(this.x, this.y);
}
