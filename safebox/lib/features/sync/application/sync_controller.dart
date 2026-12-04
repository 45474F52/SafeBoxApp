import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/sync/pairing_service.dart';
import 'package:safebox/domain/sync/sync_service.dart';
import 'package:safebox/features/sync/application/sync_view_state.dart';

final syncControllerProvider = NotifierProvider<SyncController, SyncViewState>(
  SyncController.new,
);

final class SyncController extends Notifier<SyncViewState> {
  SyncReport? _report;

  @override
  SyncViewState build() => const SyncViewState();

  void clearMessage() => state = state.copyWith(messageKey: null);

  /// Фаза 1–4. SAS придёт через pendingRequests → диалог покажет экран.
  Future<void> pair(Peer peer) => _run(() async {
    await ref.read(pairingServiceProvider).requestPairing(peer);
    return null;
  });

  Future<void> approve(String sessionId) => _run(() async {
    await ref.read(pairingServiceProvider).approve(sessionId);
    return 'syncPairedOk';
  });

  Future<void> reject(String sessionId) => _run(() async {
    await ref.read(pairingServiceProvider).reject(sessionId);
    return 'syncErrorPairingRejected';
  });

  Future<void> syncWith(
    Peer peer, {
    SyncDecision decision = SyncDecision.fullSync,
  }) => _run(() async {
    final result = await ref
        .read(syncServiceProvider)
        .sync(peer, decision: decision);
    _report = result.report;
    return result.report.hasConflicts ? 'syncResultConflicts' : 'syncResultOk';
  });

  Future<void> forget(Peer peer) => _run(() async {
    await ref.read(pairedDevicesRepositoryProvider).remove(peer.fingerprint);
    return 'syncDeviceForgotten';
  });

  Future<void> restart() => _run(() async {
    final service = ref.read(syncServiceProvider);
    await service.stop();
    await service.start();
    return 'syncRestarted';
  });

  Future<void> _run(Future<String?> Function() action) async {
    if (state.busy) return;
    state = state.copyWith(busy: true, messageKey: null, isError: false);
    try {
      final key = await action();
      state = state.copyWith(busy: false, messageKey: key, report: _report);
    } on SyncException catch (e) {
      state = state.copyWith(
        busy: false,
        messageKey: syncErrorMessageKey(e),
        isError: true,
      );
    } catch (e) {
      AppLogger.error('Sync UI action failed (${e.runtimeType})');
      state = state.copyWith(
        busy: false,
        messageKey: 'syncErrorUnknown',
        isError: true,
      );
    }
  }
}
