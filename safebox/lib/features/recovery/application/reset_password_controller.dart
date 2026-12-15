import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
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

final class ResetPasswordState {
  const ResetPasswordState({
    required this.step,
    required this.isSubmitting,
    this.mnemonicError,
    this.passwordError,
    this.submitError,
    this.isMnemonicTouched = false,
    this.isPasswordTouched = false,
    this.newMnemonic,
    this.legacyDecisionRequired = false,
    this.newShares = const [],
  });

  final int step;
  final bool isSubmitting;
  final String? mnemonicError;
  final String? passwordError;
  final String? submitError;
  final bool isMnemonicTouched;
  final bool isPasswordTouched;
  final Sensitive<String>? newMnemonic;

  final bool legacyDecisionRequired;

  final List<Sensitive<String>> newShares;

  bool get canSubmit =>
      !isSubmitting &&
      isMnemonicTouched &&
      isPasswordTouched &&
      mnemonicError == null &&
      passwordError == null;

  ResetPasswordState copyWith({
    int? step,
    bool? isSubmitting,
    String? mnemonicError,
    String? passwordError,
    String? submitError,
    bool? isMnemonicTouched,
    bool? isPasswordTouched,
    Sensitive<String>? newMnemonic,
    bool? legacyDecisionRequired,
    List<Sensitive<String>>? newShares,
    bool clearMnemonicError = false,
    bool clearPasswordError = false,
    bool clearSubmitError = false,
    bool clearNewMnemonic = false,
  }) => ResetPasswordState(
    step: step ?? this.step,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    mnemonicError: clearMnemonicError
        ? null
        : (mnemonicError ?? this.mnemonicError),
    passwordError: clearPasswordError
        ? null
        : (passwordError ?? this.passwordError),
    submitError: clearSubmitError ? null : (submitError ?? this.submitError),
    isMnemonicTouched: isMnemonicTouched ?? this.isMnemonicTouched,
    isPasswordTouched: isPasswordTouched ?? this.isPasswordTouched,
    newMnemonic: clearNewMnemonic ? null : (newMnemonic ?? this.newMnemonic),
    legacyDecisionRequired:
        legacyDecisionRequired ?? this.legacyDecisionRequired,
    newShares: newShares ?? this.newShares,
  );
}

final resetPasswordControllerProvider =
    NotifierProvider.autoDispose<ResetPasswordController, ResetPasswordState>(
      ResetPasswordController.new,
    );

class ResetPasswordController extends Notifier<ResetPasswordState> {
  static const _validWordCounts = {12, 15, 18, 21, 24};

  bool _disposed = false;
  VaultKey? _pendingNewKey;

  @override
  ResetPasswordState build() {
    ref.onDispose(() {
      _disposed = true;
      _pendingNewKey?.zeroize();
      _pendingNewKey = null;
    });

    return const ResetPasswordState(step: 0, isSubmitting: false);
  }

  void onMnemonicChanged(String next) {
    if (_disposed) return;

    final error = _validateMnemonic(next);
    state = state.copyWith(
      mnemonicError: error,
      clearMnemonicError: error == null,
      isMnemonicTouched: true,
      clearSubmitError: true,
    );
  }

