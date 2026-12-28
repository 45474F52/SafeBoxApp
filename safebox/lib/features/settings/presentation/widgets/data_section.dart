import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/encrypted_archive_export_controller.dart';
import 'package:safebox/features/settings/application/encrypted_archive_import_controller.dart';
import 'package:safebox/features/settings/application/export_controller.dart';
import 'package:safebox/features/settings/application/reset_all_data_controller.dart';
import 'package:safebox/features/settings/application/settings_backup_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/emergency_access_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/reset_data_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

/// advanced = false: QR-приём + резервная копия мастера.
/// advanced = true: CSV, архивы, конфиг, целостность, emergency, сброс.
class DataSection extends ConsumerWidget {
  const DataSection({super.key, required this.settings, this.advanced = false});

  final AppSettings settings;
  final bool advanced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isExportingCsv = ref.watch(exportControllerProvider);
    final archiveBusy =
        ref.watch(encryptedArchiveExportControllerProvider) ||
        ref.watch(encryptedArchiveImportControllerProvider).isLoading;
    final backupBusy = ref.watch(settingsBackupControllerProvider);
    final isResetting = ref.watch(resetAllDataControllerProvider);

    final children = advanced
        ? <Widget>[
            ListTile(
              leading: const Icon(Icons.import_export),
              title: Text(context.l10n.settingsCsvTransfer),
              subtitle: Text(
                context.l10n.settingsCsvTransferHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: isExportingCsv
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              enabled: !isExportingCsv,
              onTap: isExportingCsv
                  ? null
                  : () => context.push('/vault/settings/csv'),
            ),
            ListTile(
              leading: const Icon(Icons.enhanced_encryption_outlined),
              title: Text(context.l10n.settingsArchives),
              subtitle: Text(
                context.l10n.settingsArchivesHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: archiveBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              enabled: !archiveBusy,
              onTap: archiveBusy
                  ? null
                  : () => context.push('/vault/settings/archives'),
            ),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(context.l10n.settingsConfigBackup),
              subtitle: Text(
                context.l10n.settingsConfigBackupHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: backupBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              enabled: !backupBusy,
              onTap: backupBusy
                  ? null
                  : () => context.push('/vault/settings/settings-backup'),
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_outlined),
              title: Text(context.l10n.integrityCheckTitle),
              subtitle: Text(context.l10n.integrityCheckSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/vault/settings/integrity-check'),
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
          ]
        : <Widget>[
            ListTile(
              leading: const Icon(Icons.qr_code_scanner),
              title: Text(context.l10n.settingsQrSharing),
              subtitle: Text(context.l10n.shareReceiveEntry),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/vault/share/receive'),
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
                if (context.mounted) {
                  ref.invalidate(settingsControllerProvider);
                }
              },
            ),
          ];

    return SettingsSection(
      title: context.l10n.settingsDataSection,
      children: children,
    );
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
