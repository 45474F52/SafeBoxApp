import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/error/storage_exception.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/cloud_backup_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/features/settings/presentation/widgets/backup_password_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/restore_backup_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';

class CloudBackupSection extends ConsumerWidget {
  const CloudBackupSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cloudBackupControllerProvider);
    final notifier = ref.read(cloudBackupControllerProvider.notifier);
    ref.listen<AsyncValue<void>>(cloudBackupControllerProvider, (_, next) {
      next.whenOrNull(
        error: (e, _) {
          // Сырой exception пользователю не показываем — только в логгер.
          AppLogger.error('Cloud backup failed (${e.runtimeType})');
          if (context.mounted) {
            showSettingsMessage(context, _errorMessage(context, e));
          }
        },
      );
    });
    final lastBackupText = settings.lastCloudBackupAt != null
        ? DateFormat.yMd().add_Hm().format(
            settings.lastCloudBackupAt!.toLocal(),
          )
        : context.l10n.cloudBackupNever;
    return SettingsSection(
      title: context.l10n.cloudBackupTitle,
      children: [
        ListTile(
          leading: const Icon(Icons.folder_outlined),
          title: Text(context.l10n.cloudBackupFolder),
          subtitle: Text(
            settings.cloudBackupFolderPath ??
                context.l10n.cloudBackupFolderNotSet,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => notifier.pickFolder(),
        ),
        if (settings.cloudBackupFolderPath != null) ...[
          ListTile(
            leading: const Icon(Icons.cloud_upload_outlined),
            title: Text(context.l10n.cloudBackupRun),
            trailing: state.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow),
            enabled: !state.isLoading,
            onTap: state.isLoading
                ? null
                : () => _showBackupDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.cloud_download_outlined),
            title: Text(context.l10n.cloudBackupRestore),
            trailing: state.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right),
            enabled: !state.isLoading,
            onTap: state.isLoading
                ? null
                : () => _showRestoreDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(context.l10n.cloudBackupLast),
            subtitle: Text(lastBackupText),
          ),
        ],
      ],
    );
  }

  String _errorMessage(BuildContext context, Object error) {
    final s = context.l10n;
    if (error is StorageException) return s.cloudBackupErrorStorage;
    if (error is VaultException) return s.cloudBackupErrorDecrypt;
    return s.cloudBackupErrorGeneric;
  }

  Future<void> _showBackupDialog(BuildContext context, WidgetRef ref) async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const BackupPasswordDialog(),
    );
    if (password == null || password.length < 8) return;
    await ref.read(cloudBackupControllerProvider.notifier).runBackup(password);
    if (!context.mounted) return;
    if (ref.read(cloudBackupControllerProvider).hasValue) {
      showSettingsMessage(context, context.l10n.cloudBackupSuccess);
    }
  }

  Future<void> _showRestoreDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<({String filePath, String password})>(
      context: context,
      builder: (_) => const RestoreBackupDialog(),
    );
    if (result == null || !context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.cloudBackupRestoreConfirmTitle),
        content: Text(dialogContext.l10n.cloudBackupRestoreConfirmHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.commonConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref
        .read(cloudBackupControllerProvider.notifier)
        .restore(result.filePath, result.password);
    if (!context.mounted) return;
    if (ref.read(cloudBackupControllerProvider).hasValue) {
      showSettingsMessage(context, context.l10n.cloudBackupRestoreSuccess);
    }
  }
}
