import 'dart:async';
import 'dart:convert';

import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/autofill_host.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/cross_device_autofill_dto.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/discovery/discovery_service_impl.dart';
import 'package:safebox/data/sync/pairing/pairing_service_impl.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/autofill/autofill_remote_result.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_status.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:uuid/uuid.dart';

/// Fallback autofill поверх существующего sync-транспорта.
///
/// Устойчивость к переходам пира (lock/unlock, перезапуск, фоновый приёмник):
/// endpoint всегда берётся из актуального снимка discovery; при 409/refused
/// мёртвая сессия выбрасывается и выполняется тихий reconnect доверенного
/// пира (без SAS), затем запрос повторяется вторым проходом.
final class CrossDeviceAutofillService implements CrossDeviceAutofillLookup {
  CrossDeviceAutofillService({
    required SettingsRepository settings,
    required PairedDevicesRepository paired,
    required SyncSessionRegistry registry,
    required SyncHttpClient client,
    required SyncCrypto crypto,
    required AuditLogRepository audit,
    required PairingServiceImpl pairing,
    required DiscoveryService discovery,
    required bool Function() isUnlocked,
    void Function(CrossDeviceAutofillStatus status)? onStatus,
  }) : _settings = settings,
       _paired = paired,
       _registry = registry,
       _client = client,
       _crypto = crypto,
       _audit = audit,
       _pairing = pairing,
       _discovery = discovery,
       _isUnlocked = isUnlocked,
       _onStatus = onStatus;

  final SettingsRepository _settings;
  final PairedDevicesRepository _paired;
  final SyncSessionRegistry _registry;
  final SyncHttpClient _client;
  final SyncCrypto _crypto;
  final AuditLogRepository _audit;
  final PairingServiceImpl _pairing;
  final DiscoveryService _discovery;
  final bool Function() _isUnlocked;
  final void Function(CrossDeviceAutofillStatus status)? _onStatus;

  static const _discoverySnapshotTimeout = Duration(seconds: 2);
  static const _maxAttemptsPerPass = 2;
  static const _maxPasses = 2;

  @override
  Future<AutofillRemoteResult?> lookup(String url) async =>
      (await request(url)).result;

  @override
  Future<CrossDeviceAutofillOutcome> request(String url) async {
    final host = autofillHost(url);
    final outcome = await _request(host);
    await _report(host, outcome);
    return outcome;
  }

  /// Освобождает ресурсы (вызывается из ref.onDispose биндинга).
  void dispose() {
    _client.close();
  }

