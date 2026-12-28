import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/about_section.dart';
import 'package:safebox/features/settings/presentation/widgets/appearance_section.dart';
import 'package:safebox/features/settings/presentation/widgets/autofill_section.dart';
import 'package:safebox/features/settings/presentation/widgets/clipboard_section.dart';
import 'package:safebox/features/settings/presentation/widgets/cloud_backup_section.dart';
import 'package:safebox/features/settings/presentation/widgets/data_section.dart';
import 'package:safebox/features/settings/presentation/widgets/device_section.dart';
import 'package:safebox/features/settings/presentation/widgets/hotkeys_section.dart';
import 'package:safebox/features/settings/presentation/widgets/security_preset_section.dart';
import 'package:safebox/features/settings/presentation/widgets/security_section.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsControllerProvider);
    return Scaffold(
      body: async.when(
        loading: () => const AppSkeletonList(
          itemCount: 4,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        error: (_, _) => AppErrorRetry(
          message: context.l10n.settingsLoadError,
          retryLabel: context.l10n.commonRetry,
          onRetry: () => ref.invalidate(settingsControllerProvider),
        ),
        data: (settings) => CenteredFormLayout(
          maxWidth: 800,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // ── Обычные настройки ──
              SecurityPresetSection(settings: settings),
              SecuritySection(settings: settings),
              AppearanceSection(settings: settings),
              CloudBackupSection(settings: settings),
              DataSection(settings: settings),
              const AboutSection(),
              // ── Переключатель расширенного режима ──
              SettingsSection(
                title: context.l10n.settingsAdvancedSection,
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.tune),
                    title: Text(context.l10n.settingsShowAdvanced),
                    subtitle: Text(context.l10n.settingsShowAdvancedHint),
                    value: settings.showAdvancedSettings,
                    onChanged: (value) => saveSetting(
                      context,
                      () => ref
                          .read(settingsControllerProvider.notifier)
                          .setShowAdvancedSettings(value),
                    ),
                  ),
                ],
              ),
              // ── Расширенные настройки ──
              if (settings.showAdvancedSettings) ...[
                SecuritySection(settings: settings, advanced: true),
                ClipboardSection(settings: settings),
                SettingsSection(
                  title: context.l10n.notificationsTitle,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: Text(context.l10n.notificationsTitle),
                      subtitle: Text(context.l10n.notificationsSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.push('/vault/settings/notifications'),
                    ),
                  ],
                ),
                DataSection(settings: settings, advanced: true),
                AutofillSection(settings: settings),
                AppearanceSection(settings: settings, advanced: true),
                DeviceSection(settings: settings),
                const HotkeysSection(),
                const AboutSection(advanced: true),
              ],
              const SizedBox(height: 24),
              const _LockVaultButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockVaultButton extends ConsumerWidget {
  const _LockVaultButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLocking = ref.watch(lockControllerProvider);
    return Padding(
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
        label: Text(context.l10n.lockVault),
      ),
    );
  }
}
