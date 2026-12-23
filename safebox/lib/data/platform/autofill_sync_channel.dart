import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/logging/app_logger.dart';

abstract interface class AutofillSyncChannel {
  Future<void> updateVaultKey(VaultKey key, {required String vaultDir});

  Future<void> clearVaultKey();

  Future<void> invalidateCache();

  /// Статусное уведомление: строки уже локализованы в Dart (ARB).
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    bool openApp = false,
    bool highPriority = false,
  });

  /// Pending lookup, сохранённый native, когда Dart был недоступен.
  Future<PendingAutofillLookup?> consumePendingLookup();

  Stream<AutofillSaveRequest> get saveRequests;

  Stream<void> get unlockRequests;

  Stream<CrossDeviceAutofillLookupRequest> get crossDeviceLookupRequests;
}

class AutofillSaveRequest {
  const AutofillSaveRequest({
    required this.webDomain,
    required this.username,
    required this.password,
  });

  final String webDomain;
  final String username;
  final String password;
}

/// Запрос фонового cross-device lookup от native AutofillService.
class CrossDeviceAutofillLookupRequest {
  const CrossDeviceAutofillLookupRequest({
    required this.url,
    required this.host,
    required this.requestId,
  });

  final String url;
  final String host;
  final String requestId;
}

class PendingAutofillLookup {
  const PendingAutofillLookup({required this.host, required this.requestId});

  final String host;
  final String requestId;
}

final class MethodChannelAutofillSync implements AutofillSyncChannel {
  static const _channelName = 'safebox/autofill';

  final _channel = const MethodChannel(_channelName);
  final _saveController = StreamController<AutofillSaveRequest>.broadcast();
  final _unlockController = StreamController<void>.broadcast();
  final _crossDeviceController =
      StreamController<CrossDeviceAutofillLookupRequest>.broadcast();

  MethodChannelAutofillSync() {
    _channel.setMethodCallHandler(_handleMethod);
  }

  @override
  Stream<AutofillSaveRequest> get saveRequests => _saveController.stream;

  @override
  Stream<void> get unlockRequests => _unlockController.stream;

  @override
  Stream<CrossDeviceAutofillLookupRequest> get crossDeviceLookupRequests =>
      _crossDeviceController.stream;

  @override
  Future<void> updateVaultKey(VaultKey key, {required String vaultDir}) async {
    try {
      await _channel.invokeMethod('updateVaultKey', {
        'vaultKey': base64Encode(key.bytes),
        'vaultDir': vaultDir,
      });
    } catch (e) {
      AppLogger.error(
        'Autofill sync: updateVaultKey failed (${e.runtimeType})',
      );
    }
  }

  @override
  Future<void> clearVaultKey() async {
    try {
      await _channel.invokeMethod('clearVaultKey');
    } catch (e) {
      AppLogger.error('Autofill sync: clearVaultKey failed (${e.runtimeType})');
    }
  }

  @override
  Future<void> invalidateCache() async {
    try {
      await _channel.invokeMethod('invalidateCache');
    } catch (e) {
      AppLogger.error(
        'Autofill sync: invalidateCache failed (${e.runtimeType})',
      );
    }
  }

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    bool openApp = false,
    bool highPriority = false,
  }) async {
    try {
      await _channel.invokeMethod('showAutofillNotification', {
        'id': id,
        'title': title,
        'body': body,
        'openApp': openApp,
        'highPriority': highPriority,
      });
    } catch (e) {
      AppLogger.warning(
        'Autofill sync: notification failed (${e.runtimeType})',
      );
    }
  }

  @override
  Future<PendingAutofillLookup?> consumePendingLookup() async {
    try {
      final answer = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'consumePendingCrossDeviceAutofillLookup',
      );
      if (answer == null || answer['found'] != true) return null;
      final host = answer['host'] as String? ?? '';
      if (host.isEmpty) return null;
      return PendingAutofillLookup(
        host: host,
        requestId: answer['requestId'] as String? ?? '',
      );
    } catch (e) {
      AppLogger.warning(
        'Autofill sync: pending lookup failed (${e.runtimeType})',
      );
      return null;
    }
  }

  /// Ответ обязан быть быстрым: реальная работа уходит в стрим.
  Future<dynamic> _handleMethod(MethodCall call) async {
    switch (call.method) {
      case 'requestSave':
        final args = call.arguments as Map;
        _saveController.add(
          AutofillSaveRequest(
            webDomain: args['webDomain'] as String? ?? '',
            username: args['username'] as String? ?? '',
            password: args['password'] as String? ?? '',
          ),
        );
      case 'requestUnlock':
        _unlockController.add(null);
      case 'startCrossDeviceAutofillLookup':
        final args = call.arguments as Map?;
        final host = args?['host'] as String? ?? '';
        final url = args?['url'] as String? ?? host;
        if (host.isEmpty || _crossDeviceController.isClosed) {
          return {'status': 'unavailable'};
        }
        _crossDeviceController.add(
          CrossDeviceAutofillLookupRequest(
            url: url,
            host: host,
            requestId: args?['requestId'] as String? ?? '',
          ),
        );
        return {'status': 'started'};
    }
    return null;
  }
}

final class NoopAutofillSync implements AutofillSyncChannel {
  @override
  Future<void> updateVaultKey(VaultKey key, {required String vaultDir}) async {}

  @override
  Future<void> clearVaultKey() async {}

  @override
  Future<void> invalidateCache() async {}

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    bool openApp = false,
    bool highPriority = false,
  }) async {}

  @override
  Future<PendingAutofillLookup?> consumePendingLookup() async => null;

  @override
  Stream<AutofillSaveRequest> get saveRequests => const Stream.empty();

  @override
  Stream<void> get unlockRequests => const Stream.empty();

  @override
  Stream<CrossDeviceAutofillLookupRequest> get crossDeviceLookupRequests =>
      const Stream.empty();
}
