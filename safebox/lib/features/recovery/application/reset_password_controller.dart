import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/recovery_providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/usecases/reset_master_password.dart';

final class ResetPasswordState {
  const ResetPasswordState({
    this.mnemonicError,
    this.passwordError,
    this.submitError,
    this.isSubmitting = false,
    this.isMnemonicTouched = false,
    this.isPasswordTouched = false,
  });
  final String? mnemonicError;
  final String? passwordError;
  final String? submitError;
  final bool isSubmitting;
  final bool isMnemonicTouched;
  final bool isPasswordTouched;

  ResetPasswordState copyWith({
    String? mnemonicError,
    String? passwordError,
    String? submitError,
    bool? isSubmitting,
    bool? isMnemonicTouched,
    bool? isPasswordTouched,
    bool clearMnemonicError = false,
    bool clearPasswordError = false,
    bool clearSubmitError = false,
  }) => ResetPasswordState(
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

  @override
  ResetPasswordState build() {
    ref.onDispose(() {
      _disposed = true;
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

  /// null = успех, иначе l10n-ключ.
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
    VaultKey? recoveredKey;
    try {
      recoveredKey = await ref
          .read(restoreFromMnemonicProvider)
          .call(Sensitive(mnemonic.trim()));

      final useCase = ResetMasterPassword(
        masterKey: ref.read(sessionMasterKeyProvider),
        emergencyAccess: ref.read(emergencyAccessRepositoryProvider),
      );

      final result = await useCase(
        verifiedKey: recoveredKey,
        newPassword: newPassword,
      );

      switch (result.status) {
        case ResetMasterPasswordStatus.success:
          return null;
        case ResetMasterPasswordStatus.failed:
          return 'resetPasswordFailed';
      }
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'resetPasswordFailed';
    } finally {
      recoveredKey?.zeroize();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }
}
