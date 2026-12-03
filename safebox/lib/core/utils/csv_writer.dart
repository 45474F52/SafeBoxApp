/// RFC 4180: запятая-разделитель полей, CRLF, кавычки при , " CR LF.
abstract final class CsvWriter {
  static const String _crlf = '\r\n';

  static String encode({
    required List<String> header,
    required List<List<String>> rows,
    bool withBom = false,
  }) {
    final buffer = StringBuffer();
    if (withBom) buffer.write('\uFEFF');
    buffer.write(_row(header));
    for (final row in rows) {
      buffer.write(_row(row));
    }
    return buffer.toString();
  }

  static String _row(List<String> cells) {
    final buffer = StringBuffer();
    for (var i = 0; i < cells.length; i++) {
      if (i > 0) buffer.write(',');
      buffer.write(_cell(cells[i]));
    }
    buffer.write(_crlf);
    return buffer.toString();
  }

  static String _cell(String value) {
    final needsQuotes =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}
