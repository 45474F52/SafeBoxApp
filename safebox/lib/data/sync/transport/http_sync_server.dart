import 'dart:convert';
import 'dart:io';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/sync/pairing/sync_session.dart';
import 'package:safebox/data/sync/protocol/sync_error_type.dart';
import 'package:safebox/data/sync/protocol/sync_protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

sealed class HandshakeOutcome {
  const HandshakeOutcome();
}

final class HandshakeApproved extends HandshakeOutcome {
  const HandshakeApproved(this.response);

  final HandshakeResponse response;
}

final class HandshakeRejected extends HandshakeOutcome {
  const HandshakeRejected(this.response);

  final HandshakeResponse response;
}

final class HandshakeCooldown extends HandshakeOutcome {
  const HandshakeCooldown(this.error);

  final SyncErrorResponse error;
}

final class HandshakeBadPayload extends HandshakeOutcome {
  const HandshakeBadPayload(this.error);

  final SyncErrorResponse error;
}

typedef HandshakeHandler = Future<HandshakeOutcome> Function(
  HandshakeRequest request,
);

typedef DataHandler = Future<EncryptedPayload> Function(
  SyncSession session,
);

typedef PushDataHandler = Future<void> Function(
  SyncSession session,
  EncryptedPayload payload,
);

final class HttpSyncServer {
  static const port = 1409;

  HttpServer? _activeServer;

  final HandshakeHandler _onHandshake;
  final DataHandler _onGetData;
  final PushDataHandler _onPushData;
  final SyncSessionStore _sessionStore;

  HttpSyncServer({
    required HandshakeHandler onHandshake,
    required DataHandler onGetData,
    required PushDataHandler onPushData,
    required SyncSessionStore sessionStore,
  })  : _onHandshake = onHandshake,
        _onGetData = onGetData,
        _onPushData = onPushData,
        _sessionStore = sessionStore;

  bool get isRunning => _activeServer != null;

  Future<void> start() async {
    if (_activeServer != null) {
      AppLogger.info('Sync server already running. Skip init');
      return;
    }

    try {
      final router = Router();

      router.post(SyncRoutes.handshake, _handleHandshake);
      router.get(SyncRoutes.data, _handleGetData);
      router.post(SyncRoutes.pushData, _handlePushData);

      final handler = const Pipeline()
          .addMiddleware(logRequests())
          .addHandler(router.call);

      _activeServer = await io.serve(
        handler,
        InternetAddress.anyIPv4,
        port,
        shared: true,
      );

      AppLogger.info(
        'Sync server running on '
        '${_activeServer!.address.address}:${_activeServer!.port}',
      );
    } catch (e) {
      AppLogger.error('Start shelf error: $e');
      _activeServer = null;
      rethrow;
    }
  }

  Future<void> stop() async {
    await _activeServer?.close(force: true);
    _activeServer = null;
  }

  // ============================================================
  // Session validation
  // ============================================================

  SyncSession? _validateSession(Request request) {
    final authHeader = request.headers[SyncHeaders.authorization];
    final token = SyncHeaders.parseBearer(authHeader);

    if (token == null) {
      return null;
    }

    return _sessionStore.find(token);
  }

  // ============================================================
  // Handlers
  // ============================================================

  Future<Response> _handleHandshake(Request request) async {
    try {
      final payload = await request.readAsString();

      if (payload.isEmpty) {
        return _badRequest(
          const SyncErrorResponse(
            errorType: SyncErrorType.emptyBody,
          ),
        );
      }

      final json = jsonDecode(payload) as Map<String, dynamic>;
      final handshakeRequest = HandshakeRequest.fromJson(json);

      final outcome = await _onHandshake(handshakeRequest);

      return switch (outcome) {
        HandshakeApproved() => _ok(outcome.response.toJson()),
        HandshakeRejected() => _ok(outcome.response.toJson()),
        HandshakeCooldown() => _tooManyRequests(outcome.error),
        HandshakeBadPayload() => _badRequest(outcome.error),
      };
    } on FormatException catch (_) {
      return _badRequest(
        const SyncErrorResponse(
          errorType: SyncErrorType.emptyBody,
        ),
      );
    } catch (e) {
      AppLogger.error('Handshake error: $e');
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _handleGetData(Request request) async {
    try {
      final session = _validateSession(request);

      if (session == null) {
        return _forbidden();
      }

      final payload = await _onGetData(session);

      return _ok(payload.toJson());
    } catch (e) {
      AppLogger.error('GET DATA error: $e');
      return Response.internalServerError(body: e.toString());
    }
  }

  Future<Response> _handlePushData(Request request) async {
    try {
      final session = _validateSession(request);

      if (session == null) {
        return _forbidden();
      }

      final payload = await request.readAsString();

      if (payload.isEmpty) {
        return _badRequest(
          const SyncErrorResponse(
            errorType: SyncErrorType.emptyBody,
          ),
        );
      }

      final json = jsonDecode(payload) as Map<String, dynamic>;
      final encryptedPayload = EncryptedPayload.fromJson(json);

      await _onPushData(session, encryptedPayload);

      return _ok({'status': 'success'});
    } on FormatException catch (_) {
      return _badRequest(
        const SyncErrorResponse(
          errorType: SyncErrorType.emptyBody,
        ),
      );
    } catch (e) {
      AppLogger.error('PUSH DATA error: $e');
      return Response.internalServerError(body: e.toString());
    }
  }

  // ============================================================
  // Helpers
  // ============================================================

  Response _ok(Map<String, dynamic> body) {
    return Response.ok(
      jsonEncode(body),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Response _badRequest(SyncErrorResponse error) {
    return Response.badRequest(
      body: jsonEncode(error.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Response _tooManyRequests(SyncErrorResponse error) {
    return Response(
      HttpStatus.tooManyRequests,
      body: jsonEncode(error.toJson()),
      headers: {'Content-Type': 'application/json'},
    );
  }

  Response _forbidden() {
    return Response.forbidden(
      jsonEncode({
        'error': 'Invalid or expired session',
      }),
      headers: {'Content-Type': 'application/json'},
    );
  }
}