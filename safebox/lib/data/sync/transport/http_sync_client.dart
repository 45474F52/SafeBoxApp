import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:safebox/data/sync/protocol/sync_protocol.dart';
import 'package:safebox/domain/sync/entities/sync_exceptions.dart';

final class HttpSyncClient {
  const HttpSyncClient({
    this.port = 1409,
    this.timeout = const Duration(seconds: 30),
  });

  final int port;
  final Duration timeout;

  Future<HandshakeResponse> handshake(
  String ip,
  HandshakeRequest request,
) async {
  final response = await http
      .post(
        _uri(ip, SyncRoutes.handshake),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      )
      .timeout(timeout);

  if (response.statusCode == HttpStatus.tooManyRequests) {
    throw SyncCooldownException.fromBody(response.body);
  }

  if (response.statusCode == HttpStatus.badRequest) {
    throw SyncProtocolException.fromBody(response.body);
  }

  if (response.statusCode != HttpStatus.ok) {
    throw SyncHttpException(response.statusCode, response.body);
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;
  return HandshakeResponse.fromJson(json);
}

  Future<EncryptedPayload> fetchData(
    String ip, {
    required String sessionToken,
  }) async {
    final response = await http
        .get(
          _uri(ip, SyncRoutes.data),
          headers: {
            SyncHeaders.authorization: SyncHeaders.bearer(sessionToken),
          },
        )
        .timeout(timeout);

    if (response.statusCode == HttpStatus.forbidden) {
      throw const SyncSessionException('Session invalid or expired');
    }

    if (response.statusCode != HttpStatus.ok) {
      throw SyncHttpException(response.statusCode, response.body);
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return EncryptedPayload.fromJson(json);
  }

  Future<void> pushData(
    String ip,
    EncryptedPayload payload, {
    required String sessionToken,
  }) async {
    final response = await http
        .post(
          _uri(ip, SyncRoutes.pushData),
          headers: {
            'Content-Type': 'application/json',
            SyncHeaders.authorization: SyncHeaders.bearer(sessionToken),
          },
          body: jsonEncode(payload.toJson()),
        )
        .timeout(timeout);

    if (response.statusCode == HttpStatus.forbidden) {
      throw const SyncSessionException('Session invalid or expired');
    }

    if (response.statusCode != HttpStatus.ok) {
      throw SyncHttpException(response.statusCode, response.body);
    }
  }

  Uri _uri(String ip, String path) {
    return Uri.parse('http://$ip:$port$path');
  }
}

final class SyncHttpException implements Exception {
  const SyncHttpException(
    this.statusCode,
    this.body,
  );

  final int statusCode;
  final String body;

  @override
  String toString() {
    return 'SyncHttpException($statusCode): $body';
  }
}

final class SyncSessionException implements Exception {
  const SyncSessionException(this.message);

  final String message;

  @override
  String toString() {
    return 'SyncSessionException: $message';
  }
}