import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/app/providers/recovery_providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/repositories/vault_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/reset_master_password.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final class EmergencyRecoveryState {
  const EmergencyRecoveryState({
    required this.shares,
    required this.config,
    required this.step,
    required this.isSubmitting,
    this.errorKey,
    this.passwordError,
    this.isPasswordTouched = false,
    this.newMnemonic,
  });

  final List<Sensitive<String>> shares;
  final AsyncValue<EmergencyAccessConfig?> config;
  final int step;
  final bool isSubmitting;
  final String? errorKey;
  final String? passwordError;
  final bool isPasswordTouched;
  final Sensitive<String>? newMnemonic;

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
    int? step,
    bool? isSubmitting,
    String? errorKey,
    String? passwordError,
    bool? isPasswordTouched,
    Sensitive<String>? newMnemonic,
    bool clearError = false,
    bool clearPasswordError = false,
    bool clearNewMnemonic = false,
  }) => EmergencyRecoveryState(
    shares: shares ?? this.shares,
    config: config ?? this.config,
    step: step ?? this.step,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    passwordError: clearPasswordError
        ? null
        : (passwordError ?? this.passwordError),
    isPasswordTouched: isPasswordTouched ?? this.isPasswordTouched,
    newMnemonic: clearNewMnemonic ? null : (newMnemonic ?? this.newMnemonic),
  );
}

final emergencyRecoveryControllerProvider =
    NotifierProvider.autoDispose<
      EmergencyRecoveryController,
      EmergencyRecoveryState
    >(EmergencyRecoveryController.new);

class EmergencyRecoveryController extends Notifier<EmergencyRecoveryState> {
  bool _disposed = false;
  VaultKey? _pendingNewKey;

  @override
  EmergencyRecoveryState build() {
    ref.onDispose(() {
      _disposed = true;
      _pendingNewKey?.zeroize();
      _pendingNewKey = null;
    });

    _loadConfig();

    return const EmergencyRecoveryState(
      shares: [],
      config: AsyncLoading(),
      step: 0,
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

  String? addShare(String raw) {
    if (_disposed) return null;

    final canonical = _normalizeShare(raw);
    if (canonical == null) return 'invalidShareFormat';
    if (state.shares.any((s) => s.value == canonical)) {
      return 'shareHasBeenLoaded';
    }

    state = state.copyWith(
      shares: [...state.shares, Sensitive(canonical)],
      clearError: true,
    );
    return null;
  }

  String? _normalizeShare(String raw) {
    final text = raw
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join(' ')
        .trim();
    if (text.isEmpty) return null;
    // Минимальная валидность: должен быть хотя бы один разделитель.
    if (!text.contains(':')) return null;
    return text;
  }

  void removeShare(int index) {
    if (_disposed) return;
    if (index < 0 || index >= state.shares.length) return;

    final next = [...state.shares]..removeAt(index);
    state = state.copyWith(shares: next);
  }

  void clearShares() {
    if (_disposed) return;
    state = state.copyWith(shares: const [], clearError: true);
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
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    VaultKey? recoveredKey;

    try {
      recoveredKey = await ref
          .read(restoreFromSharesProvider)
          .call(state.shares);

      final useCase = ResetMasterPassword(
        masterKey: ref.read(sessionMasterKeyProvider),
        vault: ref.read(vaultRepositoryProvider),
        recoveryCrypto: ref.read(recoveryCryptoProvider),
        cipher: ref.read(vaultCipherProvider),
        emergencyAccess: ref.read(emergencyAccessRepositoryProvider),
        biometrics: ref.read(biometricsRepositoryProvider),
      );

      final result = await useCase(
        oldKey: recoveredKey,
        newPassword: newPassword,
      );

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
    } catch (e) {
      AppLogger.error('emergency recovery failed (${e.runtimeType})');
      return 'resetPasswordFailed';
    } finally {
      recoveredKey?.zeroize();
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
        '(emergency_recovery_controller) confirmNewMnemonic: key=${key != null}, '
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
