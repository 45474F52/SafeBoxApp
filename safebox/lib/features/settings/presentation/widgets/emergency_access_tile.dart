import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

class EmergencyAccessTile extends ConsumerWidget {
  const EmergencyAccessTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final status = ref.watch(emergencyAccessConfigProvider);

    final config = status.value;
    final hasError = status.hasError;

    final String subtitle;
    final IconData icon;
    final Color iconColor;

    if (hasError) {
      subtitle = l10n.emergencyStatusError;
      icon = Icons.error_outline;
      iconColor = scheme.error;
    } else if (status.isLoading) {
      subtitle = '—';
      icon = Icons.chevron_right;
      iconColor = scheme.onSurfaceVariant;
    } else if (config == null) {
      subtitle = l10n.emergencyStatusNotConfigured;
      icon = Icons.warning_amber;
      iconColor = scheme.error;
    } else if (!config.isEnabled) {
      subtitle = l10n.emergencyStatusDisabled;
      icon = Icons.toggle_off_outlined;
      iconColor = scheme.onSurfaceVariant;
    } else {
      subtitle = l10n.emergencyStatusActive(
        config.inactivityDays,
        config.threshold,
        config.totalShares,
      );
      icon = Icons.verified_user_outlined;
      iconColor = scheme.primary;
    }

    return ListTile(
      leading: const Icon(Icons.family_restroom_outlined),
      title: Text(l10n.settingsEmergencyAccess),
      subtitle: Text(subtitle),
      trailing: Icon(icon, color: iconColor),
      onTap: () => context.push('/recovery/emergency-setup'),
    );
  }
}