  String? _validateMnemonic(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return 'fieldRequired';

    final words = text.split(RegExp(r'\s+'));
    if (!_validWordCounts.contains(words.length)) {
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

  void onPasswordChanged(String next, String repeat) {
    if (_disposed) return;

    final error = validatePasswords(next, repeat);
    state = state.copyWith(
      passwordError: error,
      clearPasswordError: error == null,
      isPasswordTouched: true,
      clearSubmitError: true,
    );
  }

  Future<String?> submit({
    required String mnemonic,
    required String newPassword,
  }) async {
    if (_disposed || state.isSubmitting) return null;

    final mError = _validateMnemonic(mnemonic);
    if (mError != null) {
      state = state.copyWith(mnemonicError: mError, isMnemonicTouched: true);
      return mError;
    }

    final pError = state.passwordError;
    if (pError != null) return pError;
    if (!state.canSubmit) return 'resetPasswordFailed';

    state = state.copyWith(isSubmitting: true, clearSubmitError: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    VaultKey? oldKey;

    try {
      // P0 №4: fail fast до деривации ключа (Argon2).
      if (!await ref
          .read(emergencyAccessRepositoryProvider)
          .isEmergencyModeActive()) {
        return _fail('emergencyNotActive');
      }

      final crypto = ref.read(recoveryCryptoProvider);
      if (!await crypto.validateMnemonic(Sensitive(mnemonic.trim()))) {
        return _fail('recoveryInvalidMnemonic');
      }

      oldKey = await crypto.deriveKeyFromMnemonic(Sensitive(mnemonic.trim()));

      final useCase = ResetMasterPassword(
        masterKey: ref.read(sessionMasterKeyProvider),
        vault: ref.read(vaultRepositoryProvider),
        recoveryCrypto: crypto,
        cipher: ref.read(vaultCipherProvider),
        emergencyAccess: ref.read(emergencyAccessRepositoryProvider),
        biometrics: ref.read(biometricsRepositoryProvider),
      );

      final result = await useCase(
        oldKey: oldKey,
        newPassword: newPassword,
        mode: ResetPasswordMode.emergencyRecovery,
      );

      switch (result.status) {
        case ResetMasterPasswordStatus.success:
          _pendingNewKey = result.newKey;
          if (!_disposed) {
            state = state.copyWith(
              step: 1,
              newMnemonic: result.newMnemonic,
              legacyDecisionRequired: result.legacyDecisionRequired,
              clearSubmitError: true,
            );
          }
          return null;
        case ResetMasterPasswordStatus.failed:
          return _fail('resetPasswordFailed');
      }
    } on AuthException catch (e) {
      return _fail(
        e.message == 'emergency_not_active' ? 'emergencyNotActive' : e.message,
      );
    } catch (e) {
      AppLogger.error('mnemonic reset failed (${e.runtimeType})');
      return _fail('resetPasswordFailed');
    } finally {
      oldKey?.zeroize();
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }

  String _fail(String key) {
    if (!_disposed) {
      state = state.copyWith(submitError: key);
    }
    return key;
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

      if (!ok) {
        _finalizeKey();
        return 'resetPasswordCritical';
      }

      if (!state.legacyDecisionRequired) {
        _finalizeKey();
      }
      return null;
    } catch (e) {
      AppLogger.error('mnemonic reset confirm failed (${e.runtimeType})');
      try {
        await ref.read(sessionControllerProvider.notifier).lock();
      } catch (_) {}
      _finalizeKey();
      return 'resetPasswordCritical';
    } finally {
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }

  void _finalizeKey() {
    _pendingNewKey?.zeroize();
    _pendingNewKey = null;
  }

  Future<String?> regenerateLegacyKit() async {
    final key = _pendingNewKey;
    if (_disposed || state.isSubmitting) return 'kitRegenerationFailed';
    if (key == null) return 'kitRegenerationFailed';

    state = state.copyWith(isSubmitting: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final repo = ref.read(emergencyAccessRepositoryProvider);
      final EmergencyAccessConfig? config = await repo.getConfig();
      if (config == null || !config.isEnabled) return 'kitRegenerationFailed';

      final shares = await ref
          .read(recoveryCryptoProvider)
          .splitKey(
            key,
            total: config.totalShares,
            threshold: config.threshold,
          );

      await repo.updateLastActivity();

      _finalizeKey();
      if (!_disposed) {
        state = state.copyWith(
          newShares: shares,
          legacyDecisionRequired: false,
          step: 2,
        );
      }
      return null;
    } catch (e) {
      AppLogger.error('legacy kit regeneration failed (${e.runtimeType})');
      return 'kitRegenerationFailed';
    } finally {
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }

  Future<String?> disableLegacyKit() async {
    if (_disposed || state.isSubmitting) return 'kitDisableFailed';

    state = state.copyWith(isSubmitting: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      await ref.read(emergencyAccessRepositoryProvider).disable();
      _finalizeKey();
      if (!_disposed) {
        state = state.copyWith(legacyDecisionRequired: false);
      }
      return 'legacyDisabledNoRecovery';
    } catch (e) {
      AppLogger.error('legacy kit disable failed (${e.runtimeType})');
      return 'kitDisableFailed';
    } finally {
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }
}
