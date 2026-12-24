import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/theme/app_qr_size.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/features/sync/application/sync_error_messages.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_form_skeleton.dart';

/// «Показать QR»: публичный payload текущего устройства.
/// Refresh перечитывает ip/port/identity без ротации ключей.
class QrPairingScreen extends ConsumerWidget {
  const QrPairingScreen({super.key});

  static const _maxWidth = 420.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payload = ref.watch(syncQrPayloadProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.syncQrShowTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: payload.when(
            loading: () => const AppFormSkeleton(fieldCount: 2),
            error: (error, _) => AppErrorRetry(
              message: error is SyncException
                  ? syncErrorMessage(context.l10n, error)
                  : context.l10n.syncErrorUnknown,
              retryLabel: context.l10n.commonRetry,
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

  @override
  Widget build(BuildContext context) {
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
                size: AppQrSize.standard,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.syncQrShowHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.syncQrRefresh),
          ),
        ],
      ),
    );
  }
}
