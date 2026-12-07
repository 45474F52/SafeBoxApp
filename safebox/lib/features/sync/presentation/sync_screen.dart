import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/features/debug/presentation/log_screen.dart';
import 'package:safebox/features/sync/application/sync_controller.dart';
import 'package:safebox/features/sync/application/sync_error_messages.dart';
import 'package:safebox/features/sync/application/sync_streams.dart';
import 'package:safebox/features/sync/presentation/widgets/pairing_sas_dialog.dart';
import 'package:safebox/features/sync/presentation/widgets/peer_tile.dart';
import 'package:safebox/features/sync/presentation/widgets/sync_report_card.dart';

class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  String? _dialogSession;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(syncControllerProvider);
    final peers = ref.watch(syncPeersProvider);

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

    ref.listen(syncPendingPairingsProvider, (_, next) {
      final requests = next.value;
      if (requests != null && requests.isNotEmpty) {
        _showPairing(requests.first);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.syncTab),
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
      body: Column(
        children: [
          if (state.busy) const LinearProgressIndicator(),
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
    );
  }

  void _showPairing(PairingRequest request) {
    if (_dialogSession != null) return;
    _dialogSession = request.sessionId;
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PairingSasDialog(request: request),
    ).then((approved) async {
      _dialogSession = null;
      if (!mounted) return;
      final controller = ref.read(syncControllerProvider.notifier);
      if (approved == true) {
        await controller.approve(request.sessionId);
      } else if (approved == false) {
        await controller.reject(request.sessionId);
      }
    });
  }
}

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
