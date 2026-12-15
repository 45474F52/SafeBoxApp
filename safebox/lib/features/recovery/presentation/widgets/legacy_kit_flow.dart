import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/recovery/presentation/widgets/legacy_kit_dialogs.dart';

enum LegacyKitFlowOutcome { regenerated, disabled, aborted }

/// Общий post-reset flow для mnemonic-reset и emergency-recovery.
/// [regenerate] — null при успехе, иначе ключ ошибки (retry, ключ ещё жив).
/// [disable] — 'legacyDisabledNoRecovery' при успехе, иначе ключ ошибки.
Future<LegacyKitFlowOutcome> runLegacyKitDecisionFlow(
  BuildContext context, {
  required Future<String?> Function() regenerate,
  required Future<String?> Function() disable,
}) async {
  while (context.mounted) {
    final decision = await showLegacyKitDecisionDialog(context);
    if (!context.mounted) return LegacyKitFlowOutcome.aborted;

    switch (decision) {
      case LegacyKitDecision.regenerate:
        final error = await regenerate();
        if (!context.mounted) return LegacyKitFlowOutcome.aborted;
        if (error == null) return LegacyKitFlowOutcome.regenerated;
        _showErrorSnackBar(context, error);

      case LegacyKitDecision.disable:
        final result = await disable();
        if (!context.mounted) return LegacyKitFlowOutcome.aborted;
        if (result == 'legacyDisabledNoRecovery') {
          await showLegacyDisabledWarningDialog(context);
          if (!context.mounted) return LegacyKitFlowOutcome.aborted;
          return LegacyKitFlowOutcome.disabled;
        }
        if (result == null) return LegacyKitFlowOutcome.aborted;
        _showErrorSnackBar(context, result);

      case null:
        break; // диалог закрыт программно (redirect при lock) — цикл/выход
    }
  }
  return LegacyKitFlowOutcome.aborted;
}

void _showErrorSnackBar(BuildContext context, String key) {
  final message = switch (key) {
    'kitRegenerationFailed' => context.l10n.kitRegenerationFailed,
    'kitDisableFailed' => context.l10n.kitDisableFailed,
    _ => context.l10n.resetPasswordFailed,
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
        duration: const Duration(seconds: 2),
      ),
    );
}
