import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/sync/pairing/qr_pairing_payload.dart';
import 'package:uuid/uuid.dart';
import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/paired_device.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/sync/pairing_service.dart';

/// Сопряжение: ECDH → HKDF → SAS(6 цифр) → двустороннее подтверждение.
/// Доверенные пиры переподключаются тихо, без SAS.
final class PairingServiceImpl implements PairingService {
  PairingServiceImpl({
    required SyncCrypto crypto,
    required SyncSessionRegistry registry,
    required SyncHttpClient client,
    required PairedDevicesRepository paired,
    required String Function() alias,
    required DeviceIcon Function() deviceIcon,
    required int Function() port,
  }) : _crypto = crypto,
       _registry = registry,
       _client = client,
       _paired = paired,
       _alias = alias,
       _deviceIcon = deviceIcon,
       _port = port {
    _controller.onListen = _emitPending;
    _sweepTimer = Timer.periodic(
      SyncProtocol.sweepInterval,
      (_) => _sweepAndEmit(),
    );
  }

  final SyncCrypto _crypto;
  final SyncSessionRegistry _registry;
  final SyncHttpClient _client;
  final PairedDevicesRepository _paired;
  final String Function() _alias;
  final DeviceIcon Function() _deviceIcon;
  final int Function() _port;

  final _controller = StreamController<List<PairingRequest>>.broadcast();
  Timer? _sweepTimer;
  List<PairingRequest> _lastPending = const [];

  @override
  Stream<List<PairingRequest>> get pendingRequests => _controller.stream;

  // ─────────────────────────── QR ───────────────────────────

  @override
  Future<String> generateQrPayload() async {
    final port = _port();
    if (!SyncProtocol.isValidPort(port)) throw const SyncNotRunningException();
    final identity = await _crypto.identity();
    final ip = await _localIp();
    return QrPairingPayload(
      ip: ip,
      port: port,
      publicKey: identity.publicKeyBase64,
      fingerprint: identity.fingerprint,
      alias: SyncProtocol.sanitizeAlias(_alias()),
      deviceIcon: _deviceIcon(),
    ).toQrString();
  }

  /// Первый приватный IPv4: приоритет 192.168.x → 10.x → 172.16–31.x.
  Future<String> _localIp() async {
    final List<NetworkInterface> interfaces;
    try {
      interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
    } catch (_) {
      throw const SyncNetworkException();
    }
    String? ten;
    String? corporate;
    for (final iface in interfaces) {
      for (final address in iface.addresses) {
        if (address.isLoopback || address.type != InternetAddressType.IPv4) {
          continue;
        }
        final bytes = address.rawAddress;
        if (bytes.length != 4) continue;
        if (bytes[0] == 192 && bytes[1] == 168) return address.address;
        if (bytes[0] == 10) ten ??= address.address;
        if (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) {
          corporate ??= address.address;
        }
      }
    }
    final chosen = ten ?? corporate;
    if (chosen == null) throw const SyncNetworkException();
    return chosen;
  }

  // ─────────────────────────── инициатор ───────────────────────────

  /// [silent] — программный тихий reconnect доверенного пира:
  /// запись не помечается требующей подтверждения и не попадает в
  /// список ожидающих (нет SAS-диалога).
  @override
  Future<PairingRequest> requestPairing(
    Peer peer, {
    bool silent = false,
  }) async {
    final identity = await _crypto.identity();
    final sessionId = const Uuid().v4();
    final nonce = _crypto.newNonce();
    final response = PairInitResponseDto.fromJson(
      await _client.postJson(
        peer.ip,
        peer.port,
        SyncProtocol.routePair,
        PairInitRequestDto(
          sessionId: sessionId,
          publicKey: identity.publicKeyBase64,
          fingerprint: identity.fingerprint,
          alias: SyncProtocol.sanitizeAlias(_alias()),
          nonce: nonce,
          port: _port(),
          version: SyncProtocol.version,
          deviceIcon: _deviceIcon().name,
        ).toJson(),
      ),
    );
    if (response.sessionId != sessionId) throw const SyncProtocolException();
    _validateRemote(
      publicKey: response.publicKey,
      fingerprint: response.fingerprint,
      nonce: response.nonce,
    );
    final channel = await _crypto.openSession(
      sessionId: sessionId,
      remotePublicKeyBase64: response.publicKey,
      localNonce: nonce,
      remoteNonce: response.nonce,
    );
    final record = SyncSessionRecord(
      sessionId: sessionId,
      fingerprint: response.fingerprint,
      alias: SyncProtocol.sanitizeAlias(response.alias),
      ip: peer.ip,
      port: peer.port,
      remotePublicKeyBase64: response.publicKey,
      channel: channel,
      role: PairingRole.initiator,
      expiresAt: DateTime.now().add(SyncProtocol.pairTtl),
      deviceIcon: DtoUtils.enumOr(
        DeviceIcon.values,
        response.deviceIcon,
        DeviceIcon.auto,
      ),
    );
    try {
      record.localApproved = await _isTrusted(
        response.fingerprint,
        response.publicKey,
      );
      record.remoteApproved = false;
      _registry.dropByFingerprint(response.fingerprint);
      _registry.put(record);
      record.requiresApproval = !silent;
    } catch (_) {
      _terminate(record, SyncSessionState.rejected);
      rethrow;
    }
    _emitPending();
    return record.toRequest();
  }

