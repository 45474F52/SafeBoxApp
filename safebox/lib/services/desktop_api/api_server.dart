// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:safebox/main.dart' as main;
// import 'package:safebox/services/desktop_api/autofill_request_queue.dart';
// import 'package:safebox/services/desktop_api/bridge_secret.dart';
// import 'package:safebox/services/desktop_api/data_handler.dart';
// import 'package:safebox/core/utils/env.dart';
// import 'package:safebox/core/logging/app_logger.dart';
// import 'package:safebox/core/security/secure_key_manager.dart';
// import 'package:safebox/services/auth/login_attempt_manager.dart';
// import 'package:uuid/uuid.dart';
// import 'package:window_manager/window_manager.dart';

// abstract final class ApiServer {
//   static const _promptCooldown = Duration(seconds: 10);

//   static HttpServer? _server;
//   static String? _authToken;
//   static DateTime? _nextAllowedPrompt;

//   static Future<void> start() async {
//     final port = Env.apiPort;

//     _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
//     AppLogger.info(
//       'API Server running on http://${_server!.address.host}:$port',
//     );

//     _server!.listen((request) async {
//       try {
//         await _handleRequest(request);
//       } catch (e) {
//         _sendError(request, e.toString());
//       }
//     });
//   }

//   static Future<void> stop() async {
//     await _server?.close();
//     _server = null;
//   }

//   static void unlock(String newToken) {
//     _authToken = newToken;
//     _syncCoreState('unlock', token: newToken);
//   }

//   static void lock() {
//     _authToken = null;
//     SecureKeyManager.clearCurrentKey();
//     _syncCoreState('lock');
//   }

//   /// Anti-DNS-rebinding: принимаем только прямые запросы к loopback.
//   /// Браузерная страница на attacker.com после rebinding пришлёт
//   /// Host: attacker.com — и будет отклонена.
//   static bool _isHostAllowed(HttpRequest request) {
//     final host = request.headers.value('host');

//     if (host == null || host.isEmpty) return false;

//     var hostname = host;

//     if (hostname.startsWith('[')) {
//       final end = hostname.indexOf(']');
//       if (end <= 0) return false;
//       hostname = hostname.substring(1, end);
//     } else if (hostname.contains(':')) {
//       hostname = hostname.split(':').first;
//     }

//     hostname = hostname.toLowerCase();

//     return hostname == '127.0.0.1' ||
//         hostname == 'localhost' ||
//         hostname == '::1';
//   }

//   /// Bearer-токен обязателен для защищённых эндпоинтов.
//   static bool _isAuthorized(HttpRequest request) {
//     final token = _authToken;

//     if (token == null) return false;

//     final header = request.headers.value('authorization');

//     if (header == null || !header.startsWith('Bearer ')) {
//       return false;
//     }

//     return _constantTimeEquals(header.substring(7), token);
//   }

//   static bool _constantTimeEquals(String a, String b) {
//     final aBytes = utf8.encode(a);
//     final bBytes = utf8.encode(b);

//     if (aBytes.length != bBytes.length) return false;

//     var result = 0;

//     for (var i = 0; i < aBytes.length; i++) {
//       result |= aBytes[i] ^ bBytes[i];
//     }

//     return result == 0;
//   }

//   static bool get _isPromptCoolingDown {
//     final next = _nextAllowedPrompt;

//     return next != null && DateTime.now().isBefore(next);
//   }

//   static Future<void> _syncCoreState(String action, {String? token}) async {
//     try {
//       final client = HttpClient();

//       final request = await client.postUrl(
//         Uri.parse('http://127.0.0.1:${Env.bridgePort}/sync'),
//       );

//       request.headers.contentType = ContentType.json;

//       final secret = BridgeSecret.current;

//       if (secret != null) {
//         request.headers.set('authorization', 'Bearer $secret');
//       }

//       request.write(json.encode({'action': action, 'token': token}));

//       await request.close();
//       client.close();
//     } catch (_) {}
//   }

