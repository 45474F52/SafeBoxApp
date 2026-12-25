import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/notifications_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_value_tile.dart';
import 'package:safebox/shared/widgets/app_dropdown.dart';

const _hourOptions = <int>[0, 24, 72, 168, 720];
const _masterDayOptions = <int>[30, 90, 180, 365];
const _backupDayOptions = <int>[7, 14, 30, 60, 90];

class NotificationsPeriodsSection extends ConsumerWidget {
  const NotificationsPeriodsSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notificationsControllerProvider.notifier);
    final enabled = settings.notificationsEnabled;

    return SettingsSection(
      title: context.l10n.notificationsPeriodsSection,
      children: [
        SettingsValueTile(
          icon: Icons.cloud_outlined,
          title: context.l10n.notificationsHibpInterval,
          subtitle: context.l10n.notificationsHibpIntervalHint,
          enabled: enabled,
          control: _PeriodDropdown(
            value: settings.hibpCheckIntervalHours,
            base: _hourOptions,
            isHours: true,
            onChanged: (value) => saveSetting(
              context,
              () => controller.setHibpIntervalHours(value),
            ),
          ),
        ),
        SettingsValueTile(
          icon: Icons.password_outlined,
          title: context.l10n.notificationsWeakReusedInterval,
          enabled: enabled,
          control: _PeriodDropdown(
            value: settings.weakReusedReminderIntervalHours,
            base: _hourOptions,
            isHours: true,
            onChanged: (value) => saveSetting(
              context,
              () => controller.setWeakReusedIntervalHours(value),
            ),
          ),
        ),
        SettingsValueTile(
          icon: Icons.key_outlined,
          title: context.l10n.notificationsMasterReminderPeriod,
          enabled: enabled,
          control: _PeriodDropdown(
            value: settings.masterPasswordReminderDays,
            base: _masterDayOptions,
            isHours: false,
            onChanged: (value) => saveSetting(
              context,
              () => controller.setMasterReminderDays(value),
            ),
          ),
        ),
        SettingsValueTile(
          icon: Icons.cloud_upload_outlined,
          title: context.l10n.notificationsCloudBackupPeriod,
          enabled: enabled,
          control: _PeriodDropdown(
            value: settings.cloudBackupReminderDays,
            base: _backupDayOptions,
            isHours: false,
            onChanged: (value) => saveSetting(
              context,
              () => controller.setCloudBackupReminderDays(value),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeriodDropdown extends StatelessWidget {
  const _PeriodDropdown({
    required this.value,
    required this.base,
    required this.isHours,
    required this.onChanged,
  });

  final int value;
  final List<int> base;
  final bool isHours;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    // Нестандартное сохранённое значение не должно ронять dropdown.
    final values = <int>{...base, value}.toList()..sort();

    return AppDropdown<int>(
      value: value,
      options: [
        for (final option in values)
          AppDropdownOption(value: option, label: _label(context, option)),
      ],
      onChanged: onChanged,
    );
  }

  String _label(BuildContext context, int option) {
    if (isHours && option == 0) return context.l10n.notificationsIntervalOff;
    return isHours
        ? context.l10n.notificationsEveryHours(option)
        : context.l10n.notificationsEveryDays(option);
  }
}
