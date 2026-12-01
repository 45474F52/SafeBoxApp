// import 'dart:async';
// import 'dart:convert';
// import 'dart:typed_data';

// import 'package:safebox/core/crypto/aes_gcm_cipher.dart';
// import 'package:safebox/core/crypto/sync_sas.dart';
// import 'package:safebox/core/crypto/sync_secure_channel.dart';
// import 'package:safebox/data/sync/pairing/device_info_service.dart';
// import 'package:safebox/data/sync/pairing/sync_authorization_service.dart';
// import 'package:safebox/data/sync/pairing/sync_session.dart';
// import 'package:safebox/data/sync/protocol/sync_error_type.dart';
// import 'package:safebox/data/sync/protocol/sync_protocol.dart';
// import 'package:safebox/data/sync/transport/http_sync_client.dart';
// import 'package:safebox/data/sync/transport/http_sync_server.dart';
// import 'package:safebox/domain/entities/device.dart';
// import 'package:safebox/domain/entities/sync_exceptions.dart';

// import 'package:safebox/domain/entities/bank_card.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/domain/entities/sync_result.dart';
// import 'package:safebox/core/logging/app_logger.dart';
// import 'package:safebox/data/repositories/bank_card_repository.dart';
// import 'package:safebox/data/repositories/password_repository.dart';
// import 'package:safebox/domain/entities/sync_decision.dart';

// final class Synchronizer {
//   Synchronizer({
//     required PasswordsRepositoryImpl passwordsRepository,
//     required BankCardsRepositoryImpl bankCardsRepository,
//     required Future<SyncDecision> Function({
//       Device? remoteDevice,
//       required String sasCode,
//     })
//     showSyncNotification,
//     required void Function(SyncResult result) onSyncResult,
//     required Future<bool> Function({
//       required String ip,
//       required String sasCode,
//     })
//     requestInitiatorConfirmation,
//   }) : _passwordsRepository = passwordsRepository,
//        _bankCardsRepository = bankCardsRepository,
//        _showSyncNotification = showSyncNotification,
//        _onSyncResult = onSyncResult,
//        _requestInitiatorConfirmation = requestInitiatorConfirmation {
//     _sessionStore = SyncSessionStore();
//     _authorizationService = SyncAuthorizationService(
//       sessions: _sessionStore,
//       showSyncNotification: ({remoteDevice, required sasCode}) =>
//           _showSyncNotification(remoteDevice: remoteDevice, sasCode: sasCode),
//     );
//     _httpServer = HttpSyncServer(
//       onHandshake: _handleHandshake,
//       onGetData: _handleGetData,
//       onPushData: _handlePushData,
//       sessionStore: _sessionStore,
//     );
//     _httpClient = const HttpSyncClient();
//   }

//   final PasswordsRepositoryImpl _passwordsRepository;
//   final BankCardsRepositoryImpl _bankCardsRepository;
//   final Future<SyncDecision> Function({
//     Device? remoteDevice,
//     required String sasCode,
//   })
//   _showSyncNotification;
//   final Future<bool> Function({required String ip, required String sasCode})
//   _requestInitiatorConfirmation;
//   final void Function(SyncResult result) _onSyncResult;

//   late final SyncSessionStore _sessionStore;
//   late final SyncAuthorizationService _authorizationService;
//   late final HttpSyncServer _httpServer;
//   late final HttpSyncClient _httpClient;

//   // ============================================================
//   // Server handlers
//   // ============================================================

//   Future<HandshakeOutcome> _handleHandshake(HandshakeRequest request) async {
//     final channel = SyncSecureChannel.create();

//     try {
//       channel.establish(request.publicKey);
//     } catch (e) {
//       AppLogger.error('Failed to establish secure channel: $e');

//       return const HandshakeBadPayload(
//         SyncErrorResponse(errorType: SyncErrorType.invalidKey),
//       );
//     }

//     final authResult = await _authorizationService.authorizeIncoming(
//       request,
//       channel,
//     );

//     if (authResult.uiResult != null) {
//       _onSyncResult(authResult.uiResult!);
//     }

//     final error = authResult.error;

//     if (error != null) {
//       if (error.errorType == SyncErrorType.cooldown) {
//         return HandshakeCooldown(error);
//       }

//       return HandshakeBadPayload(error);
//     }

//     if (!authResult.isApproved) {
//       return const HandshakeRejected(
//         HandshakeResponse(decision: SyncDecision.cancel),
//       );
//     }

//     final session = authResult.session!;

//     return HandshakeApproved(
//       HandshakeResponse(
//         publicKey: channel.localPublicKeyBase64,
//         sessionToken: session.token,
//         decision: session.decision,
//       ),
//     );
//   }

//   Future<EncryptedPayload> _handleGetData(SyncSession session) async {
//     final syncData = _buildLocalSyncData();

//     final sealed = session.secureChannel.seal(
//       Uint8List.fromList(utf8.encode(jsonEncode(syncData.toJson()))),
//       associatedData: SyncSecureChannel.buildAad(
//         sessionToken: session.token,
//         route: SyncRoutes.data,
//       ),
//     );

//     return EncryptedPayload(data: sealed.cipherTextBase64, iv: sealed.ivBase64);
//   }

//   Future<void> _handlePushData(
//     SyncSession session,
//     EncryptedPayload payload,
//   ) async {
//     if (session.decision == SyncDecision.sendOnly) {
//       throw StateError('Push data is not allowed by session decision');
//     }

