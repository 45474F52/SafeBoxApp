import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:safebox/data/mappers/sync_change_dto.dart';
import 'package:safebox/data/sync/engine/sync_exchange_handler.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/autofill_host.dart';
import 'package:safebox/data/mappers/cross_device_autofill_dto.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/pairing/pairing_service_impl.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox_bridge/autofill_ipc.dart';

/// HTTP-приёмник sync.
///
/// В обычном режиме: полный функционал (info, pairing, sync, autofill-lookup).
/// В фоновом режиме (BackgroundReceiver): passwords = null, exchange = null,
/// isUnlocked = false — сервер только принимает pairing доверенных пиров
/// и отвечает 403 на autofill-lookup + уведомление о входящем запросе.
final class SyncServer {
  SyncServer({
    required SyncCrypto crypto,
    required PairingServiceImpl pairing,
    required SyncSessionRegistry registry,
    required String Function() alias,
    required DeviceIcon Function() deviceIcon,
    required SyncExchangeHandler Function()? exchange,
    required SettingsRepository settings,
    required PasswordsRepository Function()? passwords,
    required AuditLogRepository audit,
    required bool Function() isUnlocked,
    required Future<void> Function(String peerAlias, String host, bool locked)
    onLookupRequest,
    CrossDeviceAutofillConfirmationService? confirmation,
  }) : _crypto = crypto,
       _pairing = pairing,
       _registry = registry,
       _alias = alias,
       _deviceIcon = deviceIcon,
       _exchange = exchange,
       _settings = settings,
       _passwords = passwords,
       _audit = audit,
       _isUnlocked = isUnlocked,
       _onLookupRequest = onLookupRequest,
       _confirmation = confirmation;

  final SyncCrypto _crypto;
  final PairingServiceImpl _pairing;
  final SyncSessionRegistry _registry;
  final String Function() _alias;
  final DeviceIcon Function() _deviceIcon;
  final SyncExchangeHandler Function()? _exchange;
  final PasswordsRepository Function()? _passwords;
  final SettingsRepository _settings;
  final AuditLogRepository _audit;
  final bool Function() _isUnlocked;
  final Future<void> Function(String peerAlias, String host, bool locked)
  _onLookupRequest;
  final CrossDeviceAutofillConfirmationService? _confirmation;

  HttpServer? _server;

  int get port => _server?.port ?? 0;

  bool get isRunning => _server != null;

  Future<void> start() async {
    if (_server != null) return;
    HttpServer server;
    try {
      server = await HttpServer.bind(
        InternetAddress.anyIPv4,
        SyncProtocol.preferredHttpPort,
      );
    } on SocketException {
      try {
        server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
      } on SocketException catch (e) {
        AppLogger.error('SyncServer bind failed (${e.osError?.errorCode})');
        throw const SyncNetworkException();
      }
    }
    _server = server;
    shelf_io.serveRequests(server, _buildHandler());
    AppLogger.info('SyncServer listening on port ${server.port}');
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    if (server == null) return;
    try {
      await server.close(force: true);
    } catch (e) {
      AppLogger.warning('SyncServer close failed (${e.runtimeType})');
    }
  }

  Handler _buildHandler() {
    final router = Router()
      ..get(SyncProtocol.routeInfo, _info)
      ..post(SyncProtocol.routePair, _pair)
      ..post(SyncProtocol.routePairConfirm, _pairConfirm)
      ..get(SyncProtocol.routePairStatus, _pairStatus)
      ..post(SyncProtocol.routePairReject, _pairReject)
      ..post(SyncProtocol.routeSync, _sync)
      ..post(SyncProtocol.routeSyncAck, _syncAck)
      ..post(SyncProtocol.routeAutofillLookup, _autofillLookup);
    return const Pipeline().addMiddleware(_guard).addHandler(router.call);
  }

  Handler _guard(Handler inner) => (Request request) async {
    if (!_isPrivateSource(request)) {
      return _error(const SyncNotTrustedException(), status: 403);
    }
    try {
      return await inner(request);
    } on SyncException catch (e) {
      return _error(e);
    } catch (e) {
      AppLogger.error('SyncServer handler failed (${e.runtimeType})');
      return _error(const SyncUnknownException());
    }
  };

  Future<Response> _info(Request request) async {
    final identity = await _crypto.identity();
    return _json(
      SyncInfoDto(
        alias: SyncProtocol.sanitizeAlias(_alias()),
        version: SyncProtocol.version,
        fingerprint: identity.fingerprint,
        deviceIcon: _deviceIcon().name,
      ).toJson(),
    );
  }

