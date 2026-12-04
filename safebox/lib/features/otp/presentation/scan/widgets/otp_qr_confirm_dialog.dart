import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';

/// Подтверждение добавления из QR. Секрет не показываем никогда.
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
    final s = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(s.otpQrConfirmTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Row(label: s.otpFieldIssuer, value: issuer.isEmpty ? '—' : issuer),
            _Row(
              label: s.otpFieldAccount,
              value: account.isEmpty ? '—' : account,
            ),
            _Row(label: s.otpFieldAlgorithm, value: algorithmLabel),
            _Row(label: s.otpFieldDigits, value: '$digits'),
            _Row(
              label: s.otpFieldPeriod,
              value: '$periodSeconds ${s.otpSecondsSuffix}',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(s.otpAdd),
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
