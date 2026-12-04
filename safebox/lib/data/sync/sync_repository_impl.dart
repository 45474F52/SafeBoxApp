import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_result.dart';
import 'package:safebox/domain/repositories/sync_repository.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/sync_service.dart';

final class SyncRepositoryImpl implements SyncRepository {
  const SyncRepositoryImpl({
    required SyncService sync,
    required DiscoveryService discovery,
  }) : _sync = sync,
       _discovery = discovery;

  final SyncService _sync;
  final DiscoveryService _discovery;

  @override
  Future<SyncResult> sync(SyncDecision decision) async {
    if (decision == SyncDecision.cancel) {
      return const SyncResult.cancelled(message: 'syncResultCancelled');
    }
    try {
      final peers = await _discovery.peers.first;
      final paired = peers.where((p) => p.isPaired).toList();
      if (paired.isEmpty) {
        return const SyncResult.error(message: 'syncResultNoPairedDevices');
      }
      final result = await _sync.sync(paired.first, decision: decision);
      return SyncResult.done(
        message: result.report.hasConflicts
            ? 'syncResultConflicts'
            : 'syncResultOk',
      );
    } on SyncNetworkException {
      return const SyncResult.error(message: 'syncErrorInterrupted');
    } on SyncTimeoutException {
      return const SyncResult.error(message: 'syncErrorInterrupted');
    } on SyncException catch (e) {
      return SyncResult.error(message: syncErrorMessageKey(e));
    } catch (e) {
      AppLogger.error('Sync failed (${e.runtimeType})');
      return const SyncResult.error(message: 'syncErrorUnknown');
    }
  }
}
