import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_qr_size.dart';
import 'package:safebox/core/share/share_config.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

class ShareQrContent extends StatelessWidget {
  const ShareQrContent({
    super.key,
    required this.ticket,
    required this.remaining,
    required this.onRefresh,
    required this.onClose,
  });

  final ShareTicket ticket;
  final Duration remaining;
  final VoidCallback onRefresh;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final expired = remaining.inMilliseconds <= 0;
    final secondsLeft = remaining.isNegative ? 0 : remaining.inSeconds;

    return CenteredScrollLayout(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: expired ? 0.25 : 1,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(12),
                  child: QrImageView(
                    data: ticket.qrData,
                    version: QrVersions.auto,
                    size: AppQrSize.standard,
                    errorCorrectionLevel: QrErrorCorrectLevel.L,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              if (expired)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.l10n.shareQrExpired,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (expired)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.shareRefreshQr),
              ),
            )
          else
            Text(
              context.l10n.shareExpiresInSeconds(secondsLeft),
              style: theme.textTheme.bodySmall,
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
                    context.l10n.shareWarningSeconds(
                      ShareConfig.qrTtl.inSeconds,
                    ),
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
