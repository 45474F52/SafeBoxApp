import 'dart:typed_data';
import 'package:riverpod/riverpod.dart';

/// Сохранение файла через системный диалог. Плагины — только в data.
abstract interface class FileSaveService {
  /// true — сохранён, false — пользователь отменил.
  Future<bool> saveFile({
    required String suggestedName,
    required String extension,
    required Uint8List bytes,
  });
}

final fileSaveServiceProvider = Provider<FileSaveService>(
  (ref) => throw UnimplementedError(
    'FileSaveService: нужен override в app/providers',
  ),
);
