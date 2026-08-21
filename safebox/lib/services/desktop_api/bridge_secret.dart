import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

abstract final class BridgeSecret {
  static String? _value;

  static String? get current => _value;

  static String generate() {
    final random = Random.secure();

    final bytes = Uint8List.fromList(
      List.generate(32, (_) => random.nextInt(256)),
    );

    _value = base64UrlEncode(bytes);

    return _value!;
  }

  static bool verify(String? provided) {
    final expected = _value;

    if (expected == null || provided == null) {
      return false;
    }

    return _constantTimeEquals(provided, expected);
  }

  static void clear() {
    _value = null;
  }

  static bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);

    if (aBytes.length != bBytes.length) return false;

    var result = 0;

    for (var i = 0; i < aBytes.length; i++) {
      result |= aBytes[i] ^ bBytes[i];
    }

    return result == 0;
  }
}