import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:safebox_bridge/env.dart';

final class AutofillServer {
  final _client = HttpClient();
  final _wsClients = <WebSocket>[];

  String? _sessionToken;

  Future<void> start() async {
    _client.idleTimeout = const Duration(seconds: 30);
    final server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      Env.port,
    );
    server.listen(_handleRequest);
    print('Bridge listening to ${server.address.host}:${Env.port}');
  }

  void stop() {
    _client.close(force: true);
    for (final ws in _wsClients) {
      ws.close();
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    print('Request: ${request.method} ${request.uri.path}');
    switch (request.uri.path) {
      case '/ping':
        _respond(request, HttpStatus.ok, {'status': 'OK'});
        break;
      case '/shutdown':
        stop();
        exit(0);
      case '/ws':
        if (request.headers.value('Upgrade')?.toLowerCase() == 'websocket') {
          await _handleWebSocket(request);
        }
        break;
      case '/autofill':
        if (request.method == 'POST') {
          print('/autofill called');
          await _handleAutofill(request);
        }
        break;
      case '/sync':
        if (request.method == 'POST') {
          print('/sync called');
          await _handleSync(request);
        }
        break;
      case '/prompt-unlock':
        if (request.method == 'POST') {
          print('/prompt-unlock called');
          await _handlePromptUnlock(request);
        }
        break;
      case '/unlock-with-password':
        if (request.method == 'POST') {
          await _handleUnlockWithPassword(request);
        }
        break;
      default:
        _respond(request, HttpStatus.notFound, {'error': 'Not Found'});
        break;
    }
  }

  Future<void> _handleWebSocket(HttpRequest request) async {
    final ws = await WebSocketTransformer.upgrade(request);
    _wsClients.add(ws);
    ws.listen(
      (data) => _handleWsMessage(ws, data),
      onDone: () => _wsClients.remove(ws),
      onError: (_) => _wsClients.remove(ws),
    );
  }

  void _handleWsMessage(WebSocket socket, dynamic data) {
    // TODO
  }

  Future<void> _handleAutofill(HttpRequest request) async {
    final auth = request.headers.value('X-Auth');

    print(
      'Autofill request, X-Auth: ${auth?.isNotEmpty == true ? "***" : "null"}',
    );
    print(
      'Session token: ${_sessionToken?.isNotEmpty == true ? "***" : "null"}',
    );
    print('Auth match: ${auth == _sessionToken}');

    if (auth != _sessionToken || _sessionToken == null) {
      print('Rejecting: token mismatch');
      return _respond(request, HttpStatus.unauthorized, {'error': 'Locked'});
    }

    final body = await utf8.decoder.bind(request).join();
    print('Request body: $body');

    try {
      final appReq = await _client.postUrl(
        Uri.parse('http://127.0.0.1:${Env.appPort}/lookup'),
      );
      appReq.headers.contentType = ContentType.json;

      final token = _sessionToken;
      if (token != null) {
        appReq.headers.set('authorization', 'Bearer $token');
      }

      appReq.write(body);

      print('Sent to SafeBox');

      final appRes = await appReq.close().timeout(const Duration(seconds: 5));
      final result = await appRes.transform(utf8.decoder).join();

      print('SafeBox status: ${appRes.statusCode}');
      print('SafeBox body: $result');

      final decoded = json.decode(result);

      if (decoded is List) {
        _respond(request, appRes.statusCode, decoded);
      } else if (decoded is Map) {
        _respond(request, appRes.statusCode, decoded);
      } else {
        _respond(request, appRes.statusCode, []);
      }
      print('Response sent to extension');
    } on TimeoutException {
      print('Timeout to SafeBox');
      _respond(request, HttpStatus.gatewayTimeout, {
        'error': 'SafeBox timeout',
      });
    } catch (e) {
      print('Error: $e');
      _respond(request, HttpStatus.badGateway, {
        'error': 'SafeBox unavailable',
      });
    }
  }

  Future<void> _handleSync(HttpRequest request) async {
    final data = json.decode(await utf8.decoder.bind(request).join());
    final action = data['action'] as String;

    if (action == 'unlock') {
      _sessionToken = data['token'] as String?;
    } else if (action == 'lock') {
      _sessionToken = null;
    }

    _broadcast({
      'type': action == 'lock' ? 'locked' : 'token_update',
      'token': _sessionToken,
    });
    _respond(request, HttpStatus.ok, {'status': 'ok'});
  }

  Future<void> _handlePromptUnlock(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    final data = json.decode(body);

    // Если есть 'action' → это синхронизация токена (от SafeBox)
    if (data['action'] != null) {
      await _handleSync(request);
      return;
    }

    // Если нет 'action' → это запрос от расширения, проксируем в SafeBox
    print('Proxying /prompt-unlock to SafeBox:1364');

    try {
      final safeReq = await _client.postUrl(
        Uri.parse('http://127.0.0.1:${Env.appPort}/prompt-unlock'),
      );
      safeReq.headers.contentType = ContentType.json;
      safeReq.write(body);

      final safeRes = await safeReq.close().timeout(const Duration(seconds: 5));
      final result = await safeRes.transform(utf8.decoder).join();

      _respond(request, safeRes.statusCode, json.decode(result));
    } on TimeoutException {
      _respond(request, HttpStatus.gatewayTimeout, {
        'error': 'SafeBox timeout',
      });
    } catch (e) {
      print('Proxy error: $e');
      _respond(request, HttpStatus.badGateway, {
        'error': 'SafeBox unavailable',
      });
    }
  }

  Future<void> _handleUnlockWithPassword(HttpRequest request) async {
    final body = json.decode(await utf8.decoder.bind(request).join());
    final password = body['password'] as String?;

    if (password == null || password.isEmpty) {
      return _respond(request, HttpStatus.badRequest, {
        'error': 'Password required',
      });
    }

    try {
      final appReq = await _client.postUrl(
        Uri.parse('http://127.0.0.1:${Env.appPort}/unlock-without-ui'),
      );
      appReq.headers.contentType = ContentType.json;
      appReq.write(jsonEncode({'password': password}));

      final appRes = await appReq.close().timeout(const Duration(seconds: 5));
      final result = await appRes.transform(utf8.decoder).join();

      print('SafeBox unlock response: $result');

      if (appRes.statusCode == HttpStatus.ok) {
        final data = json.decode(result);
        if (data['token'] != null) {
          _sessionToken = data['token'];
          print(
            'Token updated from unlock-with-password: ${_sessionToken?.substring(0, 8)}...',
          );
          _broadcast({'type': 'token_update', 'token': _sessionToken});
        } else {
          print('No token in response');
        }
      } else {
        print('Unlock failed: ${appRes.statusCode}');
      }

      _respond(request, appRes.statusCode, json.decode(result));
    } on TimeoutException {
      print('Unlock timeout');
      _respond(request, HttpStatus.gatewayTimeout, {
        'error': 'SafeBox timeout',
      });
    } catch (e) {
      print('Unlock error: $e');
      _respond(request, HttpStatus.badGateway, {
        'error': 'SafeBox unavailable',
      });
    }
  }

  void _broadcast(Map<String, dynamic> data) {
    final payload = json.encode(data);
    for (final ws in List<WebSocket>.from(_wsClients)) {
      ws.add(payload);
      ws.handleError((_) => _wsClients.remove(ws));
    }
  }

  void _respond(HttpRequest request, int status, dynamic data) {
    request.response.headers.contentType = ContentType.json;
    request.response.statusCode = status;
    request.response.write(json.encode(data));
    request.response.close();
  }
}
