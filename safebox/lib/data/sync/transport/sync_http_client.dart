import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/sync_protocol_dto.dart';
import 'package:safebox/data/sync/transport/sync_protocol.dart';

/// HTTP-клиент sync. Сырые ошибки плагинов наружу не выходят.
final class SyncHttpClient {
  SyncHttpClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(
    String ip,
    int port,
    String path, {
    Map<String, String>? query,
    Duration? timeout,
  }) => _send('GET', ip, port, path, query: query, timeout: timeout);

  Future<Map<String, dynamic>> postJson(
    String ip,
    int port,
    String path,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) => _send('POST', ip, port, path, body: body, timeout: timeout);

  void close() => _client.close();

  Future<Map<String, dynamic>> _send(
    String method,
    String ip,
    int port,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    Duration? timeout,
  }) async {
    if (!SyncProtocol.isValidPort(port)) throw const SyncProtocolException();
    final uri = Uri(
      scheme: 'http',
      host: ip,
      port: port,
      path: path,
      queryParameters: query,
    );

    try {
      final request = http.Request(method, uri)
        ..headers['content-type'] = 'application/json'
        ..headers['accept'] = 'application/json';
      if (body != null) request.body = jsonEncode(body);

      final limit = timeout ?? SyncProtocol.httpTimeout;
      final streamed = await _client.send(request).timeout(limit);
      final response = await http.Response.fromStream(streamed).timeout(limit);

      if (response.statusCode != 200) {
        throw syncExceptionFromCode(_errorCode(response.body));
      }
      return syncJsonMap(jsonDecode(response.body));
    } on SyncException {
      rethrow;
    } on TimeoutException {
      throw const SyncTimeoutException();
    } on SocketException catch (e) {
      AppLogger.warning('Sync http: socket error (${e.osError?.errorCode})');
      throw const SyncNetworkException();
    } on HandshakeException {
      throw const SyncNetworkException();
    } on http.ClientException {
      throw const SyncNetworkException();
    } on FormatException {
      throw const SyncProtocolException();
    } catch (e) {
      AppLogger.error('Sync http failed (${e.runtimeType})');
      throw const SyncUnknownException();
    }
  }

  String? _errorCode(String body) {
    try {
      return SyncErrorDto.fromJson(syncJsonMap(jsonDecode(body))).error;
    } catch (_) {
      return null;
    }
  }
}
