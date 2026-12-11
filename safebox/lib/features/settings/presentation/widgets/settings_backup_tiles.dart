import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/export_import/settings_backup.dart';
import 'package:safebox/features/settings/application/settings_backup_controller.dart';

/// Пункты «Экспорт/Импорт настроек» для секции «Данные».
class SettingsBackupTiles extends ConsumerWidget {
  const SettingsBackupTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(settingsBackupControllerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.upload_file_outlined),
          title: Text(l10n.settingsBackupExport),
          subtitle: Text(l10n.settingsBackupExportSubtitle),
          enabled: !busy,
          onTap: () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.download_outlined),
          title: Text(l10n.settingsBackupImport),
          subtitle: Text(l10n.settingsBackupImportSubtitle),
          enabled: !busy,
          onTap: () => _import(context, ref),
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(settingsBackupControllerProvider.notifier)
        .exportSettings(dialogTitle: l10n.settingsBackupSaveDialogTitle);
    if (!context.mounted) return;
    final message = switch (result) {
      SettingsBackupExportResult.saved => l10n.settingsBackupExportSuccess,
      SettingsBackupExportResult.failed => l10n.settingsBackupExportFailed,
      SettingsBackupExportResult.cancelled => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsBackupImportConfirmTitle),
        content: Text(l10n.settingsBackupImportConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.settingsBackupImportConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref
        .read(settingsBackupControllerProvider.notifier)
        .importSettings(dialogTitle: l10n.settingsBackupPickDialogTitle);
    if (!context.mounted || result == null) return;

    final message = switch (result) {
      SettingsBackupImportResult.restored => l10n.settingsBackupImportSuccess,
      SettingsBackupImportResult.restoredOlderVersion =>
        l10n.settingsBackupImportSuccessOlder,
      SettingsBackupImportResult.unsupportedVersion =>
        l10n.settingsBackupImportUnsupported,
      SettingsBackupImportResult.invalidFormat =>
        l10n.settingsBackupImportInvalid,
      SettingsBackupImportResult.ioError => l10n.settingsBackupImportIoError,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
