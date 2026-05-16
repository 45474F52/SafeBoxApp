import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:safebox/main.dart' as main;
import 'package:safebox/services/api/autofill_request_queue.dart';
import 'package:safebox/services/api/data_handler.dart';
import 'package:safebox/services/helpers/env.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/security/secure_key_manager.dart';
import 'package:uuid/uuid.dart';
import 'package:window_manager/window_manager.dart';

abstract final class ApiServer {
  static HttpServer? _server;

  static Future<void> start() async {
    final port = Env.apiPort;

    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    AppLogger.info(
      'API Server running on http://${_server!.address.host}:$port',
    );

    _server!.listen((request) async {
      try {
        await _handleRequest(request);
      } catch (e) {
        _sendError(request, e.toString());
      }
    });
  }

  static Future<void> stop() async {
    await _server?.close();
  }

  static void unlock(String newToken) {
    _syncCoreState('unlock', token: newToken);
  }

  static void lock() {
    SecureKeyManager.clearCurrentKey();
    _syncCoreState('lock');
  }

  static Future<void> _syncCoreState(String action, {String? token}) async {
    try {
      final client = HttpClient();
      final request = await client.postUrl(
        Uri.parse('http://127.0.0.1:${Env.bridgePort}/sync'),
      );
      request.headers.contentType = ContentType.json;
      request.write(json.encode({'action': action, 'token': token}));
      await request.close();
      client.close();
    } catch (_) {}
  }

  static Future<void> _handleRequest(HttpRequest request) async {
    switch (request.uri.path) {
      case '/ping':
        _respond(request, HttpStatus.ok, {'status': 'ok'});
        break;
      case '/lookup':
        if (request.method == 'POST') {
          await _lookupData(request);
        } else {
          _respond(request, HttpStatus.notImplemented, {
            'error': 'not implemented',
          });
        }
        break;
      case '/prompt-unlock':
        if (request.method == 'POST') {
          await _handlePromptUnlock(request);
        } else {
          _respond(request, HttpStatus.notImplemented, {
            'error': 'not implemented',
          });
        }
        break;
      case '/unlock-without-ui':
        if (request.method == 'POST') {
          await _handleUnlockWithoutUI(request);
        } else {
          _respond(request, HttpStatus.notImplemented, {
            'error': 'not implemented',
          });
        }
        break;
      default:
        _respond(request, HttpStatus.notFound, {'error': 'not found'});
        break;
    }
  }

  static void _sendError(HttpRequest request, String message) {
    AppLogger.error('API ERROR: $message');
    request.response.statusCode = HttpStatus.internalServerError;
    request.response.write(message);
    request.response.close();
  }

  static Future<void> _lookupData(HttpRequest request) async {
    final body = json.decode(await utf8.decoder.bind(request).join());
    final url = body['url'] as String;
    final domain = Uri.tryParse(url)?.host ?? url;

    final key = SecureKeyManager.getCurrentKey();
    if (key != null) {
      try {
        final credentials = await DataHandler.getPasswordsForDomain(
          domain,
          key,
        );

        _respond(request, HttpStatus.ok, credentials);
      } catch (e) {
        AppLogger.error('Error getting passwords: $e');
        _sendError(request, e.toString());
      }
      return;
    }

    _respond(request, HttpStatus.unauthorized, {'error': 'locked'});
  }

  static void _respond(HttpRequest request, int code, dynamic data) {
    request.response.headers.contentType = ContentType.json;
    request.response.statusCode = code;
    request.response.write(json.encode(data));
    request.response.close();
  }

  static Future<void> _handlePromptUnlock(HttpRequest request) async {
    await windowManager.setAlwaysOnTop(true);
    await windowManager.show();
    await windowManager.focus();

    final context = main.navigatorKey.currentContext;
    if (context == null || !context.mounted) {
      return _respond(request, HttpStatus.serviceUnavailable, {
        'error': 'UI unavailable',
      });
    }

    try {
      final password = await _showUnlockDialog(context);
      if (password == null) {
        throw Exception('Cancelled');
      }

      final success = await SecureKeyManager.loginWithPassword(password);
      if (!success) {
        throw Exception('Invalid password');
      }

      final key = SecureKeyManager.getCurrentKey();
      if (key == null) {
        throw Exception('Key lost');
      }

      await AutofillRequestQueue().resolveAll((domain) async {
        final credentials = await DataHandler.getPasswordsForDomain(
          domain,
          key,
        );

        if (credentials.length > 1 && context.mounted) {
          final selected = await _showAccountSelectionDialog(
            context,
            credentials,
          );
          return selected != null ? [selected] : [];
        }

        return credentials;
      });

      final newToken = const Uuid().v4();
      unlock(newToken);
      _respond(request, HttpStatus.ok, {'status': 'unlocked'});
    } catch (e) {
      AutofillRequestQueue().rejectAll(e);
      _respond(request, HttpStatus.badRequest, {'error': e.toString()});
    } finally {
      await windowManager.setAlwaysOnTop(false);
    }
  }

  static Future<void> _handleUnlockWithoutUI(HttpRequest request) async {
    final body = json.decode(await utf8.decoder.bind(request).join());
    final password = body['password'] as String?;

    if (password == null || password.isEmpty) {
      return _respond(request, HttpStatus.badRequest, {
        'error': 'Password required',
      });
    }

    final success = await SecureKeyManager.loginWithPassword(password);
    if (!success) {
      return _respond(request, HttpStatus.unauthorized, {
        'error': 'Invalid password',
      });
    }

    final key = SecureKeyManager.getCurrentKey();
    if (key == null) {
      return _respond(request, HttpStatus.internalServerError, {
        'error': 'Key error',
      });
    }

    final newToken = const Uuid().v4();
    unlock(newToken);

    _respond(request, HttpStatus.ok, {'status': 'unlocked', 'token': newToken});
  }

  static Future<String?> _showUnlockDialog(BuildContext context) async {
    AppLogger.warning('>>> _showUnlockDialog');
    final completer = Completer<String?>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('🔐 SafeBox Autofill'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter master password to fill credentials'),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              autofocus: true,
              onSubmitted: (v) {
                completer.complete(v);
                Navigator.pop(ctx);
              },
              decoration: const InputDecoration(
                hintText: 'Master password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              completer.complete(null);
              Navigator.pop(ctx);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    await windowManager.setAlwaysOnTop(false);
    return completer.future;
  }

  static Future<Map<String, dynamic>?> _showAccountSelectionDialog(
    BuildContext context,
    List<Map<String, dynamic>> credentials,
  ) async {
    if (credentials.length == 1) return credentials.first;
    AppLogger.warning('>>> _showAccountSelectionDialog');

    final completer = Completer<Map<String, dynamic>?>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('🔐 Выберите аккаунт'),
        content: SizedBox(
          width: 400,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: credentials.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (ctx, i) {
              final cred = credentials[i];
              return ListTile(
                title: Text(cred['login'] ?? 'No login'),
                subtitle: Text(cred['url'] ?? ''),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  completer.complete(cred);
                  Navigator.pop(ctx);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              completer.complete(null);
              Navigator.pop(ctx);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    return completer.future;
  }
}