  @override
  Future<PairedDevice> ensurePaired(
    Peer peer, {
    bool force = false,
    bool silent = false,
  }) async {
    if (force) _registry.dropByFingerprint(peer.fingerprint);
    final existing = _registry.confirmedByFingerprint(peer.fingerprint);
    if (existing != null &&
        existing.ip == peer.ip &&
        existing.port == peer.port) {
      final stored = await _paired.getByFingerprint(peer.fingerprint);
      if (stored != null) return stored;
    }
    final known = await _paired.getByFingerprint(peer.fingerprint);
    if (known == null) throw const SyncNotTrustedException();
    final request = await requestPairing(peer, silent: silent);
    return approve(request.sessionId);
  }

  @override
  Future<PairedDevice> approve(String sessionId) async {
    final record = _require(sessionId);
    if (record.state == SyncSessionState.paired) return _persisted(record);
    _requirePending(record);
    record.localApproved = true;
    if (record.role == PairingRole.initiator) {
      final answer = PairStatusDto.fromJson(
        await _client.postJson(
          record.ip,
          record.port,
          SyncProtocol.routePairConfirm,
          PairConfirmRequestDto(
            sessionId: sessionId,
            sas: record.channel.sas,
          ).toJson(),
        ),
      );
      switch (answer.status) {
        case 'paired':
          record.remoteApproved = true;
          await _finalize(record);
        case 'pending':
          await _waitForPeer(record);
        case 'rejected':
          _terminate(record, SyncSessionState.rejected);
          throw const SyncPairingRejectedException();
        default:
          throw const SyncProtocolException();
      }
    } else if (record.remoteApproved) {
      await _finalize(record);
    } else {
      await _waitForPeer(record);
    }
    _emitPending();
    return _persisted(record);
  }

  @override
  Future<void> reject(String sessionId) async {
    final record = _registry.byId(sessionId);
    if (record == null) return;
    if (record.role == PairingRole.initiator &&
        record.state == SyncSessionState.pending) {
      try {
        await _client.postJson(
          record.ip,
          record.port,
          SyncProtocol.routePairReject,
          PairSessionRequestDto(sessionId: sessionId).toJson(),
        );
      } on SyncException {
        // Уведомление — best effort: у пира свой TTL.
      }
    }
    _terminate(record, SyncSessionState.rejected);
    _emitPending();
  }

  @override
  Future<void> forget(String fingerprint) async {
    _registry.dropByFingerprint(fingerprint);
    await _paired.remove(fingerprint);
    _emitPending();
  }

  @override
  Future<void> cancelAll() async {
    await _registry.destroyAll();
    _emitPending();
  }

  Future<void> dispose() async {
    _sweepTimer?.cancel();
    _sweepTimer = null;
    await cancelAll();
    await _controller.close();
  }

  // ─────────────────────────── принимающий ───────────────────────────

