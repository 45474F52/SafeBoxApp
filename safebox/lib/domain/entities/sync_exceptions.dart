import 'dart:convert';

import 'package:safebox/data/sync/protocol/sync_error_type.dart';
import 'package:safebox/data/sync/protocol/sync_protocol.dart';

final class SyncCooldownException implements Exception {
  const SyncCooldownException(this.retryAfterSeconds);

  final int retryAfterSeconds;

  factory SyncCooldownException.fromBody(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final error = SyncErrorResponse.fromJson(json);

      return SyncCooldownException(error.retryAfter ?? 0);
    } catch (_) {
      return const SyncCooldownException(0);
    }
  }

  @override
  String toString() {
    return 'SyncCooldownException(retryAfter: ${retryAfterSeconds}s)';
  }
}

final class SyncProtocolException implements Exception {
  const SyncProtocolException(this.errorType);

  final SyncErrorType errorType;

  factory SyncProtocolException.fromBody(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final error = SyncErrorResponse.fromJson(json);

      return SyncProtocolException(error.errorType);
    } catch (_) {
      return const SyncProtocolException(SyncErrorType.emptyBody);
    }
  }

  @override
  String toString() {
    return 'SyncProtocolException(${errorType.name})';
  }
}