// import 'dart:convert';
// import 'dart:io';

// import 'package:csv/csv.dart';
// import 'package:safebox/app/l10n/app_localizations.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/services/export_import/import_result.dart';

// abstract final class CsvImporter {
//   static Future<ImportResult> parseFile(
//     File file, [
//     AppLocalizations? strings,
//     String separator = ',',
//   ]) async {
//     try {
//       final input = file.openRead();

//       final fields = await input
//           .transform(utf8.decoder)
//           .transform(
//             Csv(
//               fieldDelimiter: separator,
//               quoteCharacter: '"',
//               dynamicTyping: false,
//             ).decoder,
//           )
//           .toList();

//       if (fields.isEmpty || (fields.length <= 1)) {
//         return ImportResult([], strings?.importResultEmpty ?? 'File is empty');
//       }

//       final headers = fields.first
//           .map((e) => e.toString().toLowerCase())
//           .toList();

//       int urlIdx = _findColumn(headers, [
//         'url',
//         'website',
//         'login_uri',
//         'link',
//       ]);
//       int loginIdx = _findColumn(headers, [
//         'username',
//         'login',
//         'login_username',
//         'email',
//       ]);
//       int passIdx = _findColumn(headers, [
//         'password',
//         'login_password',
//         'pass',
//       ]);
//       int noteIdx = _findColumn(headers, [
//         'note',
//         'notes',
//         'comment',
//         'description',
//       ]);
//       int deletedAtIdx = _findColumn(headers, [
//         'delete',
//         'deleted',
//         'deleted_at',
//       ]);
//       int tagsIdx = _findColumn(headers, [
//         'tags',
//         'pins',
//       ]);

//       if (passIdx == -1) {
//         return ImportResult(
//           [],
//           strings?.importResultNoPassword ?? 'Find not password record',
//         );
//       }

//       List<PasswordItem> imported = [];

//       for (var i = 1; i < fields.length; i++) {
//         final row = fields[i];

//         if (row.isEmpty) {
//           continue;
//         }

//         imported.add(
//           PasswordItem(
//             login: _getValue(row, loginIdx, ''),
//             password: _getValue(row, passIdx, ''),
//             url: _getValue(row, urlIdx, ''),
//             description: _getValue(row, noteIdx, ''),
//             deletedAt: DateTime.tryParse(_getValue(row, deletedAtIdx, '')),
//             tags: _getValue(row, tagsIdx, ''),
//             updatedAt: DateTime.now().toUtc(),
//           ),
//         );
//       }

//       return ImportResult(
//         imported,
//         strings?.importResultSuccess ?? 'Successfuly imported',
//       );
//     } catch (e) {
//       return ImportResult(
//         [],
//         strings?.importResultError(e.toString()) ??
//             'Reading import file error: $e',
//       );
//     }
//   }

//   static int _findColumn(List<String> headers, List<String> keywords) {
//     for (final keyword in keywords) {
//       int index = headers.indexOf(keyword);
//       if (index != -1) {
//         return index;
//       }
//     }
//     return -1;
//   }

//   static String _getValue(List row, int index, String defaultValue) {
//     if (index == -1 || index >= row.length) {
//       return defaultValue;
//     }
//     final val = row[index]?.toString();
//     return val ?? defaultValue;
//   }
// }
