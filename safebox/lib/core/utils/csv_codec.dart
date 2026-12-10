import 'dart:convert';

import 'package:csv/csv.dart';

/// Единая точка CSV-конвертации (единственный потребитель csv-package).
/// Encode: RFC 4180 — запятая, CRLF, кавычки только при необходимости, BOM опционально.
/// Decode: разделитель определяется автоматически (',', ';', '\t', '|', Excel sep=),
/// кавычки/многострочные поля/escape — на стороне пакета.
abstract final class CsvCodec {
  static String encode({
    required List<String> header,
    required List<List<String>> rows,
    String fieldDelimiter = ',',
    bool withBom = false,
  }) => CsvEncoder(
    addBom: withBom,
    fieldDelimiter: fieldDelimiter,
  ).convert([header, ...rows]);

  static List<List<String>> decode(List<int> bytes) {
    String text = const Utf8Decoder(allowMalformed: true).convert(bytes);
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    final table = const CsvDecoder().convert(text);
    return [
      for (final row in table)
        row.map((cell) => cell.toString().trim()).toList(),
    ];
  }
}
