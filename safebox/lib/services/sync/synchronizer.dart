import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:safebox/models/database/bank_card.dart';
import 'package:safebox/models/database/password_item.dart';
import 'package:safebox/models/sync/sync_result.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/storage/bank_cards_repository.dart';
import 'package:safebox/services/security/data_chipher.dart';
import 'package:safebox/services/storage/passwords_repository.dart';
import 'package:safebox/services/sync/sync_decision.dart';
import 'package:safebox/services/sync/sync_error_type.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';

final class Synchronizer {
  static const port = 1409;

  HttpServer? _activeServer;
  DateTime? _nextAllowedInboundSync;

  late final PasswordsRepository _pRepo;
  late final BankCardsRepository _cRepo;
  late final Future<SyncDecision> Function() _showSyncNotification;
  late final void Function(SyncResult result) _onShelfSendResult;
  late final DataChipher _dataChipher;
  late final Future<void> _runningServerFuture;

  bool get _isSpamProtected {
    if (_nextAllowedInboundSync == null) {
      return false;
    }
    return DateTime.now().isBefore(_nextAllowedInboundSync!);
  }

  static Future<Synchronizer> create(
    PasswordsRepository pRepo,
    BankCardsRepository cRepo,
    Future<SyncDecision> Function() showSyncNotification,
    void Function(SyncResult result) onSheldSendResult,
  ) async {
    final synchronizer = Synchronizer._(
      pRepo,
      cRepo,
      showSyncNotification,
      onSheldSendResult,
    );
    await synchronizer._runningServerFuture;
    return synchronizer;
  }

  Synchronizer._(
    this._pRepo,
    this._cRepo,
    this._showSyncNotification,
    this._onShelfSendResult,
  ) {
    _dataChipher = DataChipher();
    _runningServerFuture = _startShelf();
  }

