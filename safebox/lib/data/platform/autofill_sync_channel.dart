import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/logging/app_logger.dart';

abstract interface class AutofillSyncChannel {
  Future<void> updateVaultKey(VaultKey key, {required String vaultDir});
  Future<void> clearVaultKey();
  Future<void> invalidateCache();
  Stream<AutofillSaveRequest> get saveRequests;
  Stream<void> get unlockRequests;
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

final autofillSyncProvider = Provider<AutofillSyncChannel>((ref) {
  if (!Platform.isAndroid) return _NoopAutofillSync();
  return MethodChannelAutofillSync();
});

final class MethodChannelAutofillSync implements AutofillSyncChannel {
  static const _channelName = 'safebox/autofill';
  final _channel = const MethodChannel(_channelName);
  final _saveController = StreamController<AutofillSaveRequest>.broadcast();
  final _unlockController = StreamController<void>.broadcast();

  MethodChannelAutofillSync() {
    _channel.setMethodCallHandler(_handleMethod);
  }

  @override
  Stream<AutofillSaveRequest> get saveRequests => _saveController.stream;

  @override
  Stream<void> get unlockRequests => _unlockController.stream;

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
    }
  }
}

final class _NoopAutofillSync implements AutofillSyncChannel {
  @override
  Future<void> updateVaultKey(VaultKey key, {required String vaultDir}) async {}

  @override
  Future<void> clearVaultKey() async {}

  @override
  Future<void> invalidateCache() async {}

  @override
  Stream<AutofillSaveRequest> get saveRequests => const Stream.empty();

  @override
  Stream<void> get unlockRequests => const Stream.empty();
}