  Future<Response> _pair(Request request) async {
    final dto = PairInitRequestDto.fromJson(
      await _body(request, SyncProtocol.maxPairBodyBytes),
    );
    final result = await _pairing.acceptPair(dto, ip: _remoteIp(request));
    return _json(result.toJson());
  }

  Future<Response> _pairConfirm(Request request) async {
    final dto = PairConfirmRequestDto.fromJson(
      await _body(request, SyncProtocol.maxPairBodyBytes),
    );
    final result = await _pairing.acceptConfirm(dto);
    return _json(result.toJson());
  }

  Future<Response> _pairStatus(Request request) async {
    final sessionId = request.url.queryParameters['sessionId'] ?? '';
    return _json(_pairing.statusOf(sessionId).toJson());
  }

  Future<Response> _pairReject(Request request) async {
    final dto = PairSessionRequestDto.fromJson(
      await _body(request, SyncProtocol.maxPairBodyBytes),
    );
    await _pairing.acceptReject(dto.sessionId);
    return _json(const PairStatusDto(status: 'rejected').toJson());
  }

  Future<Response> _sync(Request request) async {
    // В фоне обмен данными невозможен.
    final exchange = _exchange;
    if (exchange == null) throw const SyncNotRunningException();
    if (!_isUnlocked()) throw const SyncNotRunningException();
    final record = await _session(request, SyncProtocol.aadSyncRequest);
    final body = SyncBatchRequestDto.fromJson(record.plain);
    final result = await exchange().handleBatch(
      body,
      remoteFingerprint: record.record.fingerprint,
    );
    return _sealed(
      record.record,
      result.toJson(),
      SyncProtocol.aadSyncResponse,
    );
  }

  Future<Response> _syncAck(Request request) async {
    final exchange = _exchange;
    if (exchange == null) throw const SyncNotRunningException();
    if (!_isUnlocked()) throw const SyncNotRunningException();
    final record = await _session(request, SyncProtocol.aadAckRequest);
    final body = SyncAckRequestDto.fromJson(record.plain);
    final result = await exchange().handleAck(
      body,
      remoteFingerprint: record.record.fingerprint,
    );
    return _sealed(record.record, result.toJson(), SyncProtocol.aadAckResponse);
  }

  Future<Response> _autofillLookup(Request request) async {
    final inbound = await _session(
      request,
      SyncProtocol.aadAutofillLookupRequest,
      limit: SyncProtocol.maxAutofillLookupBodyBytes,
    );
    final record = inbound.record;
    final dto = CrossDeviceAutofillLookupRequestDto.fromJson(inbound.plain);
    final host = autofillHost(dto.url);
    if (host.isEmpty || !SyncProtocol.isValidRequestId(dto.requestId)) {
      throw const SyncProtocolException();
    }

    final alias = SyncProtocol.sanitizeAlias(record.alias);
    final passwords = _passwords;
    // Фон: пароли недоступны, отдавать нечего.
    final locked = passwords == null || !_isUnlocked();

    AppLogger.info('Autofill lookup from $alias for $host (locked=$locked)');

    await _notifyIncoming(alias, host, locked);

    if (locked) {
      await _auditServed(alias, host, found: false, reason: 'locked');
      throw const SyncAutofillDeniedException();
    }

    final settings = await _settings.get();
    if (!settings.crossDeviceAutofillEnabled) {
      await _auditServed(alias, host, found: false, reason: 'disabled');
      throw const SyncAutofillDeniedException();
    }

    if (settings.crossDeviceAutofillRequireConfirmation) {
      final confirmation = _confirmation;
      var approved = false;
      if (confirmation != null) {
        try {
          approved = await confirmation
              .requestConfirmation(
                peerAlias: alias,
                host: host,
                timeout: SyncProtocol.autofillConfirmationTimeout,
              )
              .timeout(
                SyncProtocol.autofillConfirmationTimeout +
                    const Duration(seconds: 1),
                onTimeout: () => false,
              );
        } catch (e) {
          AppLogger.warning('Autofill confirmation failed (${e.runtimeType})');
          approved = false;
        }
      }
      if (!approved) {
        await _auditServed(alias, host, found: false, reason: 'denied');
        throw const SyncAutofillDeniedException();
      }
    }

    final items = await passwords().getAll();
    PasswordItem? best;
    for (final item in items) {
      if (item.deletedAt != null) continue;
      if (!AutofillMatcher.matches(host, item.url)) continue;
      if (autofillHost(item.url) == host) {
        best = item;
        break;
      }
      best ??= item;
    }

    await _auditServed(
      alias,
      host,
      found: best != null,
      reason: best != null ? 'found' : 'not_found',
    );

    final body = best == null
        ? const CrossDeviceAutofillLookupResponseDto(found: false).toJson()
        : CrossDeviceAutofillLookupResponseDto(
            found: true,
            id: best.id,
            title: best.title,
            login: best.login,
            password: best.password.value,
          ).toJson();

    return _sealed(record, body, SyncProtocol.aadAutofillLookupResponse);
  }

