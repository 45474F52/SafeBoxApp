import 'dart:typed_data';

import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:safebox/domain/export_import/encrypted_archive_writer.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';

/// Инвариант: пустой экспорт запрещён. Пароль архива ≠ мастер-пароль.
final class ExportToEncryptedArchive {
  const ExportToEncryptedArchive({
    required EncryptedArchiveWriter writer,
    required AuditLogRepository audit,
  }) : _writer = writer,
       _audit = audit;

  static const int minPasswordLength = 8;

  final EncryptedArchiveWriter _writer;
  final AuditLogRepository _audit;

  Future<Uint8List> call({
    required VaultEntityType entityType,
    required List<VaultItem> items,
    required String password,
  }) async {
    if (items.isEmpty) throw VaultException('nothing to export');
    if (password.length < minPasswordLength) {
      throw VaultException('archive password too short');
    }

    final bytes = await _writer.build(
      entityType: entityType,
      items: items,
      password: password,
    );

    await _audit.log(
      AuditEventType.backupCreated,
      details: 'type: ${entityType.name}, items: ${items.length}',
    );

    return bytes;
  }
}
