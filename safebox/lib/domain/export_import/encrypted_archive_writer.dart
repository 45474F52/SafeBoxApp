import 'dart:typed_data';

import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';

abstract interface class EncryptedArchiveWriter {
  Future<Uint8List> build({
    required VaultEntityType entityType,
    required List<VaultItem> items,
    required String password,
  });
}
