import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/application/encrypted_archive_export_controller.dart';
import 'package:safebox/features/settings/application/encrypted_archive_import_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/export_archive_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/import_archive_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';

class ArchiveTransferScreen extends ConsumerWidget {
  const ArchiveTransferScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArchiving = ref.watch(encryptedArchiveExportControllerProvider);
    final isImporting = ref
        .watch(encryptedArchiveImportControllerProvider)
        .isLoading;
    final busy = isArchiving || isImporting;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsArchives)),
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
                      leading: const Icon(Icons.enhanced_encryption_outlined),
                      title: Text(context.l10n.settingsExportArchive),
                      subtitle: Text(
                        context.l10n.settingsExportArchiveHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: isArchiving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      enabled: !busy,
                      onTap: busy ? null : () => _export(context, ref),
                    ),
                    ListTile(
                      leading: const Icon(Icons.folder_zip_outlined),
                      title: Text(context.l10n.settingsImportArchive),
                      subtitle: Text(
                        context.l10n.settingsImportArchiveHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: isImporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      enabled: !busy,
                      onTap: busy
                          ? null
                          : () => showDialog<void>(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const ImportArchiveDialog(),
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
    final options = await showDialog<ExportArchiveOptions>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ExportArchiveDialog(),
    );
    if (options == null || !context.mounted) return;

    final outcome = await ref
        .read(encryptedArchiveExportControllerProvider.notifier)
        .export(entityType: options.entityType, password: options.password);
    if (!context.mounted) return;

    final String? message;
    if (outcome.errorKey == 'exportEmpty') {
      message = context.l10n.exportEmpty;
    } else if (outcome.errorKey != null) {
      message = context.l10n.exportFailed;
    } else if (!outcome.cancelled) {
      message = context.l10n.exportArchiveDone(
        outcome.exported,
        outcome.fileName ?? '',
      );
    } else {
      message = null;
    }
    if (message == null) return;
    showSettingsMessage(context, message);
  }
}