  Future<void> _startShelf() async {
    try {
      if (_activeServer != null) {
        AppLogger.info('Sync server already runned. Skip init');
        return;
      }

      final router = Router();

      router.post('/handshake', (Request request) async {
        try {
          if (_isSpamProtected) {
            final remainingSeconds = _nextAllowedInboundSync!
                .difference(DateTime.now())
                .inSeconds;

            return Response(
              HttpStatus.tooManyRequests,
              body: jsonEncode({
                'errorType': SyncErrorType.cooldown.name,
                'retryAfter': remainingSeconds,
              }),
            );
          }

          final payload = await request.readAsString();

          if (payload.isEmpty) {
            return Response.badRequest(body: jsonEncode({
              'errorType': SyncErrorType.emptyBody
            }));
          }

          final body = jsonDecode(payload);
          _dataChipher.remotePublicKey = body['publicKey'];

          final decision = await _showSyncNotification();

          if (decision == SyncDecision.cancel) {
            _nextAllowedInboundSync = DateTime.now().add(
              const Duration(minutes: 5),
            );
            _onShelfSendResult(
              const SyncResult.cancelled(message: 'Sync cancelled'),
            );
          } else if (decision == SyncDecision.sendOnly) {
            _onShelfSendResult(
              const SyncResult.done(message: 'Data send successfuly'),
            );
          }

          return Response.ok(
            jsonEncode({
              'publicKey': _dataChipher.publicKey,
              'decision': decision.name,
            }),
            headers: {'Content-Type': 'application/json'},
          );
        } catch (e) {
          AppLogger.error('Start shelf -> HANDSHAKE error: $e');
          _onShelfSendResult(SyncResult.error(message: '$e'));
          return Response.internalServerError(body: e.toString());
        }
      });

      router.get('/data', (Request request) async {
        try {
          final passwords = _pRepo.all;
          final cards = _cRepo.all;

          final payload = {
            'passwords': passwords.map((p) => p.toJson()).toList(),
            'cards': cards.map((c) => c.toJson()).toList(),
          };
          final dataBytes = utf8.encode(jsonEncode(payload));

          final encrypted = _dataChipher.encrypt(dataBytes);

          return Response.ok(
            jsonEncode({'data': encrypted['data'], 'iv': encrypted['iv']}),
            headers: {'Content-Type': 'application/json'},
          );
        } catch (e) {
          AppLogger.error('Start shelf -> GET DATA error: $e');
          _onShelfSendResult(SyncResult.error(message: '$e'));
          return Response.internalServerError(body: e.toString());
        }
      });

      router.post('/push-data', (Request request) async {
        try {
          final body = jsonDecode(await request.readAsString());

          final decrypted = _dataChipher.decrypt(body['data'], body['iv']);
          final decodedJson =
              jsonDecode(utf8.decode(decrypted)) as Map<String, dynamic>;

          final (remotePwds, remoteCards) = _decodeJsonItems(decodedJson);

          await _pRepo.updateFromSync(remotePwds);
          await _cRepo.updateFromSync(remoteCards);

          _onShelfSendResult(
            const SyncResult.done(message: 'Synchronization success'),
          );

          return Response.ok(jsonEncode({'status': 'success'}));
        } catch (e) {
          AppLogger.error('Start shelf -> PUSH DATA error: $e');
          _onShelfSendResult(SyncResult.error(message: '$e'));
          return Response.internalServerError(body: e.toString());
        }
      });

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
        'Sync server running on ${_activeServer!.address.address}:${_activeServer!.port}',
      );
    } catch (e) {
      AppLogger.error('Start shelf error: $e');
      _activeServer = null;
      _onShelfSendResult(SyncResult.error(message: '$e'));
    }
  }

  Future<SyncResult> initSyncWith(String ip) async {
    final baseUrl = 'http://$ip:$port';

    try {
      final handshake = await http.post(
        Uri.parse('$baseUrl/handshake'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'publicKey': _dataChipher.publicKey}),
      );

      if (handshake.statusCode != HttpStatus.ok) {
        return SyncResult.error(message: handshake.body);
      }

      final handshakeBody = jsonDecode(handshake.body);

      final decisionName = handshakeBody['decision'] as String;
      final decision = SyncDecision.values.byName(decisionName);
      if (decision == SyncDecision.cancel) {
        return const SyncResult.cancelled(message: 'User decision is cancel');
      }

      _dataChipher.remotePublicKey = handshakeBody['publicKey'];

      final dataResponse = await http.get(Uri.parse('$baseUrl/data'));
      if (dataResponse.statusCode != HttpStatus.ok) {
        return const SyncResult.error(message: 'Data fetch error');
      }
      final body = jsonDecode(dataResponse.body);

      final decrypted = _dataChipher.decrypt(body['data'], body['iv']);
      final decodedJson =
          jsonDecode(utf8.decode(decrypted)) as Map<String, dynamic>;

      if (decision == SyncDecision.fullSync) {
        final localPasswords = _pRepo.all;
        final localCards = _cRepo.all;

        final payload = {
          'passwords': localPasswords.map((p) => p.toJson()).toList(),
          'cards': localCards.map((c) => c.toJson()).toList(),
        };

        final encrypted = _dataChipher.encrypt(
          Uint8List.fromList(utf8.encode(jsonEncode(payload))),
        );

        await http.post(
          Uri.parse('$baseUrl/push-data'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'data': encrypted['data'], 'iv': encrypted['iv']}),
        );

        await _mergeLocalWithRemote(decodedJson);
        return const SyncResult.done(message: 'Full sync success');
      } else {
        await _mergeLocalWithRemote(decodedJson);
        return const SyncResult.done(message: 'Sync success');
      }
    } catch (e) {
      final error = 'Init sync with device error: $e';
      AppLogger.error(error);
      return SyncResult.error(message: error);
    }
  }

  (List<PasswordItem>, List<BankCard>) _decodeJsonItems(
    Map<String, dynamic> json,
  ) {
    final remotePasswords = (json['passwords'] as List)
        .map((p) => PasswordItem.fromJson(p))
        .toList();

    final remoteCards = (json['cards'] as List)
        .map((c) => BankCard.fromJson(c))
        .toList();

    return (remotePasswords, remoteCards);
  }

  Future<void> _mergeLocalWithRemote(Map<String, dynamic> json) async {
    final (remotePasswords, remoteCards) = _decodeJsonItems(json);

    await _syncWithData(remotePasswords, remoteCards);
  }

  Future<void> _syncWithData(
    List<PasswordItem> remotePasswords,
    List<BankCard> remoteCards,
  ) async {
    await _pRepo.updateFromSync(remotePasswords);
    await _cRepo.updateFromSync(remoteCards);
  }
}
