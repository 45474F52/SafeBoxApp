import 'dart:typed_data';

/// Сохранение файла через системный диалог. Плагины — только в data.
abstract interface class FileSaveService {
  /// true — сохранён, false — пользователь отменил.
  Future<bool> saveFile({
    required String suggestedName,
    required String extension,
    required Uint8List bytes,
  });
}
