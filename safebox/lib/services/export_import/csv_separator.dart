enum CsvSeparator {
  comma(','),
  commaSpace(', '),
  semicolon(';'),
  tab('\t');

  final String value;

  const CsvSeparator(this.value);

  @override
  String toString() => value;
}