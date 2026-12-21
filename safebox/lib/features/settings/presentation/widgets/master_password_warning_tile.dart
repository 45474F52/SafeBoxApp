import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/change_master_password_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/change_master_password_dialog.dart';

/// Только когда флаг = weak. null (старые пользователи) — тихо.
class MasterPasswordWarningTile extends ConsumerWidget {
  const MasterPasswordWarningTile({super.key, required this.strength});

  final MasterPasswordStrength? strength;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (strength != MasterPasswordStrength.weak) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return InkWell(
      onTap: () => _change(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCramped = constraints.maxWidth < 320;

            final textColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.settingsMasterPasswordWeak,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.settingsMasterPasswordWeakHint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );

            final actionButton = TextButton(
              onPressed: () => _change(context, ref),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(context.l10n.settingsMasterPasswordWeakAction),
            );

            Widget content = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Icon(Icons.warning_amber_rounded, color: scheme.error),
                ),
                const SizedBox(width: 16),
                Expanded(child: textColumn),
              ],
            );

            if (isCramped) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  content,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerRight, child: actionButton),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: content),
                const SizedBox(width: 12),
                actionButton,
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final outcome = await showDialog<ChangeMasterPasswordOutcome?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangeMasterPasswordDialog(),
    );

    if (!context.mounted || outcome == null) return;

    if (outcome == ChangeMasterPasswordOutcome.success ||
        outcome == ChangeMasterPasswordOutcome.successLegacyRequired) {
      if (context.mounted) {
        await ref
            .read(sessionControllerProvider.notifier)
            .lock(reason: LockReason.passwordChanged);
      }

      if (context.mounted) {
        ref.invalidate(settingsControllerProvider);
      }
    }
  }
}
