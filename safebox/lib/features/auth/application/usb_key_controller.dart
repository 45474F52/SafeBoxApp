import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/android_usb_key_storage.dart';
import 'package:safebox/data/platform/desktop_usb_key_storage.dart';
import 'package:safebox/data/platform/usb_key_service.dart';
import 'package:safebox/data/platform/usb_key_storage.dart';
import 'package:safebox/domain/entities/usb_key_info.dart';

final usbKeyStorageProvider = Provider<UsbKeyStorage>((ref) {
  return Platform.isAndroid ? AndroidUsbKeyStorage() : DesktopUsbKeyStorage();
});

final usbKeyServiceProvider = Provider<UsbKeyService>((ref) {
  return UsbKeyService(
    cipher: ref.watch(vaultCipherProvider),
    masterKey: ref.watch(masterKeyServiceProvider),
    audit: ref.watch(auditLogRepositoryProvider),
    storage: ref.watch(usbKeyStorageProvider),
  );
});

final usbKeyScanProvider = FutureProvider.autoDispose<List<UsbKeyLocation>>((
  ref,
) async {
  if (!UsbKeyService.isSupported) return const [];
  final service = ref.watch(usbKeyServiceProvider);
  final drives = await service.findUsbDrives();
  final found = <UsbKeyLocation>[];
  for (final drive in drives) {
    try {
      final info = await service.readUsbKey(drive.path);
      if (info != null) found.add(UsbKeyLocation(drive: drive, info: info));
    } on AuthException {
      // Битый файл — не показываем как ключ.
    } catch (e) {
      AppLogger.warning('UsbKey: read failed (${e.runtimeType})');
    }
  }
  return found;
});

final class UsbLoginFailure {
  const UsbLoginFailure(
    this.messageKey, {
    this.retryAfter,
    this.remainingAttempts,
  });

  final String messageKey;
  final Duration? retryAfter;
  final int? remainingAttempts;
}

final usbLoginControllerProvider = NotifierProvider<UsbLoginController, bool>(
  UsbLoginController.new,
);

final class UsbLoginController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<UsbLoginFailure?> unlock({
    required String drivePath,
    required String pin,
  }) async {
    if (state) return const UsbLoginFailure('usbLoginFailed');
    state = true;
    try {
      final key = await ref
          .read(usbKeyServiceProvider)
          .decryptKey(drivePath: drivePath, pin: pin);
      await ref.read(sessionControllerProvider.notifier).unlock(key);
      return null;
    } on AuthException catch (e) {
      return UsbLoginFailure(
        e.retryAfter != null ? 'usbLoginLockedOut' : _messageKey(e.message),
        retryAfter: e.retryAfter,
        remainingAttempts: e.remainingAttempts,
      );
    } catch (e) {
      AppLogger.error('USB login failed (${e.runtimeType})');
      return const UsbLoginFailure('usbLoginFailed');
    } finally {
      state = false;
    }
  }

  String _messageKey(String code) => switch (code) {
    AuthErrorCode.usbKeyWrongPin => 'usbLoginWrongPin',
    AuthErrorCode.usbKeyMismatch => 'usbLoginMismatch',
    AuthErrorCode.usbKeyNotFound => 'usbLoginNotFound',
    AuthErrorCode.usbKeyInvalid => 'usbLoginInvalid',
    _ => 'usbLoginFailed',
  };
}
