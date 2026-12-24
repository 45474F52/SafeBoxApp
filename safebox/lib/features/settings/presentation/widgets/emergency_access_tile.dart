import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';

class EmergencyAccessTile extends ConsumerWidget {
  const EmergencyAccessTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final status = ref.watch(emergencyAccessConfigProvider);

    final config = status.value;
    final hasError = status.hasError;

    final String subtitle;
    final IconData icon;
    final Color iconColor;

    if (hasError) {
      subtitle = context.l10n.emergencyStatusError;
      icon = Icons.error_outline;
      iconColor = scheme.error;
    } else if (status.isLoading) {
      return ListTile(
        leading: const Icon(Icons.family_restroom_outlined),
        title: Text(context.l10n.settingsEmergencyAccess),
        subtitle: const SizedBox(
          height: 12,
          child: LinearProgressIndicator(minHeight: 4),
        ),
      );
    } else if (config == null) {
      subtitle = context.l10n.emergencyStatusNotConfigured;
      icon = Icons.warning_amber;
      iconColor = scheme.error;
    } else if (!config.isEnabled) {
      subtitle = context.l10n.emergencyStatusDisabled;
      icon = Icons.toggle_off_outlined;
      iconColor = scheme.onSurfaceVariant;
    } else {
      subtitle = context.l10n.emergencyStatusActive(
        config.inactivityDays,
        config.threshold,
        config.totalShares,
      );
      icon = Icons.verified_user_outlined;
      iconColor = scheme.primary;
    }

    return ListTile(
      leading: const Icon(Icons.family_restroom_outlined),
      title: Text(context.l10n.settingsEmergencyAccess),
      subtitle: Text(subtitle),
      trailing: Icon(icon, color: iconColor),
      onTap: () => context.push('/recovery/emergency-setup'),
    );
  }
}
