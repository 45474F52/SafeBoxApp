import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/encrypted_archive_export_controller.dart';
import 'package:safebox/features/settings/application/encrypted_archive_import_controller.dart';
import 'package:safebox/features/settings/application/export_controller.dart';
import 'package:safebox/features/settings/application/reset_all_data_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/emergency_access_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/export_archive_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/export_csv_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/import_archive_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/import_csv_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/reset_data_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_backup_tiles.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class DataSection extends ConsumerWidget {
  const DataSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isExporting = ref.watch(exportControllerProvider);
    final isArchiving = ref.watch(encryptedArchiveExportControllerProvider);
    final isImportingArchive = ref
        .watch(encryptedArchiveImportControllerProvider)
        .isLoading;
    final isResetting = ref.watch(resetAllDataControllerProvider);
    final transferBusy = isExporting || isArchiving || isImportingArchive;

    return SettingsSection(
      title: context.l10n.settingsDataSection,
      children: [
        ListTile(
          leading: const Icon(Icons.qr_code_scanner),
          title: Text(context.l10n.shareReceiveEntry),
          onTap: () => context.push('/vault/share/receive'),
        ),
        ListTile(
          leading: const Icon(Icons.file_upload_outlined),
          title: Text(context.l10n.settingsExportCsv),
          subtitle: Text(context.l10n.settingsExportCsvHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: transferBusy ? null : () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.file_download_outlined),
          title: Text(context.l10n.settingsImportCsv),
          subtitle: Text(context.l10n.settingsImportCsvHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const ImportCsvDialog(),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.enhanced_encryption_outlined),
          title: Text(context.l10n.settingsExportArchive),
          subtitle: Text(context.l10n.settingsExportArchiveHint),
          trailing: isArchiving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right),
          onTap: transferBusy ? null : () => _exportArchive(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.folder_zip_outlined),
          title: Text(context.l10n.settingsImportArchive),
          subtitle: Text(context.l10n.settingsImportArchiveHint),
          trailing: isImportingArchive
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right),
          onTap: transferBusy
              ? null
              : () => showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => const ImportArchiveDialog(),
                ),
        ),
        const SettingsBackupTiles(),
        ListTile(
          leading: const Icon(Icons.fact_check_outlined),
          title: Text(context.l10n.integrityCheckTitle),
          subtitle: Text(context.l10n.integrityCheckSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/vault/settings/integrity-check'),
        ),
        ListTile(
          leading: const Icon(Icons.key_outlined),
          title: Text(context.l10n.settingsBackup),
          subtitle: Text(
            settings.isBackupCompleted
                ? context.l10n.settingsBackupDoneHint
                : context.l10n.settingsBackupPendingHint,
          ),
          trailing: settings.isBackupCompleted
              ? Icon(Icons.check_circle, color: scheme.primary)
              : Icon(Icons.warning_amber, color: scheme.error),
          onTap: () async {
            await context.push('/recovery/backup');
            if (context.mounted) ref.invalidate(settingsControllerProvider);
          },
        ),
        const EmergencyAccessTile(),
        ListTile(
          leading: Icon(Icons.delete_forever_outlined, color: scheme.error),
          title: Text(context.l10n.settingsClearData),
          subtitle: Text(context.l10n.settingsClearDataHint),
          trailing: isResetting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right),
          enabled: !isResetting,
          onTap: isResetting ? null : () => _resetAll(context, ref),
        ),
      ],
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

  Future<void> _exportArchive(BuildContext context, WidgetRef ref) async {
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

  Future<void> _resetAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ResetDataDialog(),
    );
    if (confirmed != true || !context.mounted) return;

    final error = await ref
        .read(resetAllDataControllerProvider.notifier)
        .resetAll();
    // Успех: app-слой уже увёл на /create-master, экран размонтирован.
    if (!context.mounted || error == null) return;
    showSettingsMessage(context, context.l10n.resetDataFailed);
  }
}
