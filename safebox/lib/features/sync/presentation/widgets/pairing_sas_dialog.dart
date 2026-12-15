import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/pairing_request.dart';

/// Чистый UI: возвращает true (совпало) / false (отклонить).
class PairingSasDialog extends StatefulWidget {
  const PairingSasDialog({super.key, required this.request});

  final PairingRequest request;

  @override
  State<StatefulWidget> createState() => _PairingSasDialogState();
}

class _PairingSasDialogState extends State<PairingSasDialog> {
  Timer? _timer;
  late int _remaining = _secondsLeft();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remaining = _secondsLeft());
      if (_remaining <= 0) {
        _timer?.cancel();
        Navigator.of(context).pop();
      }
    });
  }

  int _secondsLeft() =>
      widget.request.expiresAt.difference(DateTime.now()).inSeconds;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final incoming = request.role == PairingRole.responder;
    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.syncPairingTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            incoming
                ? context.l10n.syncPairingIncoming
                : context.l10n.syncPairingOutgoing,
          ),
          const SizedBox(height: 8),
          Text(request.alias, style: Theme.of(context).textTheme.titleMedium),
          Text('${request.ip}:${request.port}'),
          const SizedBox(height: 16),
          Text(context.l10n.syncPairingCode),
          const SizedBox(height: 4),
          SelectableText(
            request.sas,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              letterSpacing: 8,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.syncPairingTimeLeft(_remaining),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Text(context.l10n.syncPairingCompare),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.syncPairingReject),
        ),
        FilledButton(
          onPressed: _remaining > 0
              ? () => Navigator.of(context).pop(true)
              : null,
          child: Text(context.l10n.syncPairingApprove),
        ),
      ],
    );
  }
}