//     final plaintext = session.secureChannel.open(
//       SealedPayload.fromBase64(iv: payload.iv, cipherText: payload.data),
//       associatedData: SyncSecureChannel.buildAad(
//         sessionToken: session.token,
//         route: SyncRoutes.pushData,
//       ),
//     );

//     final syncData = SyncDataJson.fromJson(
//       jsonDecode(utf8.decode(plaintext)) as Map<String, dynamic>,
//     );

//     await _applyRemoteData(syncData);

//     _onSyncResult(const SyncResult.done(message: 'Synchronization success'));
//   }

//   // ============================================================
//   // Outgoing sync
//   // ============================================================

//   Future<SyncResult> initSyncWith(String ip) async {
//     final channel = SyncSecureChannel.create();

//     try {
//       final handshakeResponse = await _httpClient.handshake(
//         ip,
//         HandshakeRequest(
//           publicKey: channel.localPublicKeyBase64,
//           device: await DeviceInfoService.getCurrentDeviceRecord(),
//         ),
//       );

//       if (handshakeResponse.decision == SyncDecision.cancel) {
//         return const SyncResult.cancelled(message: 'User decision is cancel');
//       }

//       if (!handshakeResponse.isApproved) {
//         return const SyncResult.error(
//           message: 'Sync was not approved by remote device',
//         );
//       }

//       channel.establish(handshakeResponse.publicKey!);

//       final sessionToken = handshakeResponse.sessionToken!;

//       // Вычисляем SAS на нашей стороне (он совпадёт с SAS принимающей
//       // стороны, потому что оба используют отсортированную пару ключей).
//       final sas = SyncSas.compute(
//         localPublicKeyBase64: channel.localPublicKeyBase64,
//         remotePublicKeyBase64: handshakeResponse.publicKey!,
//       );

//       // Подтверждение на инициаторе: пользователь видит устройство + SAS.
//       final initiatorConfirmed = await _requestInitiatorConfirmation(
//         ip: ip,
//         sasCode: sas,
//       );

//       if (!initiatorConfirmed) {
//         return const SyncResult.cancelled(
//           message: 'User cancelled sync on initiator side',
//         );
//       }

//       final encryptedPayload = await _httpClient.fetchData(
//         ip,
//         sessionToken: sessionToken,
//       );

//       final plainText = channel.open(
//         SealedPayload.fromBase64(
//           iv: encryptedPayload.iv,
//           cipherText: encryptedPayload.data,
//         ),
//         associatedData: SyncSecureChannel.buildAad(
//           sessionToken: sessionToken,
//           route: SyncRoutes.data,
//         ),
//       );

//       final syncData = SyncDataJson.fromJson(
//         jsonDecode(utf8.decode(plainText)),
//       );

//       if (handshakeResponse.decision == SyncDecision.fullSync) {
//         await _pushLocalData(ip, sessionToken, channel);
//         await _applyRemoteData(syncData);

//         return const SyncResult.done(message: 'Full sync success');
//       }

//       await _applyRemoteData(syncData);

//       return const SyncResult.done(message: 'Sync success');
//     } on SyncCooldownException catch (e) {
//       final error = e.retryAfterSeconds > 0
//           ? 'Remote device cooldown. Retry after ${e.retryAfterSeconds} s'
//           : 'Remote device cooldown active';

//       AppLogger.error(error);
//       return SyncResult.error(message: error);
//     } on SyncProtocolException catch (e) {
//       final error = 'Sync protocol error: ${e.errorType.name}';

//       AppLogger.error(error);
//       return SyncResult.error(message: error);
//     } on SyncSessionException catch (e) {
//       final error = 'Sync session error: ${e.message}';

//       AppLogger.error(error);
//       return SyncResult.error(message: error);
//     } on SyncHttpException catch (e) {
//       final error = 'Sync HTTP error: ${e.statusCode} ${e.body}';

//       AppLogger.error(error);
//       return SyncResult.error(message: error);
//     } catch (e) {
//       final error = 'Init sync with device error: $e';

//       AppLogger.error(error);
//       return SyncResult.error(message: error);
//     }
//   }

//   // ============================================================
//   // Helpers
//   // ============================================================

//   SyncDataJson _buildLocalSyncData() {
//     return SyncDataJson(
//       passwords: _passwordsRepository.all.map((p) => p.toJson()).toList(),
//       cards: _bankCardsRepository.all.map((c) => c.toJson()).toList(),
//     );
//   }

//   Future<void> _applyRemoteData(SyncDataJson syncData) async {
//     await _passwordsRepository.updateFromSync(
//       syncData.passwords.map((p) => PasswordItem.fromJson(p)).toList(),
//     );

//     await _bankCardsRepository.updateFromSync(
//       syncData.cards.map((c) => BankCard.fromJson(c)).toList(),
//     );
//   }

//   Future<void> _pushLocalData(
//     String ip,
//     String sessionToken,
//     SyncSecureChannel channel,
//   ) async {
//     final sealed = channel.seal(
//       Uint8List.fromList(
//         utf8.encode(jsonEncode(_buildLocalSyncData().toJson())),
//       ),
//       associatedData: SyncSecureChannel.buildAad(
//         sessionToken: sessionToken,
//         route: SyncRoutes.pushData,
//       ),
//     );

//     await _httpClient.pushData(
//       ip,
//       EncryptedPayload(data: sealed.cipherTextBase64, iv: sealed.ivBase64),
//       sessionToken: sessionToken,
//     );
//   }

//   // ============================================================
//   // Lifecycle
//   // ============================================================

//   Future<void> start() async {
//     await _httpServer.start();
//   }

//   Future<void> dispose() async {
//     await _httpServer.stop();
//     _sessionStore.clear();
//   }
// }
