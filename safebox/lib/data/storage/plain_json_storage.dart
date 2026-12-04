import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Незашифрованный JSON-файл для UI-настроек (тема, язык, таймауты).
/// Секреты (пароли, ключи, мнемоники, shares) сюда писать ЗАПРЕЩЕНО.
/// Запись атомарная: tmp → bak → rename.
final class PlainJsonStorage {
  PlainJsonStorage({required this.fileName});

  static final _instance = Platform.environment['SAFEBOX_INSTANCE'] ?? '';

  final String fileName;
  File? _cached;

  Future<File> _file() async {
    final cached = _cached;
    if (cached != null) return cached;
    final dir = await getApplicationSupportDirectory();
    final name = _instance.isEmpty ? fileName : '${_instance}_$fileName';
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }
    return _cached = file;
  }

  Future<String?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    final content = await file.readAsString();
    return content.trim().isEmpty ? null : content;
  }

  Future<void> write(String content) async {
    final file = await _file();
    final tmp = File('${file.path}.tmp');
    final bak = File('${file.path}.bak');

    await tmp.writeAsString(content, flush: true);
    if (await file.exists()) {
      if (await bak.exists()) await bak.delete();
      await file.rename(bak.path);
    }
    await tmp.rename(file.path);
  }

  Future<void> delete() async {
    final file = await _file();
    if (await file.exists()) await file.delete();
  }
}
