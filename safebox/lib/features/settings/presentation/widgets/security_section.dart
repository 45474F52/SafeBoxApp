import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:safebox/app/l10n/biometrics_messages.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/biometrics_providers.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/change_master_password_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/auto_lock_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/biometrics_password_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/change_master_password_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/master_password_warning_tile.dart';
import 'package:safebox/features/settings/presentation/widgets/screenshot_protection_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/features/settings/presentation/widgets/usb_key_tile.dart';

/// advanced = false: мастер-пароль, биометрия, USB-ключ, автоблокировка,
/// защита скриншотов. advanced = true: аудит, фон-лок, privacy cover,
/// трей, безопасная клавиатура.
class SecuritySection extends ConsumerWidget {
  const SecuritySection({
    super.key,
    required this.settings,
    this.advanced = false,
  });

  final AppSettings settings;
  final bool advanced;

  static bool _masterPasswordIsWeak(AppSettings settings) =>
      settings.masterPasswordStrength == MasterPasswordStrength.weak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = advanced
        ? _advancedChildren(context, ref)
        : _basicChildren(context, ref);
    if (children.isEmpty) return const SizedBox.shrink();
    return SettingsSection(
      title: context.l10n.settingsSecuritySection,
      children: children,
    );
  }

  List<Widget> _basicChildren(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(biometricsAvailabilityProvider);
    final supported = availability.value ?? false;
    final biometricKinds =
        ref.watch(biometricsKindsProvider).value ?? const <BiometricKind>{};
    final busy = ref.watch(vaultBusyProvider);
    // Защита скриншотов: Android (FLAG_SECURE) + Windows (DisplayAffinity).
    final showScreenshotProtection =
        PlatformExtensions.isMobile || Platform.isWindows;

    return [
      if (_masterPasswordIsWeak(settings)) ...[
        MasterPasswordWarningTile(strength: settings.masterPasswordStrength),
      ] else ...[
        ListTile(
          leading: const Icon(Icons.password_outlined),
          title: Text(context.l10n.settingsChangeMasterPassword),
          subtitle: Text(context.l10n.settingsChangeMasterPasswordHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: busy ? null : () => _changeMasterPassword(context, ref),
        ),
      ],
      SwitchListTile(
        secondary: Icon(
          Platform.isWindows
              ? Icons.face_unlock_outlined
              : biometricsIcon(biometricKinds),
        ),
        title: Text(
          Platform.isWindows
              ? context.l10n.settingsWindowsHello
              : biometricsSettingsLabel(context.l10n, biometricKinds),
        ),
        subtitle: Text(
          supported || availability.isLoading
              ? (Platform.isWindows
                    ? context.l10n.settingsWindowsHelloHint
                    : context.l10n.settingsBiometricsHint)
              : context.l10n.biometricsUnavailable,
        ),
        value: settings.biometricsEnabled && supported,
        onChanged: !supported || busy || availability.isLoading
            ? null
            : (value) => _toggleBiometrics(context, ref, value),
      ),
      const UsbKeyTile(),
      AutoLockTile(
        timeout: settings.autoLockTimeout,
        onChanged: (value) => saveSetting(
          context,
          () => ref
              .read(settingsControllerProvider.notifier)
              .setAutoLockTimeout(value),
        ),
      ),
      if (showScreenshotProtection)
        SwitchListTile(
          secondary: const Icon(Icons.screenshot_monitor_outlined),
          title: Text(context.l10n.settingsScreenshotProtection),
          subtitle: Text(context.l10n.settingsScreenshotProtectionHint),
          value: settings.screenshotProtectionEnabled,
          onChanged: (value) =>
              _toggleScreenshotProtection(context, ref, value),
        ),
    ];
  }

  List<Widget> _advancedChildren(BuildContext context, WidgetRef ref) {
    final showPrivacyCover =
        !(PlatformExtensions.isMobile && settings.screenshotProtectionEnabled);

    return [
      ListTile(
        leading: const Icon(Icons.history),
        title: Text(context.l10n.auditLogTitle),
        subtitle: Text(context.l10n.auditLogSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/vault/settings/audit-log'),
      ),
      if (PlatformExtensions.isMobile)
        SwitchListTile(
          secondary: const Icon(Icons.phonelink_lock_outlined),
          title: Text(context.l10n.settingsLockOnBackground),
          subtitle: Text(context.l10n.settingsLockOnBackgroundHint),
          value: settings.lockOnBackground,
          onChanged: (value) => saveSetting(
            context,
            () => ref
                .read(settingsControllerProvider.notifier)
                .setLockOnBackground(value),
          ),
        ),
      // Privacy cover: только когда защита скриншотов выключена (mobile).
      // При включённой защите система сама скрывает контент.
      if (showPrivacyCover)
        SwitchListTile(
          secondary: const Icon(Icons.visibility_off_outlined),
          title: Text(context.l10n.settingsPrivacyCover),
          subtitle: Text(context.l10n.settingsPrivacyCoverHint),
          value: settings.privacyCoverEnabled,
          onChanged: (value) => ref
              .read(settingsControllerProvider.notifier)
              .setPrivacyCoverEnabled(value),
        ),
      if (PlatformExtensions.isDesktop)
        SwitchListTile(
          secondary: const Icon(Icons.window_outlined),
          title: Text(context.l10n.settingsCloseToTray),
          subtitle: Text(context.l10n.settingsCloseToTrayHint),
          value: settings.closeToTray,
          onChanged: (value) => saveSetting(
            context,
            () => ref
                .read(settingsControllerProvider.notifier)
                .setCloseToTray(value),
          ),
        ),
      if (PlatformExtensions.isMobile)
        SwitchListTile(
          secondary: const Icon(Icons.keyboard_outlined),
          title: Text(context.l10n.settingsSecureKeyboard),
          subtitle: Text(context.l10n.settingsSecureKeyboardHint),
          value: settings.secureKeyboardEnabled,
          onChanged: (value) => saveSetting(
            context,
            () => ref
                .read(settingsControllerProvider.notifier)
                .setSecureKeyboardEnabled(value),
          ),
        ),
    ];
  }

  Future<void> _toggleScreenshotProtection(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    final status = await ref
        .read(settingsControllerProvider.notifier)
        .setScreenshotProtection(value);
    if (!context.mounted) return;
    await showScreenshotProtectionFeedback(context, status, enabled: value);
  }

  Future<void> _toggleBiometrics(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    final controller = ref.read(settingsControllerProvider.notifier);
    if (!enable) {
      final error = await controller.disableBiometrics();
      if (!context.mounted) return;
      showSettingsMessage(
        context,
        error == null
            ? context.l10n.biometricsDisabledMsg
            : biometricsMessage(context.l10n, error),
      );
      return;
    }

    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const BiometricsPasswordDialog(),
    );
    if (password == null || password.isEmpty || !context.mounted) return;

    final messages = Platform.isWindows
        ? null
        : AndroidAuthMessages(
            signInTitle: context.l10n.biometricSignInTitle,
            signInHint: '',
            cancelButton: context.l10n.biometricCancelButton,
          );
    final error = await controller.enableBiometrics(
      password,
      reason: Platform.isWindows
          ? context.l10n.windowsHelloPromptEnable
          : context.l10n.biometricsPromptEnable,
      messages: messages,
    );
    if (!context.mounted || error == 'biometricsCancelled') return;
    showSettingsMessage(
      context,
      error == null
          ? context.l10n.biometricsEnabledMsg
          : biometricsMessage(context.l10n, error),
    );
  }

  Future<void> _changeMasterPassword(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final hadBiometrics = settings.biometricsEnabled;
    final outcome = await showDialog<ChangeMasterPasswordOutcome?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangeMasterPasswordDialog(),
    );
    if (!context.mounted || outcome == null) return;

    if (outcome == ChangeMasterPasswordOutcome.success ||
        outcome == ChangeMasterPasswordOutcome.successLegacyRequired) {
      if (context.mounted) {
        await ref
            .read(sessionControllerProvider.notifier)
            .lock(reason: LockReason.passwordChanged);
      }
      if (context.mounted) {
        showSettingsMessage(
          context,
          hadBiometrics
              ? context.l10n.masterPasswordChangedBiometricsOff
              : context.l10n.masterPasswordChanged,
        );
      }
    }
  }
}
