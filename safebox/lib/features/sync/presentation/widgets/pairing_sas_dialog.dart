import 'package:flutter/material.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/pairing_request.dart';

/// Чистый UI: возвращает true (совпало) / false (отклонить).
class PairingSasDialog extends StatelessWidget {
  const PairingSasDialog({super.key, required this.request});

  final PairingRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final incoming = request.role == PairingRole.responder;
    return AlertDialog(
      title: Text(l10n.syncPairingTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(incoming ? l10n.syncPairingIncoming : l10n.syncPairingOutgoing),
          const SizedBox(height: 8),
          Text(request.alias, style: Theme.of(context).textTheme.titleMedium),
          Text('${request.ip}:${request.port}'),
          const SizedBox(height: 16),
          Text(l10n.syncPairingCode),
          const SizedBox(height: 4),
          SelectableText(
            request.sas,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              letterSpacing: 8,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.syncPairingCompare),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.syncPairingReject),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.syncPairingApprove),
        ),
      ],
    );
  }
}
