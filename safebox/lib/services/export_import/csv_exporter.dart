// import 'dart:io';

// import 'package:flutter/foundation.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/services/export_import/csv_converter.dart';
// import 'package:safebox/services/export_import/export_provider.dart';
// import 'package:safebox/core/utils/path_helper.dart';
// import 'package:safebox/core/utils/platform_extensions.dart';
// import 'package:share_plus/share_plus.dart';

// abstract final class CsvExporter {
//   static Future<void> export(
//     List<PasswordItem> data,
//     ExportProvider provider,
//     bool share,
//     bool remove,
//     String? exportDirPath,
//     {required VoidCallback callback, String separator = ','}
//   ) async {
//     String csv = CsvConverter.convert(data, provider, separator);
//     final date = DateTime.now();
//     final dir = await _getDir(exportDirPath);
//     final file = File(
//       PathHelper.combine(
//         dir.absolute.path,
//         'safebox_export_${provider.name}_${date.year}_${date.month}_${date.day}.csv',
//       ),
//     );
//     await file.writeAsString(csv);
//     if (PlatformExtensions.isMobile && share) {
//       await SharePlus.instance.share(
//         ShareParams(
//           title: 'Title',
//           files: [XFile(file.path)],
//         ),
//       );
//     }
//     if (remove) {
//       await file.delete();
//     }
//     callback();
//   }

//   static Future<Directory> _getDir(String? exportDirPath) {
//     if (exportDirPath != null && exportDirPath.isNotEmpty) {
//       final dir = Directory(exportDirPath);
//       return dir.create(recursive: true);
//     }
//     return getTemporaryDirectory();
//   }
// }
