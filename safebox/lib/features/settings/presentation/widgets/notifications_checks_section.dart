import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/settings/application/notifications_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/settings_section.dart';

class NotificationsChecksSection extends ConsumerWidget {
  const NotificationsChecksSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsControllerProvider);
    final controller = ref.read(notificationsControllerProvider.notifier);

    return SettingsSection(
      title: context.l10n.notificationsChecksSection,
      children: [
        _RunTile(
          icon: Icons.cloud_outlined,
          title: context.l10n.notificationsRunHibp,
          busy: state.running == NotificationsCheck.hibp,
          enabled: !state.isBusy,
          onTap: controller.runHibp,
        ),
        _RunTile(
          icon: Icons.password_outlined,
          title: context.l10n.notificationsRunWeakReused,
          busy: state.running == NotificationsCheck.weakReused,
          enabled: !state.isBusy,
          onTap: controller.runWeakReused,
        ),
        _RunTile(
          icon: Icons.alarm_outlined,
          title: context.l10n.notificationsRunReminders,
          busy: state.running == NotificationsCheck.reminders,
          enabled: !state.isBusy,
          onTap: controller.runReminders,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(
            context.l10n.notificationsChecksHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _RunTile extends StatelessWidget {
  const _RunTile({
    required this.icon,
    required this.title,
    required this.busy,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool busy;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      enabled: enabled,
      onTap: enabled ? onTap : null,
      trailing: busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.play_arrow),
    );
  }
}
