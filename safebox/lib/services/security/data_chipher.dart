import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart';

final class DataChipher {
  late final String _publicKey;
  String? remotePublicKey;

  String get publicKey => _publicKey;

  DataChipher() {
    _publicKey = _generateSecureKey();
  }
  
  String _generateSecureKey() {
    final random = Random.secure();
    final values = List.generate(32, (i) => random.nextInt(256));
    return base64UrlEncode(values).substring(0, 32);
  }

  Map<String, String> encrypt(Uint8List data) {
    final key = Key.fromUtf8(_publicKey);
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(key));
    final encrypted = encrypter.encryptBytes(data, iv: iv);
    return {
      'data': encrypted.base64,
      'iv': iv.base64,
    };
  }

  Uint8List decrypt(String base64Data, String base64Iv) {
    final key = Key.fromUtf8(remotePublicKey!);
    final iv = IV.fromBase64(base64Iv);
    final encrypter = Encrypter(AES(key));
    final decrypted = encrypter.decryptBytes(Encrypted.fromBase64(base64Data), iv: iv);
    return Uint8List.fromList(decrypted);
  }
}