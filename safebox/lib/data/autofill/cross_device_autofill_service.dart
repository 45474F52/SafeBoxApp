import 'dart:async';
import 'dart:convert';

import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/autofill_host.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/cross_device_autofill_dto.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/autofill/autofill_remote_result.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:uuid/uuid.dart';

/// Fallback autofill поверх существующего sync-транспорта.
/// Нового транспорта/криптоканала нет: только новый route + AAD.
final class CrossDeviceAutofillService implements CrossDeviceAutofillLookup {
  CrossDeviceAutofillService({
    required SettingsRepository settings,
    required PairedDevicesRepository paired,
    required SyncSessionRegistry registry,
    required SyncHttpClient client,
    required SyncCrypto crypto,
    required AuditLogRepository audit,
    required bool Function() isUnlocked,
  }) : _settings = settings,
       _paired = paired,
       _registry = registry,
       _client = client,
       _crypto = crypto,
       _audit = audit,
       _isUnlocked = isUnlocked;

  final SettingsRepository _settings;
  final PairedDevicesRepository _paired;
  final SyncSessionRegistry _registry;
  final SyncHttpClient _client;
  final SyncCrypto _crypto;
  final AuditLogRepository _audit;
  final bool Function() _isUnlocked;

  @override
  Future<AutofillRemoteResult?> lookup(String url) async =>
      (await request(url)).result;

  @override
  Future<CrossDeviceAutofillOutcome> request(String url) async {
    final host = autofillHost(url);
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

    final peers = await _activePeers();
    if (peers.isEmpty) {
      await _result(host, null, CrossDeviceAutofillReason.noSession);
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.noSession,
      );
    }

    final identity = await _crypto.identity();
    final requestId = const Uuid().v4();

    await _log(
      AuditEventType.crossDeviceAutofillRequest,
      'url=$host, peers=${peers.length}',
    );

    final outcome = await _race(peers, host, requestId, identity.fingerprint);

    // Lock во время ожидания — результат наружу не отдаём.
    if (!_isUnlocked()) {
      await _result(host, null, CrossDeviceAutofillReason.locked);
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.locked,
      );
    }

    await _result(host, outcome.result?.peerAlias, outcome.reason);
    return outcome;
  }

  Future<List<_PeerTarget>> _activePeers() async {
    final devices = await _paired.getAll();
    final result = <_PeerTarget>[];
    for (final device in devices) {
      if (result.length >= SyncProtocol.maxAutofillLookupPeers) break;
      final record = _registry.confirmedByFingerprint(device.fingerprint);
      if (record == null) continue;
      if (record.channel.isDestroyed) continue;
      if (record.remotePublicKeyBase64 != device.publicKeyBase64) continue;
      if (!SyncProtocol.isValidPort(record.port)) continue;
      result.add(_PeerTarget(alias: device.alias, record: record));
    }
    return result;
  }

  /// Общий таймаут на всех peer, первый found побеждает.
  /// Поздние ответы игнорируются, completer всегда завершается.
  Future<CrossDeviceAutofillOutcome> _race(
    List<_PeerTarget> peers,
    String host,
    String requestId,
    String fingerprint,
  ) {
    final completer = Completer<CrossDeviceAutofillOutcome>();
    final deadline = DateTime.now().add(SyncProtocol.autofillLookupTimeout);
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

    timer = Timer(
      SyncProtocol.autofillLookupTimeout,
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
    _PeerTarget peer,
    String host,
    String requestId,
    String fingerprint,
    DateTime deadline,
  ) async {
    final record = peer.record;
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
          peerAlias: SyncProtocol.sanitizeAlias(peer.alias),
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
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.noSession,
      );
    } on SyncTimeoutException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.timeout,
      );
    } on SyncNetworkException {
      return const CrossDeviceAutofillOutcome(
        reason: CrossDeviceAutofillReason.network,
      );
    } on SyncNotRunningException {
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

  Future<void> _result(
    String host,
    String? peerAlias,
    CrossDeviceAutofillReason reason,
  ) => _log(
    AuditEventType.crossDeviceAutofillResult,
    'found=${reason == CrossDeviceAutofillReason.found}, '
    'peer=${peerAlias == null ? '-' : SyncProtocol.sanitizeAlias(peerAlias)}, '
    'reason=${reason.wire}',
  );

  Future<void> _log(AuditEventType type, String details) async {
    try {
      await _audit.log(type, details: details);
    } catch (e) {
      AppLogger.warning('Autofill audit failed (${e.runtimeType})');
    }
  }
}

final class _PeerTarget {
  const _PeerTarget({required this.alias, required this.record});

  final String alias;
  final SyncSessionRecord record;
}
