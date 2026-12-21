import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/application/export_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/export_csv_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/import_csv_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';

class CsvTransferScreen extends ConsumerWidget {
  const CsvTransferScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExporting = ref.watch(exportControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsCsvTransfer)),
      body: CenteredFormLayout(
        maxWidth: 800,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.file_upload_outlined),
                      title: Text(context.l10n.settingsExportCsv),
                      subtitle: Text(
                        context.l10n.settingsExportCsvHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      enabled: !isExporting,
                      onTap: isExporting ? null : () => _export(context, ref),
                    ),
                    ListTile(
                      leading: const Icon(Icons.file_download_outlined),
                      title: Text(context.l10n.settingsImportCsv),
                      subtitle: Text(
                        context.l10n.settingsImportCsvHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const ImportCsvDialog(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final options = await showDialog<ExportCsvOptions>(
      context: context,
      builder: (_) => const ExportCsvDialog(),
    );
    if (options == null || !context.mounted) return;

    final outcome = await ref
        .read(exportControllerProvider.notifier)
        .exportCsv(
          entityType: options.entityType,
          fieldDelimiter: options.fieldDelimiter,
          withBom: options.withBom,
        );
    if (!context.mounted) return;

    final String? message;
    if (outcome.errorKey == 'exportEmpty') {
      message = context.l10n.exportEmpty;
    } else if (outcome.errorKey != null) {
      message = context.l10n.exportFailed;
    } else if (!outcome.cancelled) {
      message = context.l10n.exportDone(outcome.exported);
    } else {
      message = null;
    }
    if (message == null) return;
    showSettingsMessage(context, message);
  }
}
