import 'dart:convert';

import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/sync_change_dto.dart';
import 'package:safebox/data/mappers/sync_payload_mapper.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/engine/sync_batching.dart';
import 'package:safebox/data/sync/engine/sync_change_collector.dart';
import 'package:safebox/data/sync/engine/sync_exchange_handler.dart';
import 'package:safebox/data/sync/engine/sync_merge_engine.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/data/sync/transport/sync_server.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_exchange_result.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/pairing_service.dart';
import 'package:safebox/domain/sync/sync_service.dart';

/// Обмен: push (батчи) → pull (батчи) → commit-ack.
/// Применение идемпотентно по (id, VC); курсоры двигаются только при commit.
///
/// Транспорт (HTTP-сервер + discovery) принадлежит syncTransportBootstrapProvider
/// и живёт независимо от сессии. start/stop управляют только слоем обмена.
final class SyncServiceImpl implements SyncService {
  SyncServiceImpl({
    required SyncCrypto crypto,
    required SyncServer server,
    required SyncServerPort serverPort,
    required DiscoveryService discovery,
    required PairingService pairing,
    required SyncSessionRegistry registry,
    required SyncHttpClient client,
    required SyncStateRepository state,
    required SettingsRepository settings,
    required SyncChangeCollector collector,
    required SyncMergeEngine engine,
    required SyncPayloadMapper mapper,
    required SyncExchangeHandler exchangeHandler,
  }) : _crypto = crypto,
       _server = server,
       _serverPort = serverPort,
       _discovery = discovery,
       _pairing = pairing,
       _registry = registry,
       _client = client,
       _state = state,
       _settings = settings,
       _collector = collector,
       _engine = engine,
       _mapper = mapper,
       _exchangeHandler = exchangeHandler;

  final SyncCrypto _crypto;
  final SyncServer _server;
  final SyncServerPort _serverPort;
  final DiscoveryService _discovery;
  final PairingService _pairing;
  final SyncSessionRegistry _registry;
  final SyncHttpClient _client;
  final SyncStateRepository _state;
  final SettingsRepository _settings;
  final SyncChangeCollector _collector;
  final SyncMergeEngine _engine;
  final SyncPayloadMapper _mapper;
  final SyncExchangeHandler _exchangeHandler;

  bool _running = false;
  bool _busy = false;
  SyncReport? _lastReport;

  @override
  bool get isRunning => _running;

  @override
  SyncReport? get lastReport => _lastReport;

  @override
  SyncReport? get lastIncomingReport => _exchangeHandler.lastIncomingReport;

  @override
  Stream<SyncReport?> get incomingReports => _exchangeHandler.incomingReports;

  @override
  Future<void> start() async {
    if (_running) return;
    try {
      await _crypto.identity();
      await _state.pruneTombstones(SyncProtocol.tombstoneRetention);
      // Идемпотентно: транспорт уже поднят bootstrap'ом.
      await _server.start();
      _serverPort.value = _server.port;
      await _discovery.start();
      _running = true;
    } catch (e) {
      _running = false;
      if (e is SyncException) rethrow;
      AppLogger.error('Sync start failed (${e.runtimeType})');
      throw const SyncUnknownException();
    }
  }

  /// Блокировка: останавливаем ТОЛЬКО обмен. Сессии и транспорт не трогаем.
  ///
  /// Каналы переживают lock/unlock намеренно: сервер и так отказывает во всех
  /// маршрутах с данными при заблокированном vault (`isUnlocked` + null
  /// exchange/passwords в фоновом режиме), поэтому живая сессия не даёт
  /// доступа к секретам. Зато пир не теряет сессию из-за простой блокировки
  /// и не обязан пересопрягаться после разблокировки.
  ///
  /// Уничтожение каналов происходит только при смерти процесса, сбросе
  /// приложения (onDispose реестра) и явном cancelAll (forget/reset).
  @override
  Future<void> stop() async {
    _running = false;
  }

