import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/export_import/settings_backup.dart';
import 'package:safebox/features/settings/application/settings_backup_controller.dart';

/// Пункты «Экспорт/Импорт настроек» для секции «Данные».
class SettingsBackupTiles extends ConsumerWidget {
  const SettingsBackupTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(settingsBackupControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.upload_file_outlined),
          title: Text(context.l10n.settingsBackupExport),
          subtitle: Text(context.l10n.settingsBackupExportSubtitle),
          enabled: !busy,
          onTap: () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: Text(context.l10n.settingsBackupImport),
          subtitle: Text(context.l10n.settingsBackupImportSubtitle),
          enabled: !busy,
          onTap: () => _import(context, ref),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(settingsBackupControllerProvider.notifier)
        .exportSettings(
          dialogTitle: context.l10n.settingsBackupSaveDialogTitle,
        );
    if (!context.mounted) return;
    final message = switch (result) {
      SettingsBackupExportResult.saved =>
        context.l10n.settingsBackupExportSuccess,
      SettingsBackupExportResult.failed =>
        context.l10n.settingsBackupExportFailed,
      SettingsBackupExportResult.cancelled => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.settingsBackupImportConfirmTitle),
        content: Text(context.l10n.settingsBackupImportConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(context.l10n.settingsBackupImportConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref
        .read(settingsBackupControllerProvider.notifier)
        .importSettings(
          dialogTitle: context.l10n.settingsBackupPickDialogTitle,
        );
    if (!context.mounted || result == null) return;

    final message = switch (result) {
      SettingsBackupImportResult.restored =>
        context.l10n.settingsBackupImportSuccess,
      SettingsBackupImportResult.restoredOlderVersion =>
        context.l10n.settingsBackupImportSuccessOlder,
      SettingsBackupImportResult.unsupportedVersion =>
        context.l10n.settingsBackupImportUnsupported,
      SettingsBackupImportResult.invalidFormat =>
        context.l10n.settingsBackupImportInvalid,
      SettingsBackupImportResult.ioError =>
        context.l10n.settingsBackupImportIoError,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
