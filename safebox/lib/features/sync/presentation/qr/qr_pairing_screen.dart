import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/providers/sync_qr_providers.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/features/sync/application/sync_error_messages.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';

/// «Показать QR»: публичный payload текущего устройства.
/// Refresh перечитывает ip/port/identity без ротации ключей.
class QrPairingScreen extends ConsumerWidget {
  const QrPairingScreen({super.key});

  static const _maxWidth = 420.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final payload = ref.watch(syncQrPayloadProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncQrShowTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: payload.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => AppErrorRetry(
              message: error is SyncException
                  ? syncErrorMessage(l10n, error)
                  : l10n.syncErrorUnknown,
              retryLabel: l10n.commonRetry,
              onRetry: () => ref.invalidate(syncQrPayloadProvider),
            ),
            data: (data) => _QrContent(
              payload: data,
              onRefresh: () => ref.invalidate(syncQrPayloadProvider),
            ),
          ),
        ),
      ),
    );
  }
}

class _QrContent extends StatelessWidget {
  const _QrContent({required this.payload, required this.onRefresh});

  final String payload;
  final VoidCallback onRefresh;

  static const _qrSize = 260.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Белый фон всегда: QR должен читаться и в тёмной теме.
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: QrImageView(
                data: payload,
                version: QrVersions.auto,
                size: _qrSize,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.syncQrShowHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.syncQrRefresh),
          ),
        ],
      ),
    );
  }
}
