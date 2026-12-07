import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/change_master_passwords_dialog.dart';

/// Только когда флаг = weak. null (старые пользователи) — тихо.
class MasterPasswordWarningTile extends ConsumerWidget {
  const MasterPasswordWarningTile({super.key, required this.strength});

  final MasterPasswordStrength? strength;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (strength != MasterPasswordStrength.weak) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(Icons.warning_amber_rounded, color: scheme.error),
      title: Text(l10n.settingsMasterPasswordWeak),
      subtitle: Text(l10n.settingsMasterPasswordWeakHint),
      trailing: TextButton(
        onPressed: () => _change(context, ref),
        child: Text(l10n.settingsMasterPasswordWeakAction),
      ),
      onTap: () => _change(context, ref),
    );
  }

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangeMasterPasswordDialog(),
    );
    if (changed == true && context.mounted) {
      ref.invalidate(settingsControllerProvider);
    }
  }
}
