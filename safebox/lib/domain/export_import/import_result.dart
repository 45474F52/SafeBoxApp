/// Итог импорта. [errors] — технические построчные строки, не l10n.
final class ImportResult {
  const ImportResult({
    required this.total,
    required this.imported,
    required this.skipped,
    required this.errors,
  });

  final int total;
  final int imported;
  final int skipped;
  final List<String> errors;
}
