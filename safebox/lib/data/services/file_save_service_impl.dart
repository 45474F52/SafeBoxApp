import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/services/file_save_service.dart';
import 'package:safebox/core/utils/mime_type_converter.dart';

final class FileSaveServiceImpl implements FileSaveService {
  @override
  Future<bool> saveFile({
    required String suggestedName,
    required String extension,
    required Uint8List bytes,
  }) async {
    try {
      final path = await FilePickerPlatform.instance.saveFile(
        fileName: '$suggestedName.$extension',
        bytes: bytes,
        mimeType: MimeTypeConverter.fromExtensionOrDefault(extension),
      );
      return path != null;
    } catch (e) {
      AppLogger.error('File save failed (${e.runtimeType})');
      throw const StorageException('file save failed');
    }
  }
}
