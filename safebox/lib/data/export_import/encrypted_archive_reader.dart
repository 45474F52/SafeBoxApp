// lib/data/export_import/encrypted_archive_reader_impl.dart
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart' hide ArchiveFormat;
import 'package:hashlib/hashlib.dart';
import 'package:pointycastle/export.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/export_import/archive_format.dart';
import 'package:safebox/data/mappers/bank_card_dto.dart';
import 'package:safebox/data/mappers/identity_dto.dart';
import 'package:safebox/data/mappers/otp_account_dto.dart';
import 'package:safebox/data/mappers/password_item_dto.dart';
import 'package:safebox/data/mappers/secure_note_dto.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/export_import/encrypted_archive_reader.dart';

typedef _OpenArgs = ({
  Uint8List cipherText,
  Uint8List password,
  Uint8List salt,
  Uint8List nonce,
});

Uint8List _openWorker(_OpenArgs args) {
  final key = PBKDF2(
    HMAC(sha256),
    ArchiveFormat.iterations,
    salt: args.salt,
    keyLength: 32,
  ).convert(args.password).bytes;
  try {
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(KeyParameter(key), 128, args.nonce, ArchiveFormat.aad),
      );
    return cipher.process(args.cipherText);
  } finally {
    key.fillRange(0, key.length, 0);
    args.password.fillRange(0, args.password.length, 0);
  }
}

VaultItem _itemFromJson(VaultEntityType type, Map<String, dynamic> json) =>
    switch (type) {
      VaultEntityType.password => PasswordItemMapper.toEntity(
        PasswordItemDto.fromJson(json),
      ),
      VaultEntityType.card => BankCardMapper.toEntity(
        BankCardDto.fromJson(json),
      ),
      VaultEntityType.note => SecureNoteMapper.toEntity(
        SecureNoteDto.fromJson(json),
      ),
      VaultEntityType.identity => IdentityMapper.toEntity(
        IdentityDto.fromJson(json),
      ),
      VaultEntityType.otp => OtpAccountMapper.toEntity(
        OtpAccountDto.fromJson(json),
      ),
    };

final class EncryptedArchiveReaderImpl implements EncryptedArchiveReader {
  const EncryptedArchiveReaderImpl();

  @override
  Future<EncryptedArchiveReadResult> read({
    required Uint8List bytes,
    required String password,
  }) async {
    final Archive zip;
    try {
      zip = ZipDecoder().decodeBytes(bytes, password: password);
    } catch (e) {
      AppLogger.error('Archive unzip failed (${e.runtimeType})');
      throw AuthException('archive password incorrect');
    }

    ArchiveFile? entry;
    for (final file in zip.files) {
      if (file.name == ArchiveFormat.entryName) {
        entry = file;
        break;
      }
    }
    if (entry == null) throw VaultException('archive entry not found');

    final payload = Uint8List.fromList(entry.content as List<int>);
    final magicLength = ArchiveFormat.magic.length;
    final headerLength =
        magicLength + ArchiveFormat.saltLength + ArchiveFormat.nonceLength;
    if (payload.length <= headerLength) {
      throw VaultException('archive payload too short');
    }
    for (var i = 0; i < magicLength; i++) {
      if (payload[i] != ArchiveFormat.magic[i]) {
        throw VaultException('archive magic mismatch');
      }
    }

    final salt = Uint8List.sublistView(
      payload,
      magicLength,
      magicLength + ArchiveFormat.saltLength,
    );
    final nonce = Uint8List.sublistView(
      payload,
      magicLength + ArchiveFormat.saltLength,
      headerLength,
    );
    final cipherText = Uint8List.sublistView(payload, headerLength);
    final passwordBytes = Uint8List.fromList(utf8.encode(password));

    final Uint8List plain;
    try {
      plain = await Isolate.run(
        () => _openWorker((
          cipherText: cipherText,
          password: passwordBytes,
          salt: salt,
          nonce: nonce,
        )),
      );
    } on InvalidCipherTextException {
      throw AuthException('archive password incorrect');
    } catch (e) {
      AppLogger.error('Archive open failed (${e.runtimeType})');
      throw VaultException('archive decrypt failed');
    } finally {
      passwordBytes.fillRange(0, passwordBytes.length, 0);
    }

    try {
      final dynamic decoded = jsonDecode(utf8.decode(plain));
      return _parseDocument(decoded);
    } on FormatException {
      throw VaultException('archive document corrupt');
    } finally {
      plain.fillRange(0, plain.length, 0);
    }
  }

  EncryptedArchiveReadResult _parseDocument(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) {
      throw VaultException('archive document corrupt');
    }
    if (decoded['version'] != ArchiveFormat.innerVersion) {
      throw VaultException('unsupported archive version');
    }
    final errors = <String>[];
    final format = decoded['format'];

    if (format != ArchiveFormat.innerFormat) {
      throw VaultException('unsupported archive format');
    }

    final type = _parseType(decoded['entityType']);
    final parsed = _parseItems(decoded['items'], type, errors);
    return (
      total: parsed.seen,
      entityType: type,
      items: parsed.items,
      errors: errors,
    );
  }

  VaultEntityType _parseType(dynamic raw) {
    if (raw is String) {
      for (final type in VaultEntityType.values) {
        if (type.name == raw) return type;
      }
    }
    throw VaultException('unknown archive entity type');
  }

  ({List<VaultItem> items, int seen}) _parseItems(
    dynamic raw,
    VaultEntityType type,
    List<String> errors,
  ) {
    if (raw is! List) {
      if (raw != null) errors.add('items: not a list');
      return (items: <VaultItem>[], seen: 0);
    }
    final items = <VaultItem>[];
    for (var i = 0; i < raw.length; i++) {
      final entry = raw[i];
      if (entry is! Map<String, dynamic>) {
        errors.add('items[$i]: not an object');
        continue;
      }
      try {
        items.add(_itemFromJson(type, entry));
      } catch (e) {
        errors.add('items[$i]: invalid item (${e.runtimeType})');
      }
    }
    return (items: items, seen: raw.length);
  }
}
