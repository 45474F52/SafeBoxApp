import 'package:encrypt/encrypt.dart' as encrypt;

final class Encryptor {
  final encrypt.Key _key;

  Encryptor(this._key);

  Map<String, dynamic> encryptData(String data) {
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(
      encrypt.AES(_key, mode: encrypt.AESMode.gcm),
    );

    final encrypted = encrypter.encrypt(data, iv: iv);

    return {
      'iv': iv,
      'enc': encrypted
    };
  }

  String? decryptData(Map<String, dynamic> data) {
    final iv = data['iv'] as encrypt.IV;
    final encrypted = data['enc'] as encrypt.Encrypted;

    final encrypter = encrypt.Encrypter(
      encrypt.AES(_key, mode: encrypt.AESMode.gcm)
    );

    return encrypter.decrypt(encrypted, iv: iv);
  }
}