//   static Future<void> _handleRequest(HttpRequest request) async {
//     if (!_isHostAllowed(request)) {
//       return _respond(request, HttpStatus.forbidden, {
//         'error': 'host not allowed',
//       });
//     }

//     switch (request.uri.path) {
//       case '/ping':
//         _respond(request, HttpStatus.ok, {'status': 'ok'});
//         break;

//       case '/lookup':
//         if (request.method == 'POST') {
//           await _lookupData(request);
//         } else {
//           _respond(request, HttpStatus.notImplemented, {
//             'error': 'not implemented',
//           });
//         }
//         break;

//       case '/prompt-unlock':
//         if (request.method == 'POST') {
//           await _handlePromptUnlock(request);
//         } else {
//           _respond(request, HttpStatus.notImplemented, {
//             'error': 'not implemented',
//           });
//         }
//         break;

//       case '/unlock-without-ui':
//         if (request.method == 'POST') {
//           await _handleUnlockWithoutUI(request);
//         } else {
//           _respond(request, HttpStatus.notImplemented, {
//             'error': 'not implemented',
//           });
//         }
//         break;

//       default:
//         _respond(request, HttpStatus.notFound, {'error': 'not found'});
//     }
//   }

//   static void _sendError(HttpRequest request, String message) {
//     AppLogger.error('API ERROR: $message');
//     request.response.statusCode = HttpStatus.internalServerError;
//     request.response.write(message);
//     request.response.close();
//   }

//   static Future<void> _lookupData(HttpRequest request) async {
//     if (SecureKeyManager.getCurrentKey() == null) {
//       return _respond(request, HttpStatus.unauthorized, {'error': 'locked'});
//     }

//     // пароли только предъявителю валидного токена.
//     if (!_isAuthorized(request)) {
//       return _respond(request, HttpStatus.unauthorized, {
//         'error': 'invalid token',
//       });
//     }

//     final body = json.decode(await utf8.decoder.bind(request).join());
//     final url = body['url'] as String;
//     final domain = Uri.tryParse(url)?.host ?? url;

//     try {
//       final credentials = await DataHandler.getPasswordsForDomain(
//         domain,
//         SecureKeyManager.getCurrentKey()!,
//       );

//       _respond(request, HttpStatus.ok, credentials);
//     } catch (e) {
//       AppLogger.error('Error getting passwords: $e');
//       _sendError(request, e.toString());
//     }
//   }

//   static void _respond(HttpRequest request, int code, dynamic data) {
//     request.response.headers.contentType = ContentType.json;
//     request.response.statusCode = code;
//     request.response.write(json.encode(data));
//     request.response.close();
//   }

//   static Future<void> _handlePromptUnlock(HttpRequest request) async {
//     // Rate-limit: не чаще раза в 10 секунд.
//     if (_isPromptCoolingDown) {
//       return _respond(request, HttpStatus.tooManyRequests, {
//         'error': 'cooldown',
//       });
//     }

//     _nextAllowedPrompt = DateTime.now().add(_promptCooldown);

//     await windowManager.setAlwaysOnTop(true);
//     await windowManager.show();
//     await windowManager.focus();

//     final context = main.navigatorKey.currentContext;
//     if (context == null || !context.mounted) {
//       return _respond(request, HttpStatus.serviceUnavailable, {
//         'error': 'UI unavailable',
//       });
//     }

//     try {
//       final password = await _showUnlockDialog(context);
//       if (password == null) {
//         throw Exception('Cancelled');
//       }

//       final success = await SecureKeyManager.loginWithPassword(password);
//       if (!success) {
//         throw Exception('Invalid password');
//       }

//       final key = SecureKeyManager.getCurrentKey();
//       if (key == null) {
//         throw Exception('Key lost');
//       }

//       await AutofillRequestQueue().resolveAll((domain) async {
//         final credentials = (await DataHandler.getPasswordsForDomain(domain, key))
//           .cast<Map<String, dynamic>>();

