import 'package:safebox/services/export_import/export_provider.dart';

final class ExportChoice {
  final ExportProvider provider;
  final bool removeTempFile;
  final bool shareFile;
  final String? exportDirPath;
  final String separator;

  const ExportChoice({
    required this.provider,
    required this.removeTempFile,
    required this.shareFile,
    this.exportDirPath,
    this.separator = ',',
  });
}
