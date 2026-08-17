import 'package:safebox/core/crypto/sync_sas.dart';
import 'package:safebox/core/crypto/sync_secure_channel.dart';
import 'package:safebox/data/sync/pairing/sync_session.dart';
import 'package:safebox/data/sync/protocol/sync_error_type.dart';
import 'package:safebox/data/sync/protocol/sync_protocol.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/domain/sync/entities/sync_decision.dart';
import 'package:safebox/domain/sync/entities/sync_result.dart';

final class SyncAuthorizationResult {
  const SyncAuthorizationResult._({this.session, this.error, this.uiResult});

  final SyncSession? session;
  final SyncErrorResponse? error;
  final SyncResult? uiResult;

  bool get isApproved => session != null;

  factory SyncAuthorizationResult.approved(SyncSession session) {
    return SyncAuthorizationResult._(session: session);
  }

  factory SyncAuthorizationResult.cooldown(int retryAfter) {
    return SyncAuthorizationResult._(
      error: SyncErrorResponse(
        errorType: SyncErrorType.cooldown,
        retryAfter: retryAfter,
      ),
      uiResult: const SyncResult.error(message: 'Sync cooldown active'),
    );
  }

  factory SyncAuthorizationResult.cancelled() {
    return SyncAuthorizationResult._(
      uiResult: const SyncResult.cancelled(message: 'Sync cancelled'),
    );
  }

  factory SyncAuthorizationResult.badRequest() {
    return SyncAuthorizationResult._(
      error: const SyncErrorResponse(errorType: SyncErrorType.emptyBody),
    );
  }
}

final class SyncAuthorizationService {
  SyncAuthorizationService({
    required this.sessions,
    required this.showSyncNotification,
    this.cooldown = const Duration(minutes: 5),
  });

  final SyncSessionStore sessions;
  final Future<SyncDecision> Function({
    Device? remoteDevice,
    required String sasCode,
  })
  showSyncNotification;
  final Duration cooldown;

  DateTime? _nextAllowedInboundSync;

  bool get isSpamProtected {
    final next = _nextAllowedInboundSync;

    if (next == null) return false;

    return DateTime.now().isBefore(next);
  }

  int get remainingCooldownSeconds {
    final next = _nextAllowedInboundSync;

    if (next == null) {
      return 0;
    }

    final difference = next.difference(DateTime.now()).inSeconds;

    return difference < 0 ? 0 : difference;
  }

  Future<SyncAuthorizationResult> authorizeIncoming(
    HandshakeRequest request,
    SyncSecureChannel channel,
  ) async {
    if (isSpamProtected) {
      return SyncAuthorizationResult.cooldown(remainingCooldownSeconds);
    }

    if (request.publicKey.isEmpty) {
      return SyncAuthorizationResult.badRequest();
    }

    channel.establish(request.publicKey);

    final sas = SyncSas.compute(
      localPublicKeyBase64: channel.localPublicKeyBase64,
      remotePublicKeyBase64: request.publicKey,
    );

    final decision = await showSyncNotification(
      remoteDevice: request.device,
      sasCode: sas,
    );

    if (decision == SyncDecision.cancel) {
      _nextAllowedInboundSync = DateTime.now().add(cooldown);
      return SyncAuthorizationResult.cancelled();
    }

    final session = SyncSession.create(
      decision: decision,
      secureChannel: channel,
      remoteDevice: request.device,
      sasCode: sas,
    );

    sessions.add(session);

    return SyncAuthorizationResult.approved(session);
  }

  SyncSession? validateSessionToken(String? token) {
    if (token == null || token.isEmpty) {
      return null;
    }

    return sessions.find(token);
  }

  static String? bearerTokenFromHeader(String? headerValue) {
    if (headerValue == null || headerValue.isEmpty) {
      return null;
    }

    const prefix = 'Bearer ';

    if (!headerValue.startsWith(prefix)) {
      return null;
    }

    final token = headerValue.substring(prefix.length).trim();

    return token.isEmpty ? null : token;
  }
}
