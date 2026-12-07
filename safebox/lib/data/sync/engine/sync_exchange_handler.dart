import 'dart:async';

import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/sync_change_dto.dart';
import 'package:safebox/data/mappers/sync_payload_mapper.dart';
import 'package:safebox/data/sync/engine/sync_batching.dart';
import 'package:safebox/data/sync/engine/sync_change_collector.dart';
import 'package:safebox/data/sync/engine/sync_merge_engine.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';

/// Обработчик /api/sync и /api/sync/ack. Stateless: revision пира
/// фиксируется инициатором в ack, промежуточное состояние не храним.
final class SyncExchangeHandler {
  SyncExchangeHandler({
    required SyncMergeEngine engine,
    required SyncChangeCollector collector,
    required SyncPayloadMapper mapper,
    required SyncStateRepository state,
    required SettingsRepository settings,
    required Future<String> Function() nodeId,
  }) : _engine = engine,
       _collector = collector,
       _mapper = mapper,
       _state = state,
       _settings = settings,
       _nodeId = nodeId;

  final SyncMergeEngine _engine;
  final SyncChangeCollector _collector;
  final SyncPayloadMapper _mapper;
  final SyncStateRepository _state;
  final SettingsRepository _settings;
  final Future<String> Function() _nodeId;

  final _incomingController = StreamController<SyncReport?>.broadcast();

  SyncReport? _lastIncomingReport;

  SyncReport? get lastIncomingReport => _lastIncomingReport;

  /// Реактивный канал для UI принимающей стороны.
  Stream<SyncReport?> get incomingReports => _incomingController.stream;

  Future<SyncBatchResponseDto> handleBatch(
    SyncBatchRequestDto request, {
    required String remoteFingerprint,
  }) async {
    if (!SyncProtocol.isValidPhase(request.phase) ||
        request.batchIndex < 0 ||
        request.batchIndex > SyncProtocol.maxBatches ||
        request.changes.length > SyncProtocol.maxBatchItems ||
        request.revision < 0 ||
        request.peerCursor < 0) {
      throw const SyncProtocolException();
    }

    if (request.phase == SyncProtocol.phasePush && request.batchIndex == 0) {
      _lastIncomingReport = null;
    }

    final revision = await _state.currentRevision();

    if (request.phase == SyncProtocol.phasePush) {
      final changes = request.changes.map(_mapper.fromDto).toList();
      final report = await _engine.apply(
        changes,
        remoteNodeId: remoteFingerprint,
      );
      _lastIncomingReport = (_lastIncomingReport?.plus(report)) ?? report;
      _incomingController.add(_lastIncomingReport);
      AppLogger.info(
        'Sync received: imported=${report.imported} updated=${report.updated} '
        'deleted=${report.deleted} conflicts=${report.conflicts.length}',
      );
      return SyncBatchResponseDto(
        status: 'ok',
        revision: revision,
        batchIndex: request.batchIndex,
        hasMore: false,
        supportsDelta: true,
        changes: const [],
        report: _mapper.reportToDto(report),
      );
    }

    if (request.mode == SyncProtocol.modeSendOnly) {
      return SyncBatchResponseDto(
        status: 'ok',
        revision: revision,
        batchIndex: request.batchIndex,
        hasMore: false,
        supportsDelta: true,
        changes: const [],
        report: _mapper.reportToDto(const SyncReport()),
      );
    }

    final delta = request.peerCursor > 0 && request.peerCursor <= revision;
    final all = await _collector.collect(
      localNodeId: await _nodeId(),
      cursor: delta ? request.peerCursor : 0,
      delta: delta,
    );
    final batches = SyncBatching.split(all, (c) => _mapper.toDto(c).toJson());
    final index = request.batchIndex;
    final batch = index < batches.length
        ? batches[index]
        : const <SyncChange>[];
    return SyncBatchResponseDto(
      status: 'ok',
      revision: revision,
      batchIndex: index,
      hasMore: index + 1 < batches.length,
      supportsDelta: delta,
      changes: batch.map(_mapper.toDto).toList(),
      report: _mapper.reportToDto(const SyncReport()),
    );
  }

  Future<SyncAckResponseDto> handleAck(
    SyncAckRequestDto request, {
    required String remoteFingerprint,
  }) async {
    if (!SyncProtocol.isValidPhase(request.phase) ||
        request.revision < 0 ||
        request.peerRevision < 0) {
      throw const SyncProtocolException();
    }
    if (request.commit) {
      if (request.pulled) {
        await _state.setAckCursor(remoteFingerprint, request.peerRevision);
      }
      final settings = await _settings.get();
      await _settings.save(
        settings.copyWith(
          peerSyncCursors: {
            ...settings.peerSyncCursors,
            remoteFingerprint: request.revision,
          },
        ),
      );
    }
    return SyncAckResponseDto(
      status: 'ok',
      revision: await _state.currentRevision(),
      committed: request.commit,
    );
  }

  /// Сброс перед новым обменом.
  void resetIncomingReport() {
    _lastIncomingReport = null;
    _incomingController.add(null);
  }

  void dispose() {
    _incomingController.close();
  }
}
