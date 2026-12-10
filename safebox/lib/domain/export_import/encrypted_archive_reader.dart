import 'dart:typed_data';

import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';

/// [total] — всего элементов (включая битые), [errors] — технические строки.
typedef EncryptedArchiveReadResult = ({
  int total,
  VaultEntityType entityType,
  List<VaultItem> items,
  List<String> errors,
});

/// Бросает AuthException (неверный пароль), VaultException (повреждён/формат).
abstract interface class EncryptedArchiveReader {
  Future<EncryptedArchiveReadResult> read({
    required Uint8List bytes,
    required String password,
  });
}

final encryptedArchiveReaderProvider = Provider<EncryptedArchiveReader>(
  (ref) => throw UnimplementedError(
    'EncryptedArchiveReader: нужен override в app/providers',
  ),
);
