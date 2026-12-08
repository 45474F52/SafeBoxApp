import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/export.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/export_import/password_archive_dto.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/export_import/encrypted_archive_writer.dart';

typedef _SealArgs = ({
  Uint8List plain,
  Uint8List password,
  Uint8List salt,
  Uint8List nonce,
});

final Uint8List _aad = Uint8List.fromList(utf8.encode('safebox-archive-v1'));

Uint8List _sealWorker(_SealArgs args) {
  final key = PBKDF2(
    HMAC(sha256),
    EncryptedArchiveWriterImpl.iterations,
    salt: args.salt,
    keyLength: 32,
  ).convert(args.password).bytes;

  try {
    final cipher = GCMBlockCipher(AESEngine())
      ..init(true, AEADParameters(KeyParameter(key), 128, args.nonce, _aad));
    return cipher.process(args.plain);
  } finally {
    key.fillRange(0, key.length, 0);
    args.plain.fillRange(0, args.plain.length, 0);
    args.password.fillRange(0, args.password.length, 0);
  }
}

/// Формат .zip:
///   metadata.json    — plain, без секретов
///   vault.json.enc   — 'SBX1' | salt(16) | nonce(12) | AES-256-GCM(ct||tag)
final class EncryptedArchiveWriterImpl implements EncryptedArchiveWriter {
  const EncryptedArchiveWriterImpl();

  static const int iterations = 100000;
  static const int _saltLength = 16;
  static const int _nonceLength = 12;
  static const List<int> _magic = [0x53, 0x42, 0x58, 0x31]; // SBX1
  static const String _entryName = 'vault.json.enc';

  @override
  Future<Uint8List> build({
    required List<PasswordItem> items,
    required String password,
  }) async {
    final createdAt = DateTime.now().toUtc();
    Uint8List? plain;
    Uint8List? passwordBytes;
    Uint8List? payload;

    try {
      final document = jsonEncode({
        'format': 'safebox-passwords',
        'version': 1,
        'exportedAt': createdAt.toIso8601String(),
        'count': items.length,
        'items': [for (final item in items) PasswordArchiveDto(item).toJson()],
      });
      plain = Uint8List.fromList(utf8.encode(document));
      passwordBytes = Uint8List.fromList(utf8.encode(password));

      final salt = _randomBytes(_saltLength);
      final nonce = _randomBytes(_nonceLength);

      final sealed = await Isolate.run(
        () => _sealWorker((
          plain: plain!,
          password: passwordBytes!,
          salt: salt,
          nonce: nonce,
        )),
      );

      payload =
          Uint8List(_magic.length + salt.length + nonce.length + sealed.length)
            ..setRange(0, _magic.length, _magic)
            ..setRange(_magic.length, _magic.length + salt.length, salt)
            ..setRange(
              _magic.length + salt.length,
              _magic.length + salt.length + nonce.length,
              nonce,
            )
            ..setRange(
              _magic.length + salt.length + nonce.length,
              _magic.length + salt.length + nonce.length + sealed.length,
              sealed,
            );
      sealed.fillRange(0, sealed.length, 0);

      final metadata = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'format': 'safebox-encrypted-archive',
            'version': 1,
            'container': 'zip-aes256',
            'createdAt': createdAt.toIso8601String(),
            'kdf': 'pbkdf2-sha256',
            'iterations': iterations,
            'cipher': 'aes-256-gcm',
            'entry': _entryName,
            'count': items.length,
          }),
        ),
      );

      final archive = Archive()
        ..addFile(ArchiveFile('metadata.json', metadata.length, metadata))
        ..addFile(ArchiveFile(_entryName, payload.length, payload));

      // Контейнер тоже под паролем: архиватор не отдаст содержимое.
      // Внутренний AES-GCM остаётся: у zip-AES проверка пароля 2-байтовая,
      // реальная аутентификация — наш GCM-тег.
      return Uint8List.fromList(ZipEncoder(password: password).encode(archive));
    } catch (e) {
      AppLogger.error('Archive build failed (${e.runtimeType})');
      throw VaultException('archive build failed');
    } finally {
      plain?.fillRange(0, plain.length, 0);
      passwordBytes?.fillRange(0, passwordBytes.length, 0);
      payload?.fillRange(0, payload.length, 0);
    }
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = random.nextInt(256);
    }
    return out;
  }
}
