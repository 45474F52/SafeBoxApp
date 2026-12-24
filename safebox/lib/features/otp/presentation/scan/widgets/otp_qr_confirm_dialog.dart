import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';

class OtpQrConfirmDialog extends StatelessWidget {
  const OtpQrConfirmDialog({
    super.key,
    required this.issuer,
    required this.account,
    required this.algorithmLabel,
    required this.digits,
    required this.periodSeconds,
  });
  final String issuer;
  final String account;
  final String algorithmLabel;
  final int digits;
  final int periodSeconds;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.otpQrConfirmTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Row(
              label: context.l10n.otpFieldIssuer,
              value: issuer.isEmpty ? '—' : issuer,
            ),
            _Row(
              label: context.l10n.otpFieldAccount,
              value: account.isEmpty ? '—' : account,
            ),
            _Row(label: context.l10n.otpFieldAlgorithm, value: algorithmLabel),
            _Row(label: context.l10n.otpFieldDigits, value: '$digits'),
            _Row(
              label: context.l10n.otpFieldPeriod,
              value: '$periodSeconds ${context.l10n.otpSecondsSuffix}',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.otpAdd),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
