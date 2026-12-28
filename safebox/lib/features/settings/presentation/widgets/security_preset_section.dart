import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/biometrics_messages.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/biometrics_password_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/screenshot_protection_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/security_preset_confirm_dialog.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

/// Блок «Быстрая настройка безопасности»: 3 карточки-пресета.
class SecurityPresetSection extends ConsumerWidget {
  const SecurityPresetSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final supported = ref.watch(biometricsAvailabilityProvider).value ?? false;

    return SettingsSection(
      title: l10n.securityPresetSection,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            l10n.securityPresetSectionHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          // ListView даёт неограниченную высоту; stretch без IntrinsicHeight
          // превращается в tight-бесконечность → assert BoxConstraints.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _PresetCard(
                    icon: Icons.lock_open_outlined,
                    label: l10n.securityPresetWeak,
                    hint: l10n.securityPresetWeakHint,
                    selected: settings.securityPreset == SecurityPreset.weak,
                    onTap: () => _selectPreset(
                      context,
                      ref,
                      SecurityPreset.weak,
                      supported,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _PresetCard(
                    icon: Icons.shield_outlined,
                    label: l10n.securityPresetMedium,
                    hint: l10n.securityPresetMediumHint,
                    selected: settings.securityPreset == SecurityPreset.medium,
                    onTap: () => _selectPreset(
                      context,
                      ref,
                      SecurityPreset.medium,
                      supported,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _PresetCard(
                    icon: Icons.verified_user_outlined,
                    label: l10n.securityPresetStrong,
                    hint: l10n.securityPresetStrongHint,
                    selected: settings.securityPreset == SecurityPreset.strong,
                    onTap: () => _selectPreset(
                      context,
                      ref,
                      SecurityPreset.strong,
                      supported,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Text(
            l10n.securityPresetCurrent(
              securityPresetLabel(l10n, settings.securityPreset),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectPreset(
    BuildContext context,
    WidgetRef ref,
    SecurityPreset preset,
    bool biometricsSupported,
  ) async {
    if (preset == settings.securityPreset) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SecurityPresetConfirmDialog(
        current: settings,
        preset: preset,
        biometricsAvailable: biometricsSupported,
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref
        .read(settingsControllerProvider.notifier)
        .applySecurityPreset(preset);
    if (!context.mounted) return;

    if (!result.ok) {
      showSettingsMessage(context, context.l10n.securityPresetApplyError);
      return;
    }

    showSettingsMessage(
      context,
      context.l10n.securityPresetApplied(
        securityPresetLabel(context.l10n, preset),
      ),
    );

    await showScreenshotProtectionFeedback(
      context,
      result.screenshot,
      enabled: preset != SecurityPreset.weak,
    );
    if (!context.mounted) return;

    if (preset == SecurityPreset.strong && biometricsSupported) {
      await _offerBiometrics(context, ref);
    }
  }

  /// Strong: предлагаем включить биометрию (пароль → системный промпт).
  /// Отмена/пропуск не откатывает пресет.
  Future<void> _offerBiometrics(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsControllerProvider).value;
    if (current == null || current.biometricsEnabled) return;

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
    final error = await ref
        .read(settingsControllerProvider.notifier)
        .enableBiometrics(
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
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.icon,
    required this.label,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(12);

    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: selected ? scheme.primaryContainer : null,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? scheme.onPrimaryContainer : scheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hint,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
