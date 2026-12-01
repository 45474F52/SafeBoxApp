// import 'package:encrypt/encrypt.dart';
// import 'package:flutter/material.dart' hide Key;
// import 'package:safebox/core/di/injection.dart';
// import 'package:safebox/core/logging/app_logger.dart';
// import 'package:safebox/domain/entities/device.dart';
// import 'package:safebox/domain/entities/bank_card.dart';
// import 'package:safebox/domain/entities/password_item.dart';
// import 'package:safebox/domain/entities/sync_result.dart';
// import 'package:safebox/domain/entities/sync_decision.dart';
// import 'package:safebox/data/sync/pairing/device_info_service.dart';
// import 'package:safebox/core/utils/app_files_helper.dart';
// import 'package:safebox/data/sync/engine/synchronizer.dart';
// import 'package:safebox/data/history/version_history_service.dart';
// import 'package:safebox/domain/repositories/passwords_repository.dart';

// final class SessionManager extends ChangeNotifier {
//   PasswordsRepositoryImpl? _passwordsRepository;
//   BankCardsRepositoryImpl? _bankCardsRepository;
//   Synchronizer? _synchronizer;

//   PasswordsRepositoryImpl get passwordsRepository => _passwordsRepository!;
//   BankCardsRepositoryImpl get bankCardsRepository => _bankCardsRepository!;
//   Synchronizer get synchronizer => _synchronizer!;

//   bool get hasSynchronizer => _synchronizer != null;

//   final sessionActive = ValueNotifier(false);
//   final windowIsHidden = ValueNotifier(false);

//   void startSession() => sessionActive.value = true;
//   void stopSession() => sessionActive.value = false;

//   void toggleWindowState() => windowIsHidden.value = !windowIsHidden.value;

//   Future<void> logout() async {
//     // 1. Останавливаем sync-сервер и уничтожаем сессионные каналы.
//     await _synchronizer?.dispose();
//     _synchronizer = null;

//     // 2. Роняем ссылки на plaintext-данные.
//     _passwordsRepository = null;
//     _bankCardsRepository = null;

//     stopSession();
//     notifyListeners();
//   }

//   Future<void> startSessionWithDataOnly(Key encryptedKey) async {
//     final device = await DeviceInfoService.getCurrentDeviceRecord();

//     final pHistory = VersionHistoryService<PasswordItem>(
//       (await AppFilesHelper.getVersionhistoryDir('Passwords')).path,
//       device.id,
//       encryptedKey,
//     );
//     await pHistory.init();

//     final cHistory = VersionHistoryService<BankCard>(
//       (await AppFilesHelper.getVersionhistoryDir('Cards')).path,
//       device.id,
//       encryptedKey,
//     );
//     await cHistory.init();

//     final pStorage = await PasswordsStorage.create(encryptedKey);
//     final cStorage = await BankCardsStorage.create(encryptedKey);

//     final passwordsRepo = PasswordsRepositoryImpl(storage: pStorage, history: pHistory);
//     final bankCardsRepo = BankCardsRepositoryImpl(storage: cStorage, history: cHistory);

//     _passwordsRepository = passwordsRepo;
//     _bankCardsRepository = bankCardsRepo;

//     if (getIt.isRegistered<PasswordsRepository>()) {
//       getIt.unregister<PasswordsRepository>();
//     }
//     getIt.registerSingleton<PasswordsRepository>(passwordsRepo);

//     if (getIt.isRegistered<BankCardsRepository>()) {
//       getIt.unregister<BankCardsRepository>();
//     }
//     getIt.registerSingleton<BankCardsRepository>(bankCardsRepo);

//     startSession();
//     notifyListeners();
//   }

//   Future<void> initSession(
//     Key encryptedKey,
//     Future<SyncDecision> Function({
//       Device? remoteDevice,
//       required String sasCode,
//     }) showSyncNotification,
//     void Function(SyncResult result) onShelfSendResult, {
//     required Future<bool> Function({
//       required String ip,
//       required String sasCode,
//     }) requestInitiatorConfirmation,
//   }) async {
//     // Повторный вход в сессию (re-enter) — сначала teardown старого sync.
//     await _synchronizer?.dispose();
//     _synchronizer = null;

//     final device = await DeviceInfoService.getCurrentDeviceRecord();

//     final pHistory = VersionHistoryService<PasswordItem>(
//       (await AppFilesHelper.getVersionhistoryDir('Passwords')).path,
//       device.id,
//       encryptedKey,
//     );
//     await pHistory.init();

//     final cHistory = VersionHistoryService<BankCard>(
//       (await AppFilesHelper.getVersionhistoryDir('Cards')).path,
//       device.id,
//       encryptedKey,
//     );
//     await cHistory.init();

//     final pStorage = await PasswordsStorage.create(encryptedKey);
//     final cStorage = await BankCardsStorage.create(encryptedKey);

//     final passwordsRepo = PasswordsRepositoryImpl(storage: pStorage, history: pHistory);
//     final bankCardsRepo = BankCardsRepositoryImpl(storage: cStorage, history: cHistory);

//     _passwordsRepository = passwordsRepo;
//     _bankCardsRepository = bankCardsRepo;

//     if (getIt.isRegistered<PasswordsRepository>()) {
//       getIt.unregister<PasswordsRepository>();
//     }
//     getIt.registerSingleton<PasswordsRepository>(passwordsRepo);

//     if (getIt.isRegistered<BankCardsRepository>()) {
//       getIt.unregister<BankCardsRepository>();
//     }
//     getIt.registerSingleton<BankCardsRepository>(bankCardsRepo);

//     final sync = Synchronizer(
//       passwordsRepository: _passwordsRepository!,
//       bankCardsRepository: _bankCardsRepository!,
//       showSyncNotification: showSyncNotification,
//       onSyncResult: onShelfSendResult,
//       requestInitiatorConfirmation: requestInitiatorConfirmation,
//     );

//     // Сервер стартует явно. Если порт занят (второй инстанс) —
//     // исходящая синхронизация работает, входящая нет; сессию не ломаем.
//     try {
//       await sync.start();
//     } catch (e) {
//       AppLogger.error('Sync server start failed: $e');
//     }

//     _synchronizer = sync;

//     try {
//       await _passwordsRepository!.init();
//       await _bankCardsRepository!.init();
//     } catch (e) {
//       // Vault не читается (повреждён/не тот ключ) — не оставляем
//       // «полу-сессию» с работающим сервером и ссылками на репозитории.
//       await sync.dispose();
//       _synchronizer = null;
//       _passwordsRepository = null;
//       _bankCardsRepository = null;
//       rethrow;
//     }

//     startSession();
//     notifyListeners();
//   }
// }