  @override
  Future<SyncExchangeResult> sync(
    Peer peer, {
    SyncDecision decision = SyncDecision.fullSync,
  }) async {
    if (!_running) throw const SyncNotRunningException();
    if (decision == SyncDecision.cancel) {
      return const SyncExchangeResult(status: 'cancelled', revision: 0);
    }
    if (_busy) throw const SyncBusyException();
    _busy = true;
    try {
      await _pairing.ensurePaired(peer);
      try {
        return await _run(peer, decision);
      } on SyncNoSessionException {
        await _pairing.ensurePaired(peer, force: true);
        return await _run(peer, decision);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  void dismissIncomingReport() => _exchangeHandler.resetIncomingReport();

  Future<SyncExchangeResult> _run(Peer peer, SyncDecision decision) async {
    final identity = await _crypto.identity();
    final startRevision = await _state.currentRevision();
    final settings = await _settings.get();
    final pullCursor = settings.peerSyncCursors[peer.fingerprint] ?? 0;
    final ackCursor = await _state.ackCursor(peer.fingerprint);
    final delta = ackCursor > 0 && ackCursor <= startRevision;
    final mode = decision == SyncDecision.sendOnly
        ? SyncProtocol.modeSendOnly
        : SyncProtocol.modeFull;

    final outgoing = await _collector.collect(
      localNodeId: identity.fingerprint,
      cursor: delta ? ackCursor : 0,
      delta: delta,
    );
    final batches = SyncBatching.split(
      outgoing,
      (c) => _mapper.toDto(c).toJson(),
    );

    var report = SyncReport(pushed: outgoing.length);
    int? remoteStartRevision;
    _exchangeHandler.resetIncomingReport();

    // ── PUSH ──
    final pushCount = batches.isEmpty ? 1 : batches.length;
    for (var i = 0; i < pushCount; i++) {
      final batch = batches.isEmpty ? const <SyncChange>[] : batches[i];
      final response = await _request(
        peer,
        SyncBatchRequestDto(
          revision: startRevision,
          peerCursor: pullCursor,
          batchIndex: i,
          hasMore: i + 1 < pushCount,
          supportsDelta: delta,
          mode: mode,
          phase: SyncProtocol.phasePush,
          changes: batch.map(_mapper.toDto).toList(),
        ),
      );
      remoteStartRevision ??= response.revision;
      await _ack(
        peer,
        SyncProtocol.phasePush,
        i,
        commit: false,
        pulled: false,
        revision: startRevision,
        peerRevision: 0,
      );
    }

    // ── PULL ──
    if (decision == SyncDecision.fullSync) {
      var index = 0;
      var more = true;
      while (more) {
        if (index > SyncProtocol.maxBatches) {
          throw const SyncProtocolException();
        }
        final response = await _request(
          peer,
          SyncBatchRequestDto(
            revision: startRevision,
            peerCursor: pullCursor,
            batchIndex: index,
            hasMore: false,
            supportsDelta: delta,
            mode: mode,
            phase: SyncProtocol.phasePull,
            changes: const [],
          ),
        );
        remoteStartRevision ??= response.revision;
        final changes = response.changes.map(_mapper.fromDto).toList();
        report = report.plus(
          await _engine.apply(changes, remoteNodeId: peer.fingerprint),
        );
        more = response.hasMore;
        await _ack(
          peer,
          SyncProtocol.phasePull,
          index,
          commit: false,
          pulled: true,
          revision: startRevision,
          peerRevision: remoteStartRevision,
        );
        index++;
      }
    }

    // ── COMMIT ──
    final remoteRevision = remoteStartRevision ?? 0;
    await _ack(
      peer,
      SyncProtocol.phaseCommit,
      0,
      commit: true,
      pulled: decision == SyncDecision.fullSync,
      revision: startRevision,
      peerRevision: remoteRevision,
    );
    await _state.setAckCursor(peer.fingerprint, startRevision);

    final fresh = await _settings.get();
    await _settings.save(
      fresh.copyWith(
        lastSyncedRevision: startRevision,
        peerSyncCursors: decision == SyncDecision.fullSync
            ? {...fresh.peerSyncCursors, peer.fingerprint: remoteRevision}
            : fresh.peerSyncCursors,
      ),
    );

    _lastReport = report;
    AppLogger.info(
      'Sync done: pushed=${report.pushed} imported=${report.imported} '
      'updated=${report.updated} deleted=${report.deleted} '
      'skippedSelf=${report.skippedSelf} '
      'skippedDuplicate=${report.skippedDuplicate} '
      'conflicts=${report.conflicts.length}',
    );

    return SyncExchangeResult(
      status: 'ok',
      revision: remoteRevision,
      report: report,
    );
  }

  Future<SyncBatchResponseDto> _request(
    Peer peer,
    SyncBatchRequestDto body,
  ) async {
    final record = _registry.confirmedByFingerprint(peer.fingerprint);
    if (record == null) throw const SyncNoSessionException();
    final identity = await _crypto.identity();
    final sealed = record.channel.seal(
      utf8.encode(jsonEncode(body.toJson())),
      route: SyncProtocol.aadSyncRequest,
    );
    final answer = SyncEnvelopeDto.fromJson(
      await _client.postJson(
        peer.ip,
        peer.port,
        SyncProtocol.routeSync,
        SyncEnvelopeDto(
          sessionId: record.sessionId,
          fingerprint: identity.fingerprint,
          iv: base64Encode(sealed.iv),
          data: base64Encode(sealed.cipherText),
        ).toJson(),
        timeout: SyncProtocol.syncHttpTimeout,
      ),
    );
    if (answer.sessionId != record.sessionId) {
      throw const SyncProtocolException();
    }
    final plain = record.channel.open(
      SyncSealedPayload(
        iv: base64Decode(answer.iv),
        cipherText: base64Decode(answer.data),
      ),
      route: SyncProtocol.aadSyncResponse,
    );
    return SyncBatchResponseDto.fromJson(
      syncJsonMap(jsonDecode(utf8.decode(plain))),
    );
  }

  Future<void> _ack(
    Peer peer,
    String phase,
    int batchIndex, {
    required bool commit,
    required bool pulled,
    required int revision,
    required int peerRevision,
  }) async {
    final record = _registry.confirmedByFingerprint(peer.fingerprint);
    if (record == null) throw const SyncNoSessionException();
    final identity = await _crypto.identity();
    final sealed = record.channel.seal(
      utf8.encode(
        jsonEncode(
          SyncAckRequestDto(
            phase: phase,
            batchIndex: batchIndex,
            commit: commit,
            pulled: pulled,
            revision: revision,
            peerRevision: peerRevision,
          ).toJson(),
        ),
      ),
      route: SyncProtocol.aadAckRequest,
    );
    final answer = SyncEnvelopeDto.fromJson(
      await _client.postJson(
        peer.ip,
        peer.port,
        SyncProtocol.routeSyncAck,
        SyncEnvelopeDto(
          sessionId: record.sessionId,
          fingerprint: identity.fingerprint,
          iv: base64Encode(sealed.iv),
          data: base64Encode(sealed.cipherText),
        ).toJson(),
        timeout: SyncProtocol.syncHttpTimeout,
      ),
    );
    final plain = record.channel.open(
      SyncSealedPayload(
        iv: base64Decode(answer.iv),
        cipherText: base64Decode(answer.data),
      ),
      route: SyncProtocol.aadAckResponse,
    );
    SyncAckResponseDto.fromJson(syncJsonMap(jsonDecode(utf8.decode(plain))));
  }
}
