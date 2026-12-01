// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/services/export_import/export_provider.dart';

// abstract final class CsvConverter {
//   static String _escape(String? value) {
//     if (value == null) {
//       return '';
//     }
//     String str = value.replaceAll('"', '""');
//     return '"$str"';
//   }

//   static String convert(Iterable<PasswordItem> items, ExportProvider provider, [String separator = ',']) {
//     List<List<String>> rows = [];

//     switch (provider) {
//       case ExportProvider.google:
//       case ExportProvider.yandex:
//         for (final item in items) {
//           rows.add(['', item.url, item.login, item.password, item.description]);
//         }
//         break;
//       case ExportProvider.bitwarden:
//         for (final item in items) {
//           rows.add([
//             '',
//             '0',
//             '1',
//             '',
//             item.description,
//             '',
//             item.url,
//             item.login,
//             item.password,
//             '',
//           ]);
//         }
//         break;
//       case ExportProvider.keepass:
//         for (final item in items) {
//           rows.add([
//             'SafeBox',
//             '',
//             item.login,
//             item.password,
//             item.url,
//             item.description,
//           ]);
//         }
//         break;
//     }

//     String csv = '${provider.headers.join(separator)}\n';
//     for (final row in rows) {
//       csv += '${row.map(_escape).join(separator)}\n';
//     }
//     return csv;
//   }
// }
