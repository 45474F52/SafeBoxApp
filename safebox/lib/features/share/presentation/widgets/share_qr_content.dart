import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/share_ticket.dart';

class ShareQrContent extends StatelessWidget {
  const ShareQrContent({
    super.key,
    required this.ticket,
    required this.remaining,
    required this.onCopyKey,
    required this.onClose,
  });

  final ShareTicket ticket;
  final Duration remaining;
  final VoidCallback onCopyKey;
  final VoidCallback onClose;

  static const _validMinutes = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: QrImageView(
              data: ticket.qrData,
              version: QrVersions.auto,
              size: 260,
              errorCorrectionLevel: QrErrorCorrectLevel.L,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.shareExpiresIn(_formatLeft(remaining)),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          Text(context.l10n.shareKeyLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SelectableText(
            ticket.decryptionKey,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: 'monospace',
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onCopyKey,
            icon: const Icon(Icons.copy_outlined),
            label: Text(context.l10n.shareCopyKey),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber, color: scheme.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.shareWarning(_validMinutes),
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onClose,
              child: Text(context.l10n.shareClose),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatLeft(Duration d) {
  final total = d.isNegative ? 0 : d.inSeconds;
  final m = (total ~/ 60).toString().padLeft(2, '0');
  final sec = (total % 60).toString().padLeft(2, '0');
  return '$m:$sec';
}
