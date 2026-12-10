import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart' hide ArchiveFormat;
import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/export.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/export_import/archive_format.dart';
import 'package:safebox/data/mappers/bank_card_dto.dart';
import 'package:safebox/data/mappers/identity_dto.dart';
import 'package:safebox/data/mappers/otp_account_dto.dart';
import 'package:safebox/data/mappers/password_item_dto.dart';
import 'package:safebox/data/mappers/secure_note_dto.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/secure_note.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/export_import/encrypted_archive_writer.dart';

typedef _SealArgs = ({
  Uint8List plain,
  Uint8List password,
  Uint8List salt,
  Uint8List nonce,
});

Uint8List _sealWorker(_SealArgs args) {
  final key = PBKDF2(
    HMAC(sha256),
    ArchiveFormat.iterations,
    salt: args.salt,
    keyLength: 32,
  ).convert(args.password).bytes;
  try {
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        true,
        AEADParameters(KeyParameter(key), 128, args.nonce, ArchiveFormat.aad),
      );
    return cipher.process(args.plain);
  } finally {
    key.fillRange(0, key.length, 0);
    args.plain.fillRange(0, args.plain.length, 0);
    args.password.fillRange(0, args.password.length, 0);
  }
}

Map<String, dynamic> _itemJson(VaultEntityType type, VaultItem item) =>
    switch (type) {
      VaultEntityType.password => PasswordItemMapper.fromEntity(
        item as PasswordItem,
      ).toJson(),
      VaultEntityType.card => BankCardMapper.fromEntity(
        item as BankCard,
      ).toJson(),
      VaultEntityType.note => SecureNoteMapper.fromEntity(
        item as SecureNote,
      ).toJson(),
      VaultEntityType.identity => IdentityMapper.fromEntity(
        item as Identity,
      ).toJson(),
      VaultEntityType.otp => OtpAccountMapper.fromEntity(
        item as OtpAccount,
      ).toJson(),
    };

/// Формат .zip: metadata.json (plain) + vault.json.enc ('SBX1'|salt|nonce|GCM).
final class EncryptedArchiveWriterImpl implements EncryptedArchiveWriter {
  const EncryptedArchiveWriterImpl();

  @override
  Future<Uint8List> build({
    required VaultEntityType entityType,
    required List<VaultItem> items,
    required String password,
  }) async {
    final createdAt = DateTime.now().toUtc();
    Uint8List? plain;
    Uint8List? passwordBytes;
    Uint8List? payload;

    try {
      final document = jsonEncode({
        'format': ArchiveFormat.innerFormat,
        'version': ArchiveFormat.innerVersion,
        'entityType': entityType.name,
        'exportedAt': createdAt.toIso8601String(),
        'count': items.length,
        'items': [for (final item in items) _itemJson(entityType, item)],
      });
      plain = Uint8List.fromList(utf8.encode(document));
      passwordBytes = Uint8List.fromList(utf8.encode(password));

      final salt = _randomBytes(ArchiveFormat.saltLength);
      final nonce = _randomBytes(ArchiveFormat.nonceLength);

      final sealed = await Isolate.run(
        () => _sealWorker((
          plain: plain!,
          password: passwordBytes!,
          salt: salt,
          nonce: nonce,
        )),
      );

      final magicLength = ArchiveFormat.magic.length;
      payload =
          Uint8List(magicLength + salt.length + nonce.length + sealed.length)
            ..setRange(0, magicLength, ArchiveFormat.magic)
            ..setRange(magicLength, magicLength + salt.length, salt)
            ..setRange(
              magicLength + salt.length,
              magicLength + salt.length + nonce.length,
              nonce,
            )
            ..setRange(
              magicLength + salt.length + nonce.length,
              magicLength + salt.length + nonce.length + sealed.length,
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
            'iterations': ArchiveFormat.iterations,
            'cipher': 'aes-256-gcm',
            'entry': ArchiveFormat.entryName,
            'entityType': entityType.name,
            'count': items.length,
          }),
        ),
      );

      final zip = Archive()
        ..addFile(
          ArchiveFile(ArchiveFormat.metadataEntry, metadata.length, metadata),
        )
        ..addFile(
          ArchiveFile(ArchiveFormat.entryName, payload.length, payload),
        );

      return Uint8List.fromList(ZipEncoder(password: password).encode(zip));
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
