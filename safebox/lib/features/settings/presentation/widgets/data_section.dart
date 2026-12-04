import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/passwords_export_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/emergency_access_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/export_csv_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/import_csv_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class DataSection extends ConsumerWidget {
  const DataSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isExporting = ref.watch(passwordsExportControllerProvider);

    return SettingsSection(
      title: l10n.settingsDataSection,
      children: [
        ListTile(
          leading: const Icon(Icons.file_upload_outlined),
          title: Text(l10n.settingsExportPasswords),
          subtitle: Text(l10n.settingsExportPasswordsHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: isExporting ? null : () => _export(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.file_download_outlined),
          title: Text(l10n.settingsImportPasswords),
          subtitle: Text(l10n.settingsImportPasswordsHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const ImportCsvDialog(),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.key_outlined),
          title: Text(l10n.settingsBackup),
          subtitle: Text(
            settings.isBackupCompleted
                ? l10n.settingsBackupDoneHint
                : l10n.settingsBackupPendingHint,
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
          title: Text(l10n.settingsClearData),
          subtitle: Text(l10n.featureComingSoon),
          trailing: const Icon(Icons.chevron_right),
          enabled: false,
        ),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final options = await showDialog<ExportCsvOptions>(
      context: context,
      builder: (_) => const ExportCsvDialog(),
    );
    if (options == null || !context.mounted) return;

    final outcome = await ref
        .read(passwordsExportControllerProvider.notifier)
        .exportCsv(
          tagSeparator: options.tagSeparator,
          withBom: options.withBom,
        );
    if (!context.mounted) return;

    final String? message;
    if (outcome.errorKey == 'exportEmpty') {
      message = l10n.exportEmpty;
    } else if (outcome.errorKey != null) {
      message = l10n.exportFailed;
    } else if (!outcome.cancelled) {
      message = l10n.exportDone(outcome.exported);
    } else {
      message = null;
    }
    if (message == null) return;
    showSettingsMessage(context, message);
  }
}
