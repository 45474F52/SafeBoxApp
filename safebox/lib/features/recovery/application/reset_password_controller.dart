import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/app/providers/recovery_providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/reset_master_password.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final class ResetPasswordState {
  const ResetPasswordState({
    this.step = 0,
    this.mnemonicError,
    this.passwordError,
    this.submitError,
    this.isSubmitting = false,
    this.isMnemonicTouched = false,
    this.isPasswordTouched = false,
    this.newMnemonic,
  });

  final int step;
  final String? mnemonicError;
  final String? passwordError;
  final String? submitError;
  final bool isSubmitting;
  final bool isMnemonicTouched;
  final bool isPasswordTouched;
  final Sensitive<String>? newMnemonic;

  ResetPasswordState copyWith({
    int? step,
    String? mnemonicError,
    String? passwordError,
    String? submitError,
    bool? isSubmitting,
    bool? isMnemonicTouched,
    bool? isPasswordTouched,
    Sensitive<String>? newMnemonic,
    bool clearMnemonicError = false,
    bool clearPasswordError = false,
    bool clearSubmitError = false,
    bool clearNewMnemonic = false,
  }) => ResetPasswordState(
    step: step ?? this.step,
    mnemonicError: clearMnemonicError
        ? null
        : (mnemonicError ?? this.mnemonicError),
    passwordError: clearPasswordError
        ? null
        : (passwordError ?? this.passwordError),
    submitError: clearSubmitError ? null : (submitError ?? this.submitError),
    isSubmitting: isSubmitting ?? this.isSubmitting,
    isMnemonicTouched: isMnemonicTouched ?? this.isMnemonicTouched,
    isPasswordTouched: isPasswordTouched ?? this.isPasswordTouched,
    newMnemonic: clearNewMnemonic ? null : (newMnemonic ?? this.newMnemonic),
  );

  bool get canSubmit =>
      !isSubmitting &&
      isMnemonicTouched &&
      isPasswordTouched &&
      mnemonicError == null &&
      passwordError == null;
}

final resetPasswordControllerProvider =
    NotifierProvider.autoDispose<ResetPasswordController, ResetPasswordState>(
      ResetPasswordController.new,
    );

class ResetPasswordController extends Notifier<ResetPasswordState> {
  bool _disposed = false;
  VaultKey? _pendingNewKey;

  @override
  ResetPasswordState build() {
    ref.onDispose(() {
      _disposed = true;
      _pendingNewKey?.zeroize();
      _pendingNewKey = null;
    });
    return const ResetPasswordState();
  }

  String? validateMnemonic(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'fieldRequired';
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length != 12 && words.length != 24) {
      return 'recoveryInvalidMnemonic';
    }
    return null;
  }

  String? validatePasswords(String next, String repeat) {
    if (next.isEmpty) return 'fieldRequired';
    if (next.length < 8) return 'passwordTooShort';
    if (next != repeat) return 'passwordsDoNotMatch';
    return null;
  }

  void onMnemonicChanged(String value) {
    if (_disposed) return;
    final error = validateMnemonic(value);
    state = state.copyWith(
      mnemonicError: error,
      clearMnemonicError: error == null,
      clearSubmitError: true,
      isMnemonicTouched: true,
    );
  }

  void onPasswordChanged(String next, String repeat) {
    if (_disposed) return;
    final error = validatePasswords(next, repeat);
    state = state.copyWith(
      passwordError: error,
      clearPasswordError: error == null,
      clearSubmitError: true,
      isPasswordTouched: true,
    );
  }

  Future<String?> submit({
    required String mnemonic,
    required String newPassword,
  }) async {
    if (state.isSubmitting || _disposed) return null;

    final mnemonicErr = validateMnemonic(mnemonic);
    if (mnemonicErr != null) {
      state = state.copyWith(mnemonicError: mnemonicErr);
      return mnemonicErr;
    }

    final passwordErr = validatePasswords(newPassword, newPassword);
    if (passwordErr != null) {
      state = state.copyWith(passwordError: passwordErr);
      return passwordErr;
    }

    state = state.copyWith(isSubmitting: true, clearSubmitError: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    VaultKey? oldKey;

    try {
      oldKey = await ref
          .read(restoreFromMnemonicProvider)
          .call(Sensitive(mnemonic.trim()));

      final useCase = ResetMasterPassword(
        masterKey: ref.read(sessionMasterKeyProvider),
        vault: ref.read(vaultRepositoryProvider),
        recoveryCrypto: ref.read(recoveryCryptoProvider),
        cipher: ref.read(vaultCipherProvider),
        emergencyAccess: ref.read(emergencyAccessRepositoryProvider),
        biometrics: ref.read(biometricsRepositoryProvider),
      );

      final result = await useCase(oldKey: oldKey, newPassword: newPassword);

      switch (result.status) {
        case ResetMasterPasswordStatus.success:
          _pendingNewKey = result.newKey;
          if (!_disposed) {
            state = state.copyWith(step: 1, newMnemonic: result.newMnemonic);
          }
          return null;
        case ResetMasterPasswordStatus.failed:
          return 'resetPasswordFailed';
      }
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'resetPasswordFailed';
    } finally {
      oldKey?.zeroize();
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }

  Future<String?> confirmNewMnemonic() async {
    final key = _pendingNewKey;
    if (key == null || state.isSubmitting || _disposed) {
      AppLogger.warning(
        '(reset_password_controller) confirmNewMnemonic: key=${key != null}, '
        'submitting=${state.isSubmitting}, disposed=$_disposed',
      );
      return null;
    }

    state = state.copyWith(isSubmitting: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();

    try {
      await ref.read(sessionControllerProvider.notifier).unlock(key);

      final ok = await ref
          .read(settingsControllerProvider.notifier)
          .setBackupCompleted(true);

      await ref.read(sessionControllerProvider.notifier).lock();
      _pendingNewKey = null;

      return ok ? null : 'backupSaveFailed';
    } catch (_) {
      try {
        await ref.read(sessionControllerProvider.notifier).lock();
      } catch (_) {}
      _pendingNewKey = null;
      return 'backupSaveFailed';
    } finally {
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }
}
