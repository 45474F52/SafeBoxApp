import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/notifications/notification_preferences.dart';
import 'package:safebox/features/settings/application/notifications_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

/// Типы показываем только для включённых категорий.
class NotificationsTypesSection extends ConsumerWidget {
  const NotificationsTypesSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!settings.notificationsEnabled) return const SizedBox.shrink();
    final l10n = context.l10n;

    return Column(
      children: [
        if (settings.securityNotificationsEnabled)
          SettingsSection(
            title: l10n.notificationsTypesSecurity,
            children: const [
              _TypeTile(type: NotificationType.hibpLeak),
              _TypeTile(type: NotificationType.weakReused),
            ],
          ),
        if (settings.syncNotificationsEnabled)
          SettingsSection(
            title: l10n.notificationsTypesSync,
            children: const [
              _TypeTile(type: NotificationType.pairingRequest),
              _TypeTile(type: NotificationType.syncCompleted),
            ],
          ),
        if (settings.remindersNotificationsEnabled)
          SettingsSection(
            title: l10n.notificationsTypesReminders,
            children: const [
              _TypeTile(type: NotificationType.masterPasswordReminder),
              _TypeTile(type: NotificationType.legacyInactivityWarning),
              _TypeTile(type: NotificationType.legacyActivation),
              _TypeTile(type: NotificationType.cloudBackupReminder),
            ],
          ),
      ],
    );
  }
}

class _TypeTile extends ConsumerWidget {
  const _TypeTile({required this.type});

  final NotificationType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      settingsControllerProvider.select((s) => s.value),
    );
    final value = settings?.typeEnabled(type) ?? true;

    return SwitchListTile(
      secondary: Icon(_icon(type)),
      title: Text(_label(type, context.l10n)),
      subtitle: Text(_hint(type, context.l10n)),
      value: value,
      onChanged: (next) => saveSetting(
        context,
        () => ref
            .read(notificationsControllerProvider.notifier)
            .setType(type, next),
      ),
    );
  }
}

IconData _icon(NotificationType type) => switch (type) {
  NotificationType.hibpLeak => Icons.cloud_outlined,
  NotificationType.weakReused => Icons.password_outlined,
  NotificationType.masterPasswordReminder => Icons.key_outlined,
  NotificationType.pairingRequest => Icons.devices_other_outlined,
  NotificationType.legacyInactivityWarning => Icons.hourglass_bottom,
  NotificationType.legacyActivation => Icons.report_problem_outlined,
  NotificationType.syncCompleted => Icons.sync,
  NotificationType.cloudBackupReminder => Icons.cloud_upload_outlined,
};

String _label(NotificationType type, AppLocalizations s) => switch (type) {
  NotificationType.hibpLeak => s.notificationTypeHibp,
  NotificationType.weakReused => s.notificationTypeWeakReused,
  NotificationType.masterPasswordReminder => s.notificationTypeMasterPassword,
  NotificationType.pairingRequest => s.notificationTypePairing,
  NotificationType.legacyInactivityWarning => s.notificationTypeLegacyWarning,
  NotificationType.legacyActivation => s.notificationTypeLegacyActivation,
  NotificationType.syncCompleted => s.notificationTypeSyncCompleted,
  NotificationType.cloudBackupReminder => s.notificationTypeCloudBackup,
};

String _hint(NotificationType type, AppLocalizations s) => switch (type) {
  NotificationType.hibpLeak => s.notificationTypeHibpHint,
  NotificationType.weakReused => s.notificationTypeWeakReusedHint,
  NotificationType.masterPasswordReminder =>
    s.notificationTypeMasterPasswordHint,
  NotificationType.pairingRequest => s.notificationTypePairingHint,
  NotificationType.legacyInactivityWarning =>
    s.notificationTypeLegacyWarningHint,
  NotificationType.legacyActivation => s.notificationTypeLegacyActivationHint,
  NotificationType.syncCompleted => s.notificationTypeSyncCompletedHint,
  NotificationType.cloudBackupReminder => s.notificationTypeCloudBackupHint,
};
