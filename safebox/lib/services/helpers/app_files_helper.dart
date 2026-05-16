import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:safebox/services/helpers/path_helper.dart';

abstract final class AppFilesHelper {
  static Future<Directory> get appDocsDir => getApplicationDocumentsDirectory();

  static Future<Directory> getVersionhistoryDir(String name) async {
    final docsDir = await appDocsDir;
    return Directory(PathHelper.combineAll([docsDir.path, 'SafeBox', name]));
  }

  static Future<File> initializeFile(String fileName) async {
    final appDir = await appDocsDir;
    final resultingDir = PathHelper.combine(appDir.path, 'SafeBox');
    final file = File(PathHelper.combine(resultingDir, fileName));
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    return file;
  }
}
