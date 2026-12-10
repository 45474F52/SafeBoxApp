import 'package:safebox/core/utils/csv_codec.dart';

/// Дешёвая оценка числа строк до полного парсинга.
int csvLineCount(List<int> bytes) {
  var count = 0;
  for (final byte in bytes) {
    if (byte == 0x0A) count++;
  }
  return count;
}

final class ParsedCsv {
  const ParsedCsv({
    required this.rows,
    required this.dataRowCount,
    this.headerError,
  });

  final List<Map<String, String>> rows;
  final int dataRowCount;
  final String? headerError;
}

/// Top-level: вызывается напрямую и через Isolate.run.
/// В изолят захватываются только sendable-коллекции (bytes + const-таблицы строк).
Future<ParsedCsv> parseCsvTable(
  List<int> bytes, {
  required Map<String, List<String>> columnKeywords,
  required List<String> requiredAll,
  required List<String> requiredAny,
}) async {
  final table = CsvCodec.decode(
    bytes,
  ).where((row) => row.any((cell) => cell.isNotEmpty)).toList();
  if (table.isEmpty) return const ParsedCsv(rows: [], dataRowCount: 0);

  final columns = mapCsvColumns(table.first, columnKeywords);
  final dataRowCount = table.length - 1;

  for (final key in requiredAll) {
    if (!columns.containsKey(key)) {
      return ParsedCsv(
        rows: const [],
        dataRowCount: dataRowCount,
        headerError: 'Header: $key column not found',
      );
    }
  }
  if (requiredAny.isNotEmpty && !requiredAny.any(columns.containsKey)) {
    return ParsedCsv(
      rows: const [],
      dataRowCount: dataRowCount,
      headerError: 'Header: none of ${requiredAny.join('/')} columns found',
    );
  }

  final rows = <Map<String, String>>[
    for (var i = 1; i < table.length; i++)
      {
        for (final entry in columns.entries)
          entry.key: entry.value < table[i].length ? table[i][entry.value] : '',
      },
  ];
  return ParsedCsv(rows: rows, dataRowCount: dataRowCount);
}

/// Порядок категорий важен; ключевые слова внутри категории — по приоритету.
Map<String, int> mapCsvColumns(
  List<String> header,
  Map<String, List<String>> columnKeywords,
) {
  final normalized = header
      .map(
        (h) => h.toLowerCase().replaceAll(
          RegExp(r'[^\p{L}\p{N}]', unicode: true),
          '',
        ),
      )
      .toList();
  final used = <int>{};
  final columns = <String, int>{};
  for (final entry in columnKeywords.entries) {
    int? found;
    for (final keyword in entry.value) {
      for (var i = 0; i < normalized.length; i++) {
        if (!used.contains(i) && normalized[i].contains(keyword)) {
          found = i;
          break;
        }
      }
      if (found != null) break;
    }
    if (found != null) {
      columns[entry.key] = found;
      used.add(found);
    }
  }
  return columns;
}

List<String> parseTags(String raw) => raw
    .split(RegExp(r'[;,]'))
    .map((t) => t.trim())
    .where((t) => t.isNotEmpty)
    .toSet()
    .toList();

bool parseBoolFlag(String? raw) => const {
  'true',
  '1',
  'yes',
  'y',
  'да',
  '+',
}.contains((raw ?? '').trim().toLowerCase());

/// 'MM/YY', 'M/YYYY', 'MM-YY', 'MM.YYYY'. Двузначный год → 20xx.
({int month, int year})? parseExpiry(String raw) {
  final match = RegExp(
    r'^(\d{1,2})\s*[/\-.]\s*(\d{2}|\d{4})$',
  ).firstMatch(raw.trim());
  if (match == null) return null;
  final month = int.parse(match.group(1)!);
  var year = int.parse(match.group(2)!);
  if (year < 100) year += 2000;
  if (month < 1 || month > 12) return null;
  return (month: month, year: year);
}

String formatExpiry(int month, int year) =>
    '${month.toString().padLeft(2, '0')}/'
    '${(year % 100).toString().padLeft(2, '0')}';
