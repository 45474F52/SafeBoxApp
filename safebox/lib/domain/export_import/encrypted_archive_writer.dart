import 'dart:typed_data';

import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/password_item.dart';

/// Порт зашифрованного архива. Крипто/JSON/zip — в data-адаптере.
abstract interface class EncryptedArchiveWriter {
  /// Готовые байты .zip. Бросает core/error при сбое.
  Future<Uint8List> build({
    required List<PasswordItem> items,
    required String password,
  });
}

final encryptedArchiveWriterProvider = Provider<EncryptedArchiveWriter>(
  (ref) => throw UnimplementedError(
    'EncryptedArchiveWriter: нужен override в app/providers',
  ),
);
