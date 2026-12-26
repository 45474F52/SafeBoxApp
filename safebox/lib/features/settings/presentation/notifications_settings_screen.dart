import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/platform/system_settings.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/notifications/notification_preferences.dart';
import 'package:safebox/features/settings/application/notifications_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/notifications_checks_section.dart';
import 'package:safebox/features/settings/presentation/widgets/notifications_periods_section.dart';
import 'package:safebox/features/settings/presentation/widgets/notifications_quiet_hours_section.dart';
import 'package:safebox/features/settings/presentation/widgets/notifications_types_section.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';
import 'package:safebox/shared/widgets/app_snackbar.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsControllerProvider);

    ref.listen<NotificationsState>(notificationsControllerProvider, (
      prev,
      next,
    ) {
      final key = next.messageKey;
      if (key == null || key == prev?.messageKey) return;

      if (key == 'notificationsPermissionDenied') {
        // Отказ разрешения: пояснение + кнопка открытия системных настроек.
        AppSnackBar.show(
          context,
          context.l10n.notificationsPermissionDenied,
          type: AppSnackBarType.error,
          actionLabel: context.l10n.notificationsOpenSettings,
          onAction: SystemSettings.openNotificationSettings,
          duration: const Duration(seconds: 6),
        );
      } else {
        showSettingsMessage(context, _message(context, key));
      }
      ref.read(notificationsControllerProvider.notifier).dismissMessage();
    });

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.notificationsTitle)),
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
              _GeneralSection(settings: settings),
              NotificationsTypesSection(settings: settings),
              NotificationsPeriodsSection(settings: settings),
              NotificationsQuietHoursSection(settings: settings),
              const NotificationsChecksSection(),
            ],
          ),
        ),
      ),
    );
  }

  String _message(BuildContext context, String key) => switch (key) {
    'notificationsCheckDone' => context.l10n.notificationsCheckDone,
    'notificationsCheckFailed' => context.l10n.notificationsCheckFailed,
    'notificationsUnlockRequired' => context.l10n.notificationsUnlockRequired,
    'notificationsPermissionDenied' =>
      context.l10n.notificationsPermissionDenied,
    _ => context.l10n.settingsSaveFailed,
  };
}

class _GeneralSection extends ConsumerWidget {
  const _GeneralSection({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notificationsControllerProvider.notifier);
    final enabled = settings.notificationsEnabled;

    return SettingsSection(
      title: context.l10n.notificationsGeneralSection,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_outlined),
          title: Text(context.l10n.notificationsEnabled),
          subtitle: Text(context.l10n.notificationsEnabledHint),
          value: enabled,
          // Без saveSetting: сообщения (включая отказ разрешения)
          // приходят через state.messageKey → ref.listen выше.
          onChanged: (value) => controller.setEnabled(value),
        ),
        const Divider(height: 1),
        _CategoryTile(
          category: NotificationCategory.security,
          icon: Icons.shield_outlined,
          title: context.l10n.notificationsCategorySecurity,
          subtitle: context.l10n.notificationsCategorySecurityHint,
          value: settings.securityNotificationsEnabled,
          enabled: enabled,
        ),
        _CategoryTile(
          category: NotificationCategory.sync,
          icon: Icons.sync,
          title: context.l10n.notificationsCategorySync,
          subtitle: context.l10n.notificationsCategorySyncHint,
          value: settings.syncNotificationsEnabled,
          enabled: enabled,
        ),
        _CategoryTile(
          category: NotificationCategory.reminders,
          icon: Icons.alarm_outlined,
          title: context.l10n.notificationsCategoryReminders,
          subtitle: context.l10n.notificationsCategoryRemindersHint,
          value: settings.remindersNotificationsEnabled,
          enabled: enabled,
        ),
      ],
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    required this.category,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.enabled,
  });

  final NotificationCategory category;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value && enabled,
      // Без saveSetting: отказ разрешения и ошибки сохранения
      // приходят через state.messageKey контроллера.
      onChanged: enabled
          ? (next) => ref
                .read(notificationsControllerProvider.notifier)
                .setCategory(category, next)
          : null,
    );
  }
}