  Future<void> _notifyIncoming(String alias, String host, bool locked) async {
    try {
      await _onLookupRequest(alias, host, locked);
    } catch (e) {
      AppLogger.warning('Autofill incoming notify failed (${e.runtimeType})');
    }
  }

  Future<void> _auditServed(
    String alias,
    String host, {
    required bool found,
    required String reason,
  }) async {
    try {
      await _audit.log(
        AuditEventType.crossDeviceAutofillServed,
        details: 'peer=$alias, url=$host, found=$found, reason=$reason',
      );
    } catch (e) {
      AppLogger.warning('Autofill audit failed (${e.runtimeType})');
    }
  }

  Future<_Inbound> _session(Request request, String route, {int? limit}) async {
    final envelope = SyncEnvelopeDto.fromJson(
      await _body(request, limit ?? SyncProtocol.maxSyncBodyBytes),
    );
    final identity = await _crypto.identity();
    if (envelope.fingerprint == identity.fingerprint) {
      AppLogger.warning('self-request ignored');
      throw const SyncProtocolException();
    }
    final record = _registry.byId(envelope.sessionId);
    if (record == null ||
        record.state != SyncSessionState.paired ||
        record.fingerprint != envelope.fingerprint) {
      throw const SyncNoSessionException();
    }
    final plain = record.channel.open(
      SyncSealedPayload(
        iv: base64Decode(envelope.iv),
        cipherText: base64Decode(envelope.data),
      ),
      route: route,
    );
    return _Inbound(record, syncJsonMap(jsonDecode(utf8.decode(plain))));
  }

  Future<Response> _sealed(
    SyncSessionRecord record,
    Map<String, dynamic> body,
    String route,
  ) async {
    final identity = await _crypto.identity();
    final sealed = record.channel.seal(
      utf8.encode(jsonEncode(body)),
      route: route,
    );
    return _json(
      SyncEnvelopeDto(
        sessionId: record.sessionId,
        fingerprint: identity.fingerprint,
        iv: base64Encode(sealed.iv),
        data: base64Encode(sealed.cipherText),
      ).toJson(),
    );
  }

  Future<Map<String, dynamic>> _body(Request request, int limit) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      builder.add(chunk);
      if (builder.length > limit) throw const SyncProtocolException();
    }
    try {
      return syncJsonMap(jsonDecode(utf8.decode(builder.toBytes())));
    } on FormatException {
      throw const SyncProtocolException();
    }
  }

  Response _json(Map<String, dynamic> body, {int status = 200}) => Response(
    status,
    body: jsonEncode(body),
    headers: const {'content-type': 'application/json'},
  );

  Response _error(SyncException e, {int? status}) => _json(
    SyncErrorDto(error: syncErrorCode(e)).toJson(),
    status: status ?? syncErrorHttpStatus(e),
  );

  HttpConnectionInfo? _connectionInfo(Request request) {
    final info =
        request.context['shelf.io.connection_info'] ??
        request.context['shelf.io/connection_info'];
    return info is HttpConnectionInfo ? info : null;
  }

  String _remoteIp(Request request) {
    final info = _connectionInfo(request);
    if (info == null) {
      AppLogger.warning('SyncServer: no connection info in request context');
      return '';
    }
    return info.remoteAddress.address;
  }

  bool _isPrivateSource(Request request) {
    final info = _connectionInfo(request);
    if (info == null) return true;
    final address = info.remoteAddress;
    if (address.isLoopback) return true;
    if (address.type != InternetAddressType.IPv4) return false;
    final bytes = address.rawAddress;
    if (bytes.length != 4) return false;
    if (bytes[0] == 10) return true;
    if (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) return true;
    if (bytes[0] == 192 && bytes[1] == 168) return true;
    if (bytes[0] == 169 && bytes[1] == 254) return true;
    return false;
  }
}

final class _Inbound {
  const _Inbound(this.record, this.plain);

  final SyncSessionRecord record;
  final Map<String, dynamic> plain;
}