  /// POST /api/pair: своя пара ключей уже есть (identity), считаем канал.
  Future<PairInitResponseDto> acceptPair(
    PairInitRequestDto dto, {
    required String ip,
  }) async {
    if (!SyncProtocol.isValidSessionId(dto.sessionId)) {
      throw const SyncProtocolException();
    }
    if (!SyncProtocol.isValidPort(dto.port) || ip.isEmpty) {
      throw const SyncProtocolException();
    }
    _validateRemote(
      publicKey: dto.publicKey,
      fingerprint: dto.fingerprint,
      nonce: dto.nonce,
    );
    if (_registry.pendingCount >= SyncProtocol.maxPendingSessions) {
      throw const SyncPairingBusyException();
    }
    final identity = await _crypto.identity();
    final nonce = _crypto.newNonce();
    final channel = await _crypto.openSession(
      sessionId: dto.sessionId,
      remotePublicKeyBase64: dto.publicKey,
      localNonce: nonce,
      remoteNonce: dto.nonce,
    );
    final record = SyncSessionRecord(
      sessionId: dto.sessionId,
      fingerprint: dto.fingerprint,
      alias: SyncProtocol.sanitizeAlias(dto.alias),
      ip: ip,
      port: dto.port,
      remotePublicKeyBase64: dto.publicKey,
      channel: channel,
      role: PairingRole.responder,
      expiresAt: DateTime.now().add(SyncProtocol.pairTtl),
      deviceIcon: DtoUtils.enumOr(
        DeviceIcon.values,
        dto.deviceIcon,
        DeviceIcon.auto,
      ),
    );
    try {
      final trusted = await _isTrusted(dto.fingerprint, dto.publicKey);
      record.localApproved = trusted;
      record.remoteApproved = false;
      _registry.dropByFingerprint(dto.fingerprint);
      _registry.put(record);
      record.requiresApproval = !trusted;
    } catch (_) {
      _terminate(record, SyncSessionState.rejected);
      rethrow;
    }
    _emitPending();
    return PairInitResponseDto(
      sessionId: dto.sessionId,
      publicKey: identity.publicKeyBase64,
      fingerprint: identity.fingerprint,
      alias: SyncProtocol.sanitizeAlias(_alias()),
      nonce: nonce,
      status: record.state == SyncSessionState.paired ? 'paired' : 'pending',
      deviceIcon: _deviceIcon().name,
    );
  }

  /// POST /api/pair/confirm: сверяем SAS с собственным вычислением.
  Future<PairStatusDto> acceptConfirm(PairConfirmRequestDto dto) async {
    final record = _registry.byId(dto.sessionId);
    if (record == null) throw const SyncPairingExpiredException();
    switch (record.state) {
      case SyncSessionState.paired:
        return const PairStatusDto(status: 'paired');
      case SyncSessionState.rejected:
        throw const SyncPairingRejectedException();
      case SyncSessionState.expired:
        throw const SyncPairingExpiredException();
      case SyncSessionState.pending:
        break;
    }
    if (!_constantTimeEquals(dto.sas, record.channel.sas)) {
      record.sasAttempts++;
      if (record.sasAttempts >= SyncProtocol.maxSasAttempts) {
        _terminate(record, SyncSessionState.rejected);
        _emitPending();
        AppLogger.warning('Pairing rejected: SAS attempts exhausted');
      }
      throw const SyncSasMismatchException();
    }
    record.remoteApproved = true;
    if (record.localApproved) {
      await _finalize(record);
      _emitPending();
      return const PairStatusDto(status: 'paired');
    }
    // Ждём локального решения пользователя (approve).
    return const PairStatusDto(status: 'pending');
  }

  PairStatusDto statusOf(String sessionId) {
    final record = _registry.byId(sessionId);
    if (record == null) return const PairStatusDto(status: 'expired');
    return PairStatusDto(
      status: switch (record.state) {
        SyncSessionState.pending => 'pending',
        SyncSessionState.paired => 'paired',
        SyncSessionState.rejected => 'rejected',
        SyncSessionState.expired => 'expired',
      },
    );
  }

  Future<void> acceptReject(String sessionId) async {
    final record = _registry.byId(sessionId);
    if (record == null) return;
    _terminate(record, SyncSessionState.rejected);
    _emitPending();
  }

  // ─────────────────────────── внутреннее ───────────────────────────

