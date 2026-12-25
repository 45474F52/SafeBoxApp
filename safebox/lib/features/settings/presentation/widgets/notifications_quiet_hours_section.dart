import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/features/settings/application/notifications_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_feedback.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';
import 'package:safebox/shared/widgets/app_dropdown.dart';

const _defaultStart = 1380; // 23:00
const _defaultEnd = 480; // 08:00
const _stepMinutes = 30;

class NotificationsQuietHoursSection extends ConsumerWidget {
  const NotificationsQuietHoursSection({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(notificationsControllerProvider.notifier);
    final enabled = settings.notificationsEnabled;
    final start = settings.quietHoursStartMinutes ?? _defaultStart;
    final end = settings.quietHoursEndMinutes ?? _defaultEnd;

    return SettingsSection(
      title: context.l10n.notificationsQuietHoursSection,
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.nightlight_outlined),
          title: Text(context.l10n.notificationsQuietHours),
          subtitle: Text(context.l10n.notificationsQuietHoursHint),
          value: settings.quietHoursEnabled,
          onChanged: enabled
              ? (value) => saveSetting(
                  context,
                  () => controller.setQuietHoursEnabled(value),
                )
              : null,
        ),
        if (settings.quietHoursEnabled) ...[
          _TimeTile(
            title: context.l10n.notificationsQuietHoursStart,
            minutes: start,
            enabled: enabled,
            onChanged: (value) => saveSetting(
              context,
              () => controller.setQuietHoursStart(value),
            ),
          ),
          _TimeTile(
            title: context.l10n.notificationsQuietHoursEnd,
            minutes: end,
            enabled: enabled,
            onChanged: (value) =>
                saveSetting(context, () => controller.setQuietHoursEnd(value)),
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(
            context.l10n.notificationsQuietHoursCriticalHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.title,
    required this.minutes,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final int minutes;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final values = <int>{
      for (var i = 0; i < 24 * 60; i += _stepMinutes) i,
      minutes,
    }.toList()..sort();

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: IgnorePointer(
        ignoring: !enabled,
        child: ListTile(
          leading: const Icon(Icons.schedule_outlined),
          title: Text(title),
          trailing: AppDropdown<int>(
            value: minutes,
            options: [
              for (final value in values)
                AppDropdownOption(value: value, label: _format(value)),
            ],
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  static String _format(int minutes) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }
}
