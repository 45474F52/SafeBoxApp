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
    this.legacyDecisionRequired = false,
    this.newShares = const [],
  });

  final List<Sensitive<String>> shares;
  final AsyncValue<EmergencyAccessConfig?> config;

  /// 0 — ввод shares, 1 — новая мнемоника, 2 — новый kit (newShares).
  final int step;
  final bool isSubmitting;
  final String? errorKey;
  final String? passwordError;
  final bool isPasswordTouched;
  final Sensitive<String>? newMnemonic;

  /// Kit был настроен до reset: после confirmNewMnemonic нужен выбор
  /// regenerateLegacyKit() / disableLegacyKit().
  final bool legacyDecisionRequired;

  /// Новые shares после перегенерации (step 2).
  final List<Sensitive<String>> newShares;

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
    bool? legacyDecisionRequired,
    List<Sensitive<String>>? newShares,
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
    legacyDecisionRequired:
        legacyDecisionRequired ?? this.legacyDecisionRequired,
    newShares: newShares ?? this.newShares,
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
      // P0 №4: fail fast до деривации ключа (Argon2).
      // Авторитетный guard — в use-case, здесь только UX.
      if (!await ref
          .read(emergencyAccessRepositoryProvider)
          .isEmergencyModeActive()) {
        return 'emergencyNotActive';
      }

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
            );
          }
          return null;
        case ResetMasterPasswordStatus.failed:
          return 'resetPasswordFailed';
      }
    } on AuthException catch (e) {
      return e.message == 'emergency_not_active'
          ? 'emergencyNotActive'
          : e.message;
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

      if (!ok) {
        _finalizeKey();
        return 'backupSaveFailed';
      }

      // P0 №5: ключ жив до решения по kit — splitKey требует newKey.
      if (!state.legacyDecisionRequired) {
        _finalizeKey();
      }
      return null;
    } catch (_) {
      try {
        await ref.read(sessionControllerProvider.notifier).lock();
      } catch (_) {}
      _finalizeKey();
      return 'backupSaveFailed';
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

  /// P0 №5: новый kit под новый ключ. null — успех, иначе ключ ошибки.
  Future<String?> regenerateLegacyKit() async {
    final key = _pendingNewKey;
    if (_disposed || state.isSubmitting) return 'kitRegenerationFailed';
    if (key == null) return 'kitRegenerationFailed';

    state = state.copyWith(isSubmitting: true, clearError: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final repo = ref.read(emergencyAccessRepositoryProvider);
      final config = state.config.value ?? await repo.getConfig();
      if (config == null || !config.isEnabled) return 'kitRegenerationFailed';

      final shares = await ref
          .read(recoveryCryptoProvider)
          .splitKey(
            key,
            total: config.totalShares,
            threshold: config.threshold,
          );
      // Таймер сбрасываем только после успешной генерации — иначе retry.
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

  /// P0 №5: явное отключение. Возвращает ключ ПРЕДУПРЕЖДЕНИЯ (не ошибки).
  Future<String?> disableLegacyKit() async {
    if (_disposed || state.isSubmitting) return 'kitDisableFailed';

    state = state.copyWith(isSubmitting: true, clearError: true);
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
