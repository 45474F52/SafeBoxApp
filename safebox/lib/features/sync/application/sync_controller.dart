import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/features/sync/application/sync_view_state.dart';

final syncControllerProvider = NotifierProvider<SyncController, SyncViewState>(
  SyncController.new,
);

final class SyncController extends Notifier<SyncViewState> {
  SyncReport? _report;

  @override
  SyncViewState build() => const SyncViewState();

  void clearMessage() => state = state.copyWith(messageKey: null);

  Future<void> pair(Peer peer) => _run(() async {
    final request = await ref.read(pairingServiceProvider).requestPairing(peer);
    return request.requiresApproval ? null : 'syncPairingAutoEstablished';
  });

  /// Сопряжение из QR. Возвращает Peer, если устройство уже доверено
  /// (экран показывает «Уже сопряжено» + «Синхронизировать»); иначе null:
  /// SAS-диалог покажет PairingDialogHost, ошибки уходят в messageKey.
  Future<Peer?> pairFromQr(Peer peer, {required String publicKey}) async {
    if (state.busy) return null;
    state = state.copyWith(busy: true, messageKey: null, isError: false);
    try {
      final pairing = ref.read(pairingServiceProvider);
      final stored = await ref
          .read(pairedDevicesRepositoryProvider)
          .getByFingerprint(peer.fingerprint);
      if (stored != null) {
        if (stored.publicKeyBase64 == publicKey) {
          state = state.copyWith(busy: false);
          return peer.copyWith(isPaired: true);
        }
        // Fingerprint доверен, но ключ другой — подмена/повреждение хранилища.
        state = state.copyWith(
          busy: false,
          messageKey: 'syncQrKeyMismatch',
          isError: true,
        );
        return null;
      }
      final request = await pairing.requestPairing(peer);
      if (request.fingerprint != peer.fingerprint) {
        await pairing.reject(request.sessionId);
        state = state.copyWith(
          busy: false,
          messageKey: 'syncQrFingerprintMismatch',
          isError: true,
        );
        return null;
      }
      state = state.copyWith(
        busy: false,
        messageKey: request.requiresApproval
            ? null
            : 'syncPairingAutoEstablished',
      );
      return null;
    } on SyncException catch (e) {
      state = state.copyWith(
        busy: false,
        messageKey: syncErrorMessageKey(e),
        isError: true,
      );
      return null;
    } catch (e) {
      AppLogger.error('QR pairing failed: ${e.runtimeType}');
      state = state.copyWith(
        busy: false,
        messageKey: 'syncErrorUnknown',
        isError: true,
      );
      return null;
    }
  }

  Future<void> approve(String sessionId) => _run(() async {
    await ref.read(pairingServiceProvider).approve(sessionId);
    return 'syncPairedOk';
  });

  Future<void> reject(String sessionId) => _run(() async {
    await ref.read(pairingServiceProvider).reject(sessionId);
    return 'syncPairingCancelled';
  });

  void dismissReport() {
    _report = null;
    state = state.copyWith(report: null);
  }

  Future<void> syncWith(
    Peer peer, {
    SyncDecision decision = SyncDecision.fullSync,
  }) => _run(notifyOnError: true, () async {
    try {
      final result = await ref
          .read(syncServiceProvider)
          .sync(peer, decision: decision);
      _report = result.report;
      unawaited(
        ref
            .read(notificationServiceProvider)
            .showSyncComplete(
              imported: result.report.imported,
              updated: result.report.updated,
              deleted: result.report.deleted,
              peerAlias: peer.alias,
            ),
      );
      await ref
          .read(auditLogRepositoryProvider)
          .log(
            AuditEventType.syncCompleted,
            details:
                'imported: ${result.report.imported}, '
                'updated: ${result.report.updated}, '
                'deleted: ${result.report.deleted}',
          );
      return result.report.hasConflicts
          ? 'syncResultConflicts'
          : 'syncResultOk';
    } catch (_) {
      await ref.read(auditLogRepositoryProvider).log(AuditEventType.syncFailed);
      rethrow;
    }
  });

  Future<void> forget(Peer peer) => _run(() async {
    await ref.read(pairingServiceProvider).forget(peer.fingerprint);
    return 'syncDeviceForgotten';
  });

  /// Транспорт принадлежит bootstrap'у, поэтому гасим его явно:
  /// service.stop() больше не останавливает сервер и анонс.
  Future<void> restart() => _run(() async {
    final service = ref.read(syncServiceProvider);
    final discovery = ref.read(discoveryServiceProvider);
    final server = ref.read(syncServerProvider);
    final port = ref.read(syncServerPortProvider);

    await service.stop();
    port.value = 0;
    await discovery.stop();
    await server.stop();
    await service.start();
    return 'syncRestarted';
  });

  Future<void> _run(
    Future<String?> Function() action, {
    bool notifyOnError = false,
  }) async {
    if (state.busy) return;
    state = state.copyWith(busy: true, messageKey: null, isError: false);
    try {
      final key = await action();
      state = state.copyWith(busy: false, messageKey: key, report: _report);
    } on SyncException catch (e) {
      final key = syncErrorMessageKey(e);
      if (notifyOnError) {
        unawaited(ref.read(notificationServiceProvider).showSyncError(key));
      }
      state = state.copyWith(busy: false, messageKey: key, isError: true);
    } catch (e, stack) {
      AppLogger.error('Sync UI action failed: ${e.runtimeType}');
      AppLogger.debug(stack.toString());
      if (notifyOnError) {
        unawaited(
          ref
              .read(notificationServiceProvider)
              .showSyncError('syncErrorUnknown'),
        );
      }
      state = state.copyWith(
        busy: false,
        messageKey: 'syncErrorUnknown',
        isError: true,
      );
    }
  }
}
