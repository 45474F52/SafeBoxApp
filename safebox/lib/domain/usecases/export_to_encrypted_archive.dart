import 'dart:typed_data';

import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/export_import/encrypted_archive_writer.dart';

/// Инвариант: пустой экспорт запрещён. Пароль архива ≠ мастер-пароль,
/// проверяется только длина (валидация формы — в контроллере).
final class ExportToEncryptedArchive {
  const ExportToEncryptedArchive({required EncryptedArchiveWriter writer})
    : _writer = writer;

  static const int minPasswordLength = 8;

  final EncryptedArchiveWriter _writer;

  Future<Uint8List> call({
    required List<PasswordItem> items,
    required String password,
  }) {
    if (items.isEmpty) throw VaultException('nothing to export');
    if (password.length < minPasswordLength) {
      throw VaultException('archive password too short');
    }
    return _writer.build(items: items, password: password);
  }
}
