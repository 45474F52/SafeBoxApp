import 'package:safebox/core/error/sync_exception.dart';

abstract final class SyncProtocol {
  static const version = '1.0';

  static const multicastGroup = '224.0.0.167';
  static const broadcastAddress = '255.255.255.255';
  static const discoveryPort = 53317;
  static const preferredHttpPort = 53318;

  static const routeInfo = '/api/info';
  static const routePair = '/api/pair';
  static const routePairConfirm = '/api/pair/confirm';
  static const routePairStatus = '/api/pair/status';
  static const routePairReject = '/api/pair/reject';
  static const routeSync = '/api/sync';
  static const routeSyncAck = '/api/sync/ack';
  static const routeAutofillLookup = '/api/autofill-lookup';

  /// AAD-маршруты: запрос и ответ не взаимозаменяемы (anti-reflection).
  static const aadSyncRequest = '/api/sync:req';
  static const aadSyncResponse = '/api/sync:res';
  static const aadAckRequest = '/api/sync/ack:req';
  static const aadAckResponse = '/api/sync/ack:res';
  static const aadAutofillLookupRequest = '/api/autofill-lookup:req';
  static const aadAutofillLookupResponse = '/api/autofill-lookup:res';

  static const phasePush = 'push';
  static const phasePull = 'pull';
  static const phaseCommit = 'commit';

  static const modeFull = 'full';
  static const modeSendOnly = 'sendOnly';

  static const announceInterval = Duration(seconds: 3);
  static const peerTimeout = Duration(seconds: 10);
  static const sweepInterval = Duration(seconds: 2);
  static const pairTtl = Duration(seconds: 60);
  static const statusPollInterval = Duration(seconds: 1);
  static const httpTimeout = Duration(seconds: 10);
  static const tombstoneTtl = Duration(seconds: 30);
  static const syncHttpTimeout = Duration(seconds: 60);
  static const tombstoneRetention = Duration(days: 30);

  /// Общий таймаут cross-device lookup на все peer. Не настраивается.
  /// 45 с: пользователю нужно время взять телефон и ответить.
  static const autofillLookupTimeout = Duration(seconds: 45);

  /// Окно локального подтверждения на принимающей стороне.
  /// Меньше общего таймаута, чтобы deny/allow успел дойти до инициатора.
  static const autofillConfirmationTimeout = Duration(seconds: 40);

  static const maxAutofillLookupPeers = 3;

  static const maxSasAttempts = 3;
  static const maxPendingSessions = 8;
  static const maxPeers = 64;
  static const maxDatagramBytes = 2048;
  static const maxPairBodyBytes = 8 * 1024;
  static const maxSyncBodyBytes = 4 * 1024 * 1024;
  static const maxAutofillLookupBodyBytes = 64 * 1024;
  static const maxAliasLength = 64;
  static const maxBatchItems = 100;
  static const maxBatchBytes = 512 * 1024;
  static const maxBatches = 512;

  static final _fingerprintPattern = RegExp(r'^[0-9a-f]{64}$');
  static final _sessionIdPattern = RegExp(r'^[0-9a-fA-F-]{16,64}$');

  static bool isValidFingerprint(String value) =>
      _fingerprintPattern.hasMatch(value);

  static bool isValidSessionId(String value) =>
      _sessionIdPattern.hasMatch(value);

  static bool isValidRequestId(String value) =>
      _sessionIdPattern.hasMatch(value);

  static bool isValidPort(int value) => value > 0 && value <= 65535;

  static bool isValidPhase(String value) =>
      value == phasePush || value == phasePull || value == phaseCommit;

  /// Убирает управляющие символы и обрезает длину.
  static String sanitizeAlias(String value) {
    final cleaned = value.replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '').trim();
    if (cleaned.isEmpty) return 'SafeBox';
    return cleaned.length <= maxAliasLength
        ? cleaned
        : cleaned.substring(0, maxAliasLength);
  }
}

/// jsonDecode → типизированная карта или SyncProtocolException.
Map<String, dynamic> syncJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const SyncProtocolException();
}
