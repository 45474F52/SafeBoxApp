import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/sync/pairing/qr_pairing_payload.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/features/debug/presentation/log_screen.dart';
import 'package:safebox/features/sync/application/sync_controller.dart';
import 'package:safebox/features/sync/application/sync_error_messages.dart';
import 'package:safebox/features/sync/application/sync_streams.dart';
import 'package:safebox/features/sync/presentation/widgets/peer_tile.dart';
import 'package:safebox/features/sync/presentation/widgets/sync_report_card.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

class SyncScreen extends ConsumerStatefulWidget {
  final String? initialPairingPayload;

  const SyncScreen({super.key, this.initialPairingPayload});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  @override
  void initState() {
    super.initState();
    final raw = widget.initialPairingPayload;
    if (raw == null || raw.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _consumePairingPayload(raw);
    });
  }

  void _consumePairingPayload(String raw) {
    final payload = QrPairingPayload.tryParse(raw);
    if (payload == null) return;
    final peer = Peer(
      alias: payload.alias,
      ip: payload.ip,
      port: payload.port,
      fingerprint: payload.fingerprint,
      isPaired: false,
    );
    // reuse той же логики, что и в _scanQr
    ref
        .read(syncControllerProvider.notifier)
        .pairFromQr(peer, publicKey: payload.publicKey)
        .then((paired) {
          if (!mounted || paired == null) return;
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.syncQrAlreadyPaired(paired.alias)),
              duration: const Duration(seconds: 6),
              action: SnackBarAction(
                label: l10n.syncSync,
                onPressed: () =>
                    ref.read(syncControllerProvider.notifier).syncWith(paired),
              ),
            ),
          );
        });
  }

  Future<void> _scanQr() async {
    final payload = await context.push<QrPairingPayload>('/vault/sync/scan');
    if (!mounted || payload == null) return;
    final peer = Peer(
      alias: payload.alias,
      ip: payload.ip,
      port: payload.port,
      fingerprint: payload.fingerprint,
      isPaired: false,
    );
    final paired = await ref
        .read(syncControllerProvider.notifier)
        .pairFromQr(peer, publicKey: payload.publicKey);
    if (!mounted || paired == null) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.syncQrAlreadyPaired(paired.alias)),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: l10n.syncSync,
          onPressed: () =>
              ref.read(syncControllerProvider.notifier).syncWith(paired),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(syncControllerProvider);
    final peers = ref.watch(syncPeersProvider);

    // Снекбары: ошибки / информационные сообщения
    ref.listen(syncControllerProvider, (previous, next) {
      final key = next.messageKey;
      if (key == null || !mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(syncMessageByKey(l10n, key)),
          backgroundColor: next.isError
              ? Theme.of(context).colorScheme.errorContainer
              : null,
        ),
      );
      ref.read(syncControllerProvider.notifier).clearMessage();
    });

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.article_outlined),
              tooltip: l10n.syncLogs,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const LogsScreen()),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: l10n.syncRestart,
            onPressed: state.busy
                ? null
                : () => ref.read(syncControllerProvider.notifier).restart(),
          ),
        ],
      ),
      body: CenteredFormLayout(
        maxWidth: 900,
        child: Column(
          children: [
            if (state.busy) const LinearProgressIndicator(),
            _QrActions(
              busy: state.busy,
              onShow: () => context.push('/vault/sync/qr'),
              onScan: _scanQr,
            ),
            Expanded(
              child: peers.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(l10n.syncErrorNetwork)),
                data: (list) => list.isEmpty
                    ? Center(child: Text(l10n.syncPeersEmpty))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final peer = list[index];
                          final controller = ref.read(
                            syncControllerProvider.notifier,
                          );
                          return PeerTile(
                            key: ValueKey(peer.fingerprint),
                            peer: peer,
                            busy: state.busy,
                            onPair: () => controller.pair(peer),
                            onSync: () => controller.syncWith(peer),
                            onSendOnly: () => controller.syncWith(
                              peer,
                              decision: SyncDecision.sendOnly,
                            ),
                            onForget: () => controller.forget(peer),
                          );
                        },
                      ),
              ),
            ),
            if (state.report != null && state.report!.hasVisibleChanges)
              SyncReportCard(
                report: state.report!,
                onDismiss: () =>
                    ref.read(syncControllerProvider.notifier).dismissReport(),
              ),
            const _IncomingReportSection(),
          ],
        ),
      ),
    );
  }
}

/// Отчёт принимающей стороны. Реактивный через Notifier + stream.
class _IncomingReportSection extends ConsumerWidget {
  const _IncomingReportSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incomingReport = ref.watch(syncIncomingReportProvider);
    if (incomingReport == null || !incomingReport.hasVisibleChanges) {
      return const SizedBox.shrink();
    }
    return SyncReportCard(
      report: incomingReport,
      onDismiss: () => ref.read(syncIncomingReportProvider.notifier).dismiss(),
    );
  }
}

class _QrActions extends StatelessWidget {
  const _QrActions({
    required this.busy,
    required this.onShow,
    required this.onScan,
  });

  final bool busy;
  final VoidCallback onShow;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mobile = PlatformExtensions.isMobile;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: busy ? null : onShow,
              icon: const Icon(Icons.qr_code),
              label: Text(l10n.syncQrShow),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: busy ? null : onScan,
              icon: Icon(mobile ? Icons.qr_code_scanner : Icons.image_outlined),
              label: Text(mobile ? l10n.syncQrScan : l10n.syncQrImport),
            ),
          ),
        ],
      ),
    );
  }
}
