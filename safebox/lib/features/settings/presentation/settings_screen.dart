import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/app_version.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/features/recovery/application/emergency_status_provider.dart';
import 'package:safebox/features/settings/application/passwords_export_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/auto_lock_file.dart';
import 'package:safebox/features/settings/presentation/widgets/change_master_passwords_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/export_csv_dialog.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(settingsControllerProvider);
    final isLocking = ref.watch(lockControllerProvider);
    final isExporting = ref.watch(passwordsExportControllerProvider);
    final emergency = ref.watch(emergencyStatusProvider);

    return Scaffold(
      body: async.when(
        loading: () => const AppSkeletonList(
          itemCount: 4,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        error: (_, _) => AppErrorRetry(
          message: l10n.settingsLoadError,
          retryLabel: l10n.commonRetry,
          onRetry: () => ref.invalidate(settingsControllerProvider),
        ),
        data: (settings) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _SectionHeader(l10n.settingsSecuritySection),
            AutoLockTile(
              timeout: settings.autoLockTimeout,
              onChanged: (value) => _save(
                context,
                () => ref
                    .read(settingsControllerProvider.notifier)
                    .setAutoLockTimeout(value),
              ),
            ),
            if (PlatformExtensions.isMobile)
              SwitchListTile(
                secondary: const Icon(Icons.phonelink_lock_outlined),
                title: Text(l10n.settingsLockOnBackground),
                subtitle: Text(l10n.settingsLockOnBackgroundHint),
                value: settings.lockOnBackground,
                onChanged: (value) => _save(
                  context,
                  () => ref
                      .read(settingsControllerProvider.notifier)
                      .setLockOnBackground(value),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.password_outlined),
              title: Text(l10n.settingsChangeMasterPassword),
              subtitle: Text(l10n.settingsChangeMasterPasswordHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _changeMasterPassword(context),
            ),
            _SectionHeader(l10n.settingsRecoverySection),
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: Text(l10n.settingsBackup),
              subtitle: Text(
                settings.isBackupCompleted
                    ? l10n.settingsBackupDoneHint
                    : l10n.settingsBackupPendingHint,
              ),
              trailing: settings.isBackupCompleted
                  ? Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : Icon(
                      Icons.warning_amber,
                      color: Theme.of(context).colorScheme.error,
                    ),
              onTap: () => context.push('/recovery/backup'),
            ),
            emergency.when(
              loading: () => const ListTile(
                leading: Icon(Icons.family_restroom_outlined),
                title: Text('—'),
              ),
              error: (_, _) => ListTile(
                leading: Icon(
                  Icons.family_restroom_outlined,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(l10n.settingsEmergencyAccess),
                subtitle: Text(l10n.emergencyStatusError),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/recovery/emergency-setup'),
              ),
              data: (config) {
                final enabled = config?.isEnabled ?? false;
                final String subtitle;
                final IconData trailingIcon;
                final Color trailingColor;
                if (config == null) {
                  subtitle = l10n.emergencyStatusNotConfigured;
                  trailingIcon = Icons.chevron_right;
                  trailingColor = Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant;
                } else if (!enabled) {
                  subtitle = l10n.emergencyStatusDisabled;
                  trailingIcon = Icons.toggle_off_outlined;
                  trailingColor = Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant;
                } else {
                  subtitle = l10n.emergencyStatusActive(
                    config.inactivityDays,
                    config.threshold,
                    config.totalShares,
                  );
                  trailingIcon = Icons.check_circle;
                  trailingColor = Theme.of(context).colorScheme.primary;
                }
                return ListTile(
                  leading: const Icon(Icons.family_restroom_outlined),
                  title: Text(l10n.settingsEmergencyAccess),
                  subtitle: Text(subtitle),
                  trailing: Icon(trailingIcon, color: trailingColor),
                  onTap: () => context.push('/recovery/emergency-setup'),
                );
              },
            ),
            _SectionHeader(l10n.settingsDataSection),
            ListTile(
              leading: const Icon(Icons.file_upload_outlined),
              title: Text(l10n.settingsExportPasswords),
              subtitle: Text(l10n.settingsExportPasswordsHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: isExporting ? null : () => _exportPasswords(context, ref),
            ),
            _SectionHeader(l10n.settingsAboutSection),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.appName),
              subtitle: Text(l10n.settingsVersion(AppVersion.value)),
            ),
            const Divider(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.icon(
                onPressed: isLocking
                    ? null
                    : () => ref.read(lockControllerProvider.notifier).lock(),
                icon: isLocking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lock_outline),
                label: Text(l10n.lockVault),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    Future<bool> Function() action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await action();
    if (!context.mounted || ok) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.settingsSaveFailed)));
  }

  Future<void> _changeMasterPassword(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangeMasterPasswordDialog(),
    );
    if (!context.mounted || ok != true) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.masterPasswordChanged)));
  }

  Future<void> _exportPasswords(BuildContext context, WidgetRef ref) async {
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

    String? message;
    if (outcome.errorKey == 'exportEmpty') {
      message = l10n.exportEmpty;
    } else if (outcome.errorKey != null) {
      message = l10n.exportFailed;
    } else if (!outcome.cancelled) {
      message = l10n.exportDone(outcome.exported);
    }
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
