import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/change_master_password_controller.dart';
import 'package:safebox/features/settings/application/master_password_reminder_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/change_master_password_dialog.dart';

class MasterPasswordReminderHost extends ConsumerStatefulWidget {
  const MasterPasswordReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MasterPasswordReminderHost> createState() =>
      _MasterPasswordReminderHostState();
}

class _MasterPasswordReminderHostState
    extends ConsumerState<MasterPasswordReminderHost> {
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(masterPasswordReminderControllerProvider.notifier).evaluate();
    });
  }

  Future<void> _show(MasterPasswordReminderState state) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    ref.read(masterPasswordReminderControllerProvider.notifier).consume();
    try {
      final change = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          icon: const Icon(Icons.password_outlined),
          title: Text(context.l10n.masterPasswordReminderTitle),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              state.isWeak
                  ? context.l10n.masterPasswordReminderWeakMessage(state.days)
                  : context.l10n.masterPasswordReminderMessage(state.days),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(context.l10n.masterPasswordReminderLater),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(context.l10n.masterPasswordReminderChange),
            ),
          ],
        ),
      );

      if (!mounted || change != true) return;

      final outcome = await showDialog<ChangeMasterPasswordOutcome?>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const ChangeMasterPasswordDialog(),
      );

      if (!mounted || outcome == null) return;

      if (outcome == ChangeMasterPasswordOutcome.success ||
          outcome == ChangeMasterPasswordOutcome.successLegacyRequired) {
        if (context.mounted) {
          await ref
              .read(sessionControllerProvider.notifier)
              .lock(reason: LockReason.passwordChanged);
        }

        if (mounted) {
          ref.invalidate(settingsControllerProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.masterPasswordChanged)),
          );
        }
      }
    } finally {
      _dialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MasterPasswordReminderState>(
      masterPasswordReminderControllerProvider,
      (_, next) {
        if (next.pending) _show(next);
      },
    );
    return widget.child;
  }
}