//         if (credentials.length > 1 && context.mounted) {
//           final selected = await _showAccountSelectionDialog(
//             context,
//             credentials,
//           );

//           return selected != null ? [selected] : <Map<String, dynamic>>[];
//         }

//         return credentials;
//       });

//       final newToken = const Uuid().v4();
//       unlock(newToken);
//       _respond(request, HttpStatus.ok, {'status': 'unlocked'});
//     } catch (e) {
//       AutofillRequestQueue().rejectAll(e);
//       _respond(request, HttpStatus.badRequest, {'error': e.toString()});
//     } finally {
//       await windowManager.setAlwaysOnTop(false);
//     }
//   }

//   static Future<void> _handleUnlockWithoutUI(HttpRequest request) async {
//     // ГЛАВНЫЙ ФИКС: брутфорс теперь ограничен LoginAttemptManager.
//     if (!await LoginAttemptManager.canAttemptLogin()) {
//       return _respond(request, HttpStatus.tooManyRequests, {
//         'error': 'lockout',
//       });
//     }

//     final body = json.decode(await utf8.decoder.bind(request).join());
//     final password = body['password'] as String?;

//     if (password == null || password.isEmpty) {
//       return _respond(request, HttpStatus.badRequest, {
//         'error': 'Password required',
//       });
//     }

//     final success = await SecureKeyManager.loginWithPassword(password);

//     if (!success) {
//       await LoginAttemptManager.incrementAttempts();

//       return _respond(request, HttpStatus.unauthorized, {
//         'error': 'Invalid password',
//       });
//     }

//     await LoginAttemptManager.resetAttempts();

//     final key = SecureKeyManager.getCurrentKey();

//     if (key == null) {
//       return _respond(request, HttpStatus.internalServerError, {
//         'error': 'Key error',
//       });
//     }

//     final newToken = const Uuid().v4();

//     unlock(newToken);

//     _respond(request, HttpStatus.ok, {'status': 'unlocked', 'token': newToken});
//   }

//   static Future<String?> _showUnlockDialog(BuildContext context) async {
//     AppLogger.warning('>>> _showUnlockDialog');
//     final completer = Completer<String?>();

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AlertDialog(
//         title: const Text('🔐 SafeBox Autofill'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text('Enter master password to fill credentials'),
//             const SizedBox(height: 16),
//             TextField(
//               obscureText: true,
//               autofocus: true,
//               onSubmitted: (v) {
//                 completer.complete(v);
//                 Navigator.pop(ctx);
//               },
//               decoration: const InputDecoration(
//                 hintText: 'Master password',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               completer.complete(null);
//               Navigator.pop(ctx);
//             },
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );

//     await windowManager.setAlwaysOnTop(false);
//     return completer.future;
//   }

//   static Future<Map<String, dynamic>?> _showAccountSelectionDialog(
//     BuildContext context,
//     List<Map<String, dynamic>> credentials,
//   ) async {
//     if (credentials.length == 1) return credentials.first;
//     AppLogger.warning('>>> _showAccountSelectionDialog');

//     final completer = Completer<Map<String, dynamic>?>();

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => AlertDialog(
//         title: const Text('🔐 Выберите аккаунт'),
//         content: SizedBox(
//           width: 400,
//           child: ListView.separated(
//             shrinkWrap: true,
//             itemCount: credentials.length,
//             separatorBuilder: (_, _) => const Divider(),
//             itemBuilder: (ctx, i) {
//               final cred = credentials[i];
//               return ListTile(
//                 title: Text(cred['login'] ?? 'No login'),
//                 subtitle: Text(cred['url'] ?? ''),
//                 trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//                 onTap: () {
//                   completer.complete(cred);
//                   Navigator.pop(ctx);
//                 },
//               );
//             },
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               completer.complete(null);
//               Navigator.pop(ctx);
//             },
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );

//     return completer.future;
//   }
// }