  Future<void> _waitForPeer(SyncSessionRecord record) async {
    if (record.role == PairingRole.responder) {
      final remaining = record.expiresAt.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        _terminate(record, SyncSessionState.expired);
        throw const SyncPairingExpiredException();
      }
      final state = await record.completion.future.timeout(
        remaining,
        onTimeout: () => SyncSessionState.expired,
      );
      if (state == SyncSessionState.paired) return;
      _terminate(record, state);
      throw state == SyncSessionState.rejected
          ? const SyncPairingRejectedException()
          : const SyncPairingExpiredException();
    }
    while (DateTime.now().isBefore(record.expiresAt)) {
      await Future<void>.delayed(SyncProtocol.statusPollInterval);
      final answer = PairStatusDto.fromJson(
        await _client.getJson(
          record.ip,
          record.port,
          SyncProtocol.routePairStatus,
          query: {'sessionId': record.sessionId},
        ),
      );
      switch (answer.status) {
        case 'paired':
          record.remoteApproved = true;
          await _finalize(record);
          return;
        case 'rejected':
          _terminate(record, SyncSessionState.rejected);
          throw const SyncPairingRejectedException();
        case 'expired':
          _terminate(record, SyncSessionState.expired);
          throw const SyncPairingExpiredException();
        case 'pending':
          continue;
        default:
          throw const SyncProtocolException();
      }
    }
    _terminate(record, SyncSessionState.expired);
    throw const SyncPairingExpiredException();
  }

  /// Обе стороны подтвердили → fingerprint в доверенные, канал активен.
  Future<void> _finalize(SyncSessionRecord record) async {
    final existing = await _paired.getByFingerprint(record.fingerprint);
    final device = record.toDevice(pairedAt: existing?.pairedAt);
    await _paired.save(device);
    record.state = SyncSessionState.paired;
    record.localApproved = true;
    record.remoteApproved = true;
    record.terminatedAt = null;
    record.completeOnce(SyncSessionState.paired);
    AppLogger.info('Pairing confirmed with ${record.alias}');
  }

  Future<PairedDevice> _persisted(SyncSessionRecord record) async {
    final stored = await _paired.getByFingerprint(record.fingerprint);
    if (stored == null) throw const SyncStorageException();
    return stored;
  }

  Future<bool> _isTrusted(String fingerprint, String publicKey) async {
    final known = await _paired.getByFingerprint(fingerprint);
    return known != null && known.publicKeyBase64 == publicKey;
  }

  SyncSessionRecord _require(String sessionId) {
    final record = _registry.byId(sessionId);
    if (record == null) throw const SyncPairingExpiredException();
    return record;
  }

  void _requirePending(SyncSessionRecord record) {
    switch (record.state) {
      case SyncSessionState.pending:
        return;
      case SyncSessionState.rejected:
        throw const SyncPairingRejectedException();
      case SyncSessionState.expired:
        throw const SyncPairingExpiredException();
      case SyncSessionState.paired:
        return;
    }
  }

  void _terminate(SyncSessionRecord record, SyncSessionState state) {
    if (record.state == SyncSessionState.paired &&
        state != SyncSessionState.paired) {
      // Активный канал закрываем только явно (reject/cancelAll).
    }
    record.state = state;
    record.terminatedAt = DateTime.now();
    record.channel.destroy();
    record.completeOnce(state);
  }

  void _validateRemote({
    required String publicKey,
    required String fingerprint,
    required String nonce,
  }) {
    if (!SyncProtocol.isValidFingerprint(fingerprint)) {
      throw const SyncProtocolException();
    }
    try {
      if (_crypto.fingerprintOf(publicKey) != fingerprint) {
        throw const SyncProtocolException();
      }
      final nonceBytes = base64Decode(nonce);
      if (nonceBytes.length < 16 || nonceBytes.length > 64) {
        throw const SyncProtocolException();
      }
    } on SyncCryptoException {
      throw const SyncProtocolException();
    } on FormatException {
      throw const SyncProtocolException();
    }
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  void _sweepAndEmit() {
    _registry.sweep();
    _emitPending();
  }

  void _emitPending() {
    if (_controller.isClosed) return;
    final list =
        _registry
            .pending()
            .where((r) => r.requiresApproval)
            .map((r) => r.toRequest())
            .toList()
          ..sort((a, b) => a.alias.compareTo(b.alias));
    if (_samePending(list, _lastPending)) return;
    _lastPending = list;
    _controller.add(list);
  }

  bool _samePending(List<PairingRequest> a, List<PairingRequest> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
