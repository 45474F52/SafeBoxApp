import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/security/master_password_strength_service.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final class CreateMasterState {
  const CreateMasterState({
    required this.step,
    this.mnemonic,
    this.isSubmitting = false,
    this.errorKey,
  });

  /// 0 = ввод пароля, 1 = показ мнемоники
  final int step;
  final Sensitive<String>? mnemonic;
  final bool isSubmitting;
  final String? errorKey;

  CreateMasterState copyWith({
    int? step,
    Sensitive<String>? mnemonic,
    bool? isSubmitting,
    String? errorKey,
    bool clearError = false,
  }) => CreateMasterState(
    step: step ?? this.step,
    mnemonic: mnemonic ?? this.mnemonic,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );
}

final createMasterControllerProvider =
    NotifierProvider.autoDispose<CreateMasterController, CreateMasterState>(
      CreateMasterController.new,
    );

class CreateMasterController extends Notifier<CreateMasterState> {
  bool _disposed = false;

  @override
  CreateMasterState build() {
    ref.onDispose(() {
      _disposed = true;
    });
    return const CreateMasterState(step: 0);
  }

  String? validate(String next, String repeat) {
    if (next.isEmpty) return 'fieldRequired';
    if (next.length < 8) return 'passwordTooShort';
    if (next != repeat) return 'passwordsDoNotMatch';
    return null;
  }

  /// null = успех (переход на шаг 1), иначе l10n-ключ.
  Future<String?> create(String password) async {
    if (state.isSubmitting || _disposed) return null;
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final mnemonic = await ref
          .read(sessionMasterKeyProvider)
          .createMasterPassword(password);

      if (_disposed) return null;

      try {
        await ref
            .read(settingsControllerProvider.notifier)
            .setLastMasterPasswordChange(DateTime.now().toUtc());
      } catch (e) {
        AppLogger.error('master change date save failed (${e.runtimeType})');
      }

      try {
        final strength = await ref
            .read(masterPasswordStrengthServiceProvider)
            .check(password);
        await ref
            .read(settingsControllerProvider.notifier)
            .setMasterPasswordStrength(strength);
      } catch (e) {
        AppLogger.error('strength flag save failed (${e.runtimeType})');
      }

      state = state.copyWith(step: 1, mnemonic: mnemonic, isSubmitting: false);
      return null;
    } on AuthException catch (e) {
      if (!_disposed) state = state.copyWith(isSubmitting: false);
      return e.message;
    } catch (e) {
      AppLogger.error('create master failed (${e.runtimeType})');
      if (!_disposed) state = state.copyWith(isSubmitting: false);
      return 'createMasterFailed';
    }
  }

  /// Подтверждение мнемоники → разблокировка → /vault.
  /// null = успех, иначе l10n-ключ.
  Future<String?> confirmMnemonic(String password) async {
    if (state.isSubmitting || _disposed) return null;
    state = state.copyWith(isSubmitting: true, clearError: true);
    VaultKey? key;
    try {
      key = await ref
          .read(sessionMasterKeyProvider)
          .unlockWithPassword(password);
      if (_disposed) {
        key.zeroize();
        return null;
      }
      await ref.read(sessionControllerProvider.notifier).unlock(key);

      // Сессия открыта → settingsRepository доступен.
      await ref
          .read(settingsControllerProvider.notifier)
          .setBackupCompleted(true);

      return null;
    } catch (e) {
      key?.zeroize();
      AppLogger.error('unlock after create failed (${e.runtimeType})');
      if (!_disposed) state = state.copyWith(isSubmitting: false);
      return 'createMasterFailed';
    }
  }

  /// Пропустить показ мнемоники → сразу unlock.
  /// isBackupCompleted остаётся false.
  Future<String?> skipMnemonic(String password) async {
    if (state.isSubmitting || _disposed) return null;
    state = state.copyWith(isSubmitting: true, clearError: true);
    VaultKey? key;
    try {
      key = await ref
          .read(sessionMasterKeyProvider)
          .unlockWithPassword(password);
      if (_disposed) {
        key.zeroize();
        return null;
      }
      await ref.read(sessionControllerProvider.notifier).unlock(key);
      return null;
    } catch (e) {
      key?.zeroize();
      AppLogger.error('skip mnemonic unlock failed (${e.runtimeType})');
      if (!_disposed) state = state.copyWith(isSubmitting: false);
      return 'createMasterFailed';
    }
  }
}
