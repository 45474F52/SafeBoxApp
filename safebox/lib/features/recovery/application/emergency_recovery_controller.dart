import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/recovery_providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/usecases/reset_master_password.dart';

final class EmergencyRecoveryState {
  const EmergencyRecoveryState({
    required this.shares,
    required this.config,
    required this.isSubmitting,
    this.errorKey,
    this.passwordError,
    this.isPasswordTouched = false,
  });
  final List<Sensitive<String>> shares;
  final AsyncValue<EmergencyAccessConfig?> config;
  final bool isSubmitting;
  final String? errorKey;
  final String? passwordError;
  final bool isPasswordTouched;

  int get threshold => config.value?.threshold ?? 0;
  bool get canSubmit =>
      !isSubmitting &&
      threshold > 0 &&
      shares.length >= threshold &&
      isPasswordTouched &&
      passwordError == null;

  EmergencyRecoveryState copyWith({
    List<Sensitive<String>>? shares,
    AsyncValue<EmergencyAccessConfig?>? config,
    bool? isSubmitting,
    String? errorKey,
    String? passwordError,
    bool? isPasswordTouched,
    bool clearError = false,
    bool clearPasswordError = false,
  }) => EmergencyRecoveryState(
    shares: shares ?? this.shares,
    config: config ?? this.config,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    passwordError: clearPasswordError
        ? null
        : (passwordError ?? this.passwordError),
    isPasswordTouched: isPasswordTouched ?? this.isPasswordTouched,
  );
}

final emergencyRecoveryControllerProvider =
    NotifierProvider.autoDispose<
      EmergencyRecoveryController,
      EmergencyRecoveryState
    >(EmergencyRecoveryController.new);

class EmergencyRecoveryController extends Notifier<EmergencyRecoveryState> {
  bool _disposed = false;

  @override
  EmergencyRecoveryState build() {
    ref.onDispose(() {
      _disposed = true;
    });
    _loadConfig();
    return const EmergencyRecoveryState(
      shares: [],
      config: AsyncLoading(),
      isSubmitting: false,
    );
  }

  Future<void> _loadConfig() async {
    try {
      final config = await ref
          .read(emergencyAccessRepositoryProvider)
          .getConfig();
      if (_disposed) return;
      state = state.copyWith(config: AsyncData(config));
    } catch (e, st) {
      if (_disposed) return;
      state = state.copyWith(config: AsyncError(e, st));
    }
  }

  void addShare(String value) {
    if (_disposed) return;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    if (state.shares.any((s) => s.value == trimmed)) return;
    state = state.copyWith(
      shares: [...state.shares, Sensitive(trimmed)],
      clearError: true,
    );
  }

  void removeShare(int index) {
    if (_disposed) return;
    if (index < 0 || index >= state.shares.length) return;
    final next = [...state.shares]..removeAt(index);
    state = state.copyWith(shares: next);
  }

  String? validatePasswords(String next, String repeat) {
    if (next.isEmpty) return 'fieldRequired';
    if (next.length < 8) return 'passwordTooShort';
    if (next != repeat) return 'passwordsDoNotMatch';
    return null;
  }

  void onPasswordChanged(String next, String repeat) {
    if (_disposed) return;
    final error = validatePasswords(next, repeat);
    state = state.copyWith(
      passwordError: error,
      clearPasswordError: error == null,
      isPasswordTouched: true,
    );
  }

  Future<String?> submit({
    required String newPassword,
    required String repeatPassword,
  }) async {
    if (_disposed || state.isSubmitting) return null;
    if (!state.canSubmit) return 'recoveryNotEnoughShares';

    final pwError = validatePasswords(newPassword, repeatPassword);
    if (pwError != null) {
      state = state.copyWith(passwordError: pwError);
      return pwError;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);
    VaultKey? recoveredKey;
    try {
      recoveredKey = await ref
          .read(restoreFromSharesProvider)
          .call(state.shares);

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
