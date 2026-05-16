import 'package:encrypt/encrypt.dart';
import 'package:flutter/foundation.dart' hide Key;
import 'package:safebox/models/database/bank_card.dart';
import 'package:safebox/models/database/password_item.dart';
import 'package:safebox/models/sync/sync_result.dart';
import 'package:safebox/services/sync/device_info_service.dart';
import 'package:safebox/services/helpers/app_files_helper.dart';
import 'package:safebox/services/storage/bank_cards_repository.dart';
import 'package:safebox/services/storage/bank_cards_storage.dart';
import 'package:safebox/services/storage/passwords_repository.dart';
import 'package:safebox/services/storage/passwords_storage.dart';
import 'package:safebox/services/sync/sync_decision.dart';
import 'package:safebox/services/sync/synchronizer.dart';
import 'package:safebox/services/version_history_service.dart';

final class SessionManager extends ChangeNotifier {
  PasswordsRepository? _passwordsRepository;
  BankCardsRepository? _bankCardsRepository;
  Synchronizer? _synchronizer;

  PasswordsRepository get passwordsRepository => _passwordsRepository!;
  BankCardsRepository get bankCardsRepository => _bankCardsRepository!;
  Synchronizer get synchronizer => _synchronizer!;

  final sessionActive = ValueNotifier(false);
  final windowIsHidden = ValueNotifier(false);

  void startSession() => sessionActive.value = true;
  void stopSession() => sessionActive.value = false;

  void toggleWindowState() => windowIsHidden.value = !windowIsHidden.value;

  void logout() {
    stopSession();
    _passwordsRepository = null;
    _bankCardsRepository = null;
    _synchronizer = null;
    notifyListeners();
  }

  Future<void> startSessionWithDataOnly(Key encryptedKey) async {
    final pStorage = await PasswordsStorage.create(encryptedKey);
    final cStorage = await BankCardsStorage.create(encryptedKey);

    final device = await DeviceInfoService.getCurrentDeviceRecord();

    final pHistory = VersionHistoryService<PasswordItem>(
      (await AppFilesHelper.getVersionhistoryDir('Passwords')).path,
      device.id,
    );

    final cHistory = VersionHistoryService<BankCard>(
      (await AppFilesHelper.getVersionhistoryDir('Cards')).path,
      device.id,
    );

    _passwordsRepository = PasswordsRepository(
      storage: pStorage,
      history: pHistory,
    );
    _bankCardsRepository = BankCardsRepository(
      storage: cStorage,
      history: cHistory,
    );

    startSession();

    notifyListeners();
  }

  Future<void> initSession(
    Key encryptedKey,
    Future<SyncDecision> Function() showSyncNotification,
    void Function(SyncResult result) onShelfSendResult,
  ) async {
    final pStorage = await PasswordsStorage.create(encryptedKey);
    final cStorage = await BankCardsStorage.create(encryptedKey);

    final device = await DeviceInfoService.getCurrentDeviceRecord();

    final pHistory = VersionHistoryService<PasswordItem>(
      (await AppFilesHelper.getVersionhistoryDir('Passwords')).path,
      device.id,
    );

    final cHistory = VersionHistoryService<BankCard>(
      (await AppFilesHelper.getVersionhistoryDir('Cards')).path,
      device.id,
    );

    _passwordsRepository = PasswordsRepository(
      storage: pStorage,
      history: pHistory,
    );
    _bankCardsRepository = BankCardsRepository(
      storage: cStorage,
      history: cHistory,
    );

    final sync = await Synchronizer.create(
      _passwordsRepository!,
      _bankCardsRepository!,
      showSyncNotification,
      onShelfSendResult,
    );
    _synchronizer = sync;

    await _passwordsRepository!.init();
    await _bankCardsRepository!.init();

    startSession();

    notifyListeners();
  }
}