  Future<CrossDeviceAutofillOutcome> _request(String host) async {
    if (host.isEmpty) {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.protocol,
      );
    }
    if (!_isUnlocked()) {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.locked,
      );
    }

    final settings = await _settings.get();
    if (!settings.crossDeviceAutofillEnabled) {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.disabled,
      );
    }

    final deadline = DateTime.now().add(SyncProtocol.autofillLookupTimeout);
    final identity = await _crypto.identity();

    var peers = await _activePeers();
    if (peers.isEmpty) {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.noSession,
      );
    }

    await _log(
      AuditEventType.crossDeviceAutofillRequest,
      'url=$host, peers=${peers.length}',
    );

    var outcome = await _race(
      peers,
      host,
      const Uuid().v4(),
      identity.fingerprint,
      deadline,
    );

    // Второй проход: на первом мёртвые сессии были выброшены (_dropStale),
    // теперь _activePeers выполнит тихий reconnect по свежему снимку.
    final retryable =
        outcome.reason == CrossDeviceAutofillReason.noSession ||
        outcome.reason == CrossDeviceAutofillReason.network;
    if (retryable && _isUnlocked() && DateTime.now().isBefore(deadline)) {
      final refreshed = await _activePeers();
      if (refreshed.isNotEmpty) {
        AppLogger.info(
          'Autofill: second pass after ${outcome.reason.wire}, '
          'peers=${refreshed.length}',
        );
        final second = await _race(
          refreshed,
          host,
          const Uuid().v4(),
          identity.fingerprint,
          deadline,
        );
        if (second.result != null ||
            _priority(second.reason) > _priority(outcome.reason)) {
          outcome = second;
        }
      }
    }

    if (!_isUnlocked()) {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.locked,
      );
    }
    return outcome;
  }

  /// Доверенные устройства + сверка endpoint'а с актуальным снимком discovery.
  Future<List<_PeerTarget>> _activePeers() async {
    final devices = await _paired.getAll();
    if (devices.isEmpty) return const [];

    final discovered = await _discoverySnapshot();
    final byFingerprint = {
      for (final peer in discovered) peer.fingerprint: peer,
    };

    final result = <_PeerTarget>[];
    for (final device in devices) {
      if (result.length >= SyncProtocol.maxAutofillLookupPeers) break;
      final peer = byFingerprint[device.fingerprint];
      var record = _registry.confirmedByFingerprint(device.fingerprint);

      if (peer != null &&
          (record == null ||
              record.ip != peer.ip ||
              record.port != peer.port)) {
        record = await _silentRepair(peer);
      }

      if (record == null) continue;
      if (record.channel.isDestroyed) continue;
      if (record.remotePublicKeyBase64 != device.publicKeyBase64) continue;
      if (!SyncProtocol.isValidPort(record.port)) continue;
      result.add(_PeerTarget(alias: device.alias, record: record, peer: peer));
    }
    return result;
  }

  /// Синхронный снимок: не ждём следующего изменения сети (анонсы
  /// идентичны → стрим молчит). Fallback — разовая подписка на стрим.
  Future<List<Peer>> _discoverySnapshot() async {
    final impl = _discovery;
    if (impl is DiscoveryServiceImpl) {
      try {
        return await impl.snapshot();
      } catch (e) {
        AppLogger.warning(
          'Autofill discovery snapshot failed (${e.runtimeType})',
        );
        return const [];
      }
    }
    try {
      return await _discovery.peers.first.timeout(
        _discoverySnapshotTimeout,
        onTimeout: () => const <Peer>[],
      );
    } catch (_) {
      return const <Peer>[];
    }
  }

  Future<SyncSessionRecord?> _silentRepair(Peer peer) async {
    try {
      await _pairing.ensurePaired(peer, force: true, silent: true);
      return _registry.confirmedByFingerprint(peer.fingerprint);
    } on SyncNotTrustedException {
      return null;
    } catch (e) {
      // Warning, а не debug: именно здесь раньше молча умирал reconnect.
      AppLogger.warning(
        'Autofill silent repair failed for ${peer.alias} (${e.runtimeType})',
      );
      return null;
    }
  }

  /// Мёртвая сессия убирается сразу: следующий проход выполнит reconnect.
  void _dropStale(String fingerprint) {
    _registry.dropByFingerprint(fingerprint);
  }

  Future<CrossDeviceAutofillOutcome> _race(
    List<_PeerTarget> peers,
    String host,
    String requestId,
    String fingerprint,
    DateTime deadline,
  ) {
    final completer = Completer<CrossDeviceAutofillOutcome>();
    var remaining = peers.length;
    var worst = CrossDeviceAutofillReason.notFound;
    Timer? timer;

    void finish(CrossDeviceAutofillOutcome outcome) {
      if (completer.isCompleted) return;
      timer?.cancel();
      completer.complete(outcome);
    }

    void settle(CrossDeviceAutofillReason reason) {
      if (completer.isCompleted) return;
      if (_priority(reason) > _priority(worst)) worst = reason;
      remaining--;
      if (remaining == 0) {
        finish(CrossDeviceAutofillOutcome(reason: worst));
      }
    }

    final left = deadline.difference(DateTime.now());
    if (left <= Duration.zero) {
      return Future.value(
        const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.timeout,
        ),
      );
    }
    timer = Timer(
      left,
      () => finish(
        const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.timeout,
        ),
      ),
    );

    for (final peer in peers) {
      unawaited(
        _query(peer, host, requestId, fingerprint, deadline).then(
          (outcome) {
            if (completer.isCompleted) return;
            if (outcome.result != null) {
              finish(outcome);
              return;
            }
            settle(outcome.reason);
          },
          onError: (Object e) {
            AppLogger.debug('Autofill peer failed (${e.runtimeType})');
            settle(CrossDeviceAutofillReason.error);
          },
        ),
      );
    }

    return completer.future;
  }

  Future<CrossDeviceAutofillOutcome> _query(
    _PeerTarget target,
    String host,
    String requestId,
    String fingerprint,
    DateTime deadline,
  ) async {
    var record = target.record;
    var last = const CrossDeviceAutofillOutcome(
      reason: CrossDeviceAutofillReason.error,
    );
    for (var attempt = 0; attempt < _maxAttemptsPerPass; attempt++) {
      last = await _attempt(record, host, requestId, fingerprint, deadline);
      if (last.result != null) return last;
      final retryable =
          last.reason == CrossDeviceAutofillReason.noSession ||
          last.reason == CrossDeviceAutofillReason.network;
      final peer = target.peer;
      if (!retryable || peer == null || attempt == _maxAttemptsPerPass - 1) {
        return last;
      }
      final fresh = await _silentRepair(peer);
      if (fresh == null) return last;
      record = fresh;
    }
    return last;
  }

  Future<CrossDeviceAutofillOutcome> _attempt(
    SyncSessionRecord record,
    String host,
    String requestId,
    String fingerprint,
    DateTime deadline,
  ) async {
    try {
      final left = deadline.difference(DateTime.now());
      if (left <= Duration.zero) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.timeout,
        );
      }
      if (record.channel.isDestroyed || !_isUnlocked()) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.noSession,
        );
      }

      final sealed = record.channel.seal(
        utf8.encode(
          jsonEncode(
            CrossDeviceAutofillLookupRequestDto(
              url: host,
              requestId: requestId,
            ).toJson(),
          ),
        ),
        route: SyncProtocol.aadAutofillLookupRequest,
      );

      final answer = SyncEnvelopeDto.fromJson(
        await _client.postJson(
          record.ip,
          record.port,
          SyncProtocol.routeAutofillLookup,
          SyncEnvelopeDto(
            sessionId: record.sessionId,
            fingerprint: fingerprint,
            iv: base64Encode(sealed.iv),
            data: base64Encode(sealed.cipherText),
          ).toJson(),
          timeout: left,
        ),
      );
      if (answer.sessionId != record.sessionId) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.protocol,
        );
      }

      final plain = record.channel.open(
        SyncSealedPayload(
          iv: base64Decode(answer.iv),
          cipherText: base64Decode(answer.data),
        ),
        route: SyncProtocol.aadAutofillLookupResponse,
      );
      final dto = CrossDeviceAutofillLookupResponseDto.fromJson(
        syncJsonMap(jsonDecode(utf8.decode(plain))),
      );
      if (!dto.found) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.notFound,
        );
      }

      final id = dto.id;
      final login = dto.login;
      final password = dto.password;
      if (id == null || id.isEmpty || id.length > 128) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.protocol,
        );
      }
      if (login == null || login.length > 1024) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.protocol,
        );
      }
      if (password == null || password.isEmpty || password.length > 4096) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.protocol,
        );
      }
      if (!_isUnlocked()) {
        return const CrossDeviceAutofillOutcome(
          reason: CrossDeviceAutofillReason.locked,
        );
      }

      final rawTitle = dto.title ?? '';
      return CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.found,
        result: AutofillRemoteResult(
          id: id,
          title: rawTitle.length > 512 ? rawTitle.substring(0, 512) : rawTitle,
          login: login,
          password: Sensitive(password),
          peerAlias: SyncProtocol.sanitizeAlias(record.alias),
          host: host,
        ),
      );
    } on SyncAutofillDeniedException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.denied,
      );
    } on SyncNotTrustedException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.denied,
      );
    } on SyncNoSessionException {
      _dropStale(record.fingerprint);
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.noSession,
      );
    } on SyncTimeoutException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.timeout,
      );
    } on SyncNetworkException {
      _dropStale(record.fingerprint);
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.network,
      );
    } on SyncNotRunningException {
      _dropStale(record.fingerprint);
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.network,
      );
    } on SyncProtocolException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.protocol,
      );
    } on SyncCryptoException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.protocol,
      );
    } catch (e) {
      AppLogger.debug('Autofill lookup peer error (${e.runtimeType})');
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.error,
      );
    }
  }

  int _priority(CrossDeviceAutofillReason reason) => switch (reason) {
    CrossDeviceAutofillReason.denied => 5,
    CrossDeviceAutofillReason.protocol => 4,
    CrossDeviceAutofillReason.network => 3,
    CrossDeviceAutofillReason.error => 2,
    CrossDeviceAutofillReason.noSession => 1,
    _ => 0,
  };

  Future<void> _report(String host, CrossDeviceAutofillOutcome outcome) async {
    final found = outcome.result != null;
    final peerAlias = outcome.result?.peerAlias;
    await _log(
      AuditEventType.crossDeviceAutofillResult,
      'found=$found, '
      'peer=${peerAlias == null ? '-' : SyncProtocol.sanitizeAlias(peerAlias)}, '
      'reason=${outcome.reason.wire}',
    );
    _onStatus?.call(
      CrossDeviceAutofillStatus(
        reason: outcome.reason,
        host: host,
        at: DateTime.now(),
        peerAlias: peerAlias,
        found: found,
      ),
    );
  }

  Future<void> _log(AuditEventType type, String details) async {
    try {
      await _audit.log(type, details: details);
    } catch (e) {
      AppLogger.warning('Autofill audit failed (${e.runtimeType})');
    }
  }
}

final class _PeerTarget {
  const _PeerTarget({
    required this.alias,
    required this.record,
    required this.peer,
  });

  final String alias;
  final SyncSessionRecord record;
  final Peer? peer;
}
