import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/sync/sync_service.dart';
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

    // SAS-диалог при появлении нового pending-запроса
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
          // Отчёт инициатора (только если есть принятые изменения)
          if (_shouldShowReport(state.report))
            SyncReportCard(
              report: state.report!,
              onDismiss: () =>
                  ref.read(syncControllerProvider.notifier).dismissReport(),
            ),
          // Отчёт принимающей стороны (пришёл через handleBatch)
          _IncomingReportSection(),
        ],
      ),
    );
  }

  bool _shouldShowReport(SyncReport? r) =>
      r != null && (r.applied > 0 || r.purged > 0 || r.conflicts.isNotEmpty);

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
      // approved == null → таймаут/смахивание, ничего не делаем
    });
  }
}

/// Отдельный виджет для отчёта принимающей стороны.
/// Читает lastIncomingReport из SyncService.
class _IncomingReportSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // syncServiceProvider экспонирует lastIncomingReport
    // (добавлено в предыдущем фиксе Корня 1)
    final incomingReport = ref.watch(
      syncServiceProvider.select((s) => s.lastIncomingReport),
    );

    if (!_shouldShow(incomingReport)) return const SizedBox.shrink();

    return SyncReportCard(
      report: incomingReport!,
      onDismiss: () {
        // Сброс incoming report на сервисе
        // (resetIncomingReport вызывается автоматически
        //  перед следующим обменом в _run)
      },
    );
  }

  bool _shouldShow(SyncReport? r) =>
      r != null && (r.applied > 0 || r.purged > 0 || r.conflicts.isNotEmpty);
}
