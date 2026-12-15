import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';

enum LegacyKitDecision { regenerate, disable }

Future<LegacyKitDecision?> showLegacyKitDecisionDialog(BuildContext context) =>
    showDialog<LegacyKitDecision>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _LegacyKitDecisionDialog(),
    );

class _LegacyKitDecisionDialog extends StatelessWidget {
  const _LegacyKitDecisionDialog();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        icon: const Icon(Icons.shield_outlined),
        title: Text(context.l10n.legacyDecisionTitle),
        content: Text(context.l10n.legacyDecisionMessage),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(LegacyKitDecision.disable),
            child: Text(context.l10n.legacyDisableKit),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(LegacyKitDecision.regenerate),
            child: Text(context.l10n.legacyRegenerateKit),
          ),
        ],
      ),
    );
  }
}

Future<void> showLegacyDisabledWarningDialog(BuildContext context) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _LegacyDisabledWarningDialog(),
    );

class _LegacyDisabledWarningDialog extends StatelessWidget {
  const _LegacyDisabledWarningDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(
        Icons.warning_amber_rounded,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(context.l10n.legacyDisabledWarningTitle),
      content: Text(context.l10n.legacyDisabledNoRecovery),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.legacyWarningOk),
        ),
      ],
    );
  }
}
