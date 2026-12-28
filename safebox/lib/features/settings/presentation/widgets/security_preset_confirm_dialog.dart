import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/security_presets.dart';

String securityPresetLabel(AppLocalizations l10n, SecurityPreset preset) =>
    switch (preset) {
      SecurityPreset.weak => l10n.securityPresetWeak,
      SecurityPreset.medium => l10n.securityPresetMedium,
      SecurityPreset.strong => l10n.securityPresetStrong,
      SecurityPreset.custom => l10n.securityPresetCustom,
    };

/// Чистый UI: показывает перечень изменений, возвращает true/false.
class SecurityPresetConfirmDialog extends StatelessWidget {
  const SecurityPresetConfirmDialog({
    super.key,
    required this.current,
    required this.preset,
    required this.biometricsAvailable,
  });

  final AppSettings current;
  final SecurityPreset preset;
  final bool biometricsAvailable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final target = SecurityPresets.apply(preset, current);
    final rows = _changes(l10n, current, target);

    return AlertDialog(
      title: Text(
        l10n.securityPresetConfirmTitle(securityPresetLabel(l10n, preset)),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rows.isEmpty
                    ? l10n.securityPresetNoChanges
                    : l10n.securityPresetConfirmHint,
                style: theme.textTheme.bodyMedium,
              ),
              if (rows.isNotEmpty) const SizedBox(height: 12),
              ...rows,
              if (preset == SecurityPreset.strong &&
                  biometricsAvailable &&
                  !current.biometricsEnabled) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.securityPresetBiometricsOffer,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (preset == SecurityPreset.weak &&
                  current.biometricsEnabled) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.securityPresetBiometricsRemoveHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.securityPresetApply),
        ),
      ],
    );
  }

  List<Widget> _changes(AppLocalizations l10n, AppSettings a, AppSettings b) {
    final rows = <Widget>[];

    void row(String label, String from, String to, bool changed) {
      if (changed) rows.add(_ChangeRow(label: label, from: from, to: to));
    }

    String onOff(bool v) => v ? l10n.securityPresetOn : l10n.securityPresetOff;
    String lock(Duration? d) => d == null
        ? l10n.securityPresetNever
        : l10n.securityPresetMinutes(d.inMinutes);
    String clip(bool enabled, int seconds) =>
        enabled ? l10n.securityPresetSeconds(seconds) : l10n.securityPresetOff;

    row(
      l10n.securityPresetFieldAutoLock,
      lock(a.autoLockTimeout),
      lock(b.autoLockTimeout),
      a.autoLockTimeout != b.autoLockTimeout,
    );
    row(
      l10n.securityPresetFieldBiometrics,
      onOff(a.biometricsEnabled),
      onOff(b.biometricsEnabled),
      a.biometricsEnabled != b.biometricsEnabled,
    );
    row(
      l10n.securityPresetFieldScreenshot,
      onOff(a.screenshotProtectionEnabled),
      onOff(b.screenshotProtectionEnabled),
      a.screenshotProtectionEnabled != b.screenshotProtectionEnabled,
    );
    row(
      l10n.securityPresetFieldPrivacyCover,
      onOff(a.privacyCoverEnabled),
      onOff(b.privacyCoverEnabled),
      a.privacyCoverEnabled != b.privacyCoverEnabled,
    );
    row(
      l10n.securityPresetFieldClipboard,
      clip(a.clipboardClearEnabled, a.clipboardClearSeconds),
      clip(b.clipboardClearEnabled, b.clipboardClearSeconds),
      a.clipboardClearEnabled != b.clipboardClearEnabled ||
          (b.clipboardClearEnabled &&
              a.clipboardClearSeconds != b.clipboardClearSeconds),
    );
    row(
      l10n.securityPresetFieldCrossDevice,
      onOff(a.crossDeviceAutofillEnabled),
      onOff(b.crossDeviceAutofillEnabled),
      a.crossDeviceAutofillEnabled != b.crossDeviceAutofillEnabled,
    );
    row(
      l10n.securityPresetFieldCrossDeviceConfirmation,
      onOff(a.crossDeviceAutofillRequireConfirmation),
      onOff(b.crossDeviceAutofillRequireConfirmation),
      b.crossDeviceAutofillEnabled &&
          a.crossDeviceAutofillRequireConfirmation !=
              b.crossDeviceAutofillRequireConfirmation,
    );
    row(
      l10n.securityPresetFieldCrossDeviceBackground,
      onOff(a.crossDeviceAutofillBackgroundEnabled),
      onOff(b.crossDeviceAutofillBackgroundEnabled),
      a.crossDeviceAutofillBackgroundEnabled !=
          b.crossDeviceAutofillBackgroundEnabled,
    );

    final notificationsChanged =
        a.notificationsEnabled != b.notificationsEnabled ||
        a.securityNotificationsEnabled != b.securityNotificationsEnabled ||
        a.syncNotificationsEnabled != b.syncNotificationsEnabled ||
        a.remindersNotificationsEnabled != b.remindersNotificationsEnabled ||
        a.hibpLeakAlertEnabled != b.hibpLeakAlertEnabled ||
        a.weakReusedAlertEnabled != b.weakReusedAlertEnabled ||
        a.masterPasswordReminderEnabled != b.masterPasswordReminderEnabled ||
        a.pairingRequestAlertEnabled != b.pairingRequestAlertEnabled ||
        a.legacyInactivityWarningEnabled != b.legacyInactivityWarningEnabled ||
        a.legacyActivationAlertEnabled != b.legacyActivationAlertEnabled ||
        a.syncCompletedAlertEnabled != b.syncCompletedAlertEnabled ||
        a.cloudBackupReminderEnabled != b.cloudBackupReminderEnabled;
    row(
      l10n.securityPresetFieldNotifications,
      onOff(a.notificationsEnabled),
      b.notificationsEnabled && preset != SecurityPreset.weak
          ? l10n.securityPresetNotificationsAll
          : onOff(b.notificationsEnabled),
      notificationsChanged,
    );

    final weakRemindersA =
        a.weakReusedAlertEnabled && a.weakReusedReminderIntervalHours > 0;
    final weakRemindersB =
        b.weakReusedAlertEnabled && b.weakReusedReminderIntervalHours > 0;
    row(
      l10n.securityPresetFieldWeakReused,
      onOff(weakRemindersA),
      onOff(weakRemindersB),
      weakRemindersA != weakRemindersB,
    );

    return rows;
  }
}

class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.label, required this.from, required this.to});

  final String label;
  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Flexible(child: Text(from, style: theme.textTheme.bodyMedium)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.arrow_forward, size: 14),
              ),
              Flexible(
                child: Text(
                  to,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
