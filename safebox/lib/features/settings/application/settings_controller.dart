import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/biometrics_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/autostart_service.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';

/// keepAlive: настройки не зависят от ключа сессии (plain JSON).
final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

/// Поддержка биометрии устройством. Screen-scoped: при заходе в настройки
/// перечитываем (пользователь мог записать палец в системных настройках).
final biometricsAvailabilityProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(biometricsRepositoryProvider).isDeviceSupported(),
);

final class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    final settings = await repo.get();

    // Source of truth — secure storage; UI-флаг мог разойтись.
    final enabled = await ref.read(biometricsRepositoryProvider).isEnabled();
    if (enabled == settings.biometricsEnabled) return settings;
    final synced = settings.copyWith(biometricsEnabled: enabled);
    try {
      await repo.save(synced);
    } catch (e) {
      AppLogger.error('Settings sync failed (${e.runtimeType})');
    }
    return synced;
  }

  Future<bool> setAutoLockTimeout(Duration? timeout) =>
      _save((s) => s.copyWith(autoLockTimeout: timeout));

  Future<bool> setLockOnBackground(bool enabled) =>
      _save((s) => s.copyWith(lockOnBackground: enabled));

  Future<bool> setBackupCompleted(bool value) =>
      _save((s) => s.copyWith(isBackupCompleted: value));

  Future<bool> setTheme(AppThemeMode mode) =>
      _save((s) => s.copyWith(theme: mode));

  Future<bool> setAccentColor(AppAccentColor color) =>
      _save((s) => s.copyWith(accentColor: color));

  /// null = системный язык.
  Future<bool> setLocale(String? languageTag) =>
      _save((s) => s.copyWith(locale: languageTag));

  Future<bool> setBiometricsEnabled(bool value) =>
      _save((s) => s.copyWith(biometricsEnabled: value));

  Future<bool> setHibpCheckEnabled(bool value) =>
      _save((s) => s.copyWith(enableHibpCheck: value));

  Future<bool> setCloseToTray(bool value) =>
      _save((s) => s.copyWith(closeToTray: value));

  Future<bool> setScreenshotProtection(bool value) =>
      _save((s) => s.copyWith(screenshotProtectionEnabled: value));

  Future<bool> setSecureKeyboardEnabled(bool value) =>
      _save((s) => s.copyWith(secureKeyboardEnabled: value));

  Future<bool> setAutofillEnabled(bool value) =>
      _save((s) => s.copyWith(autofillEnabled: value));

  Future<bool> setAutostartEnabled(bool value) async {
    try {
      await ref.read(autostartServiceProvider).setEnabled(value);
    } catch (e) {
      AppLogger.error('Autostart update failed (${e.runtimeType})');
      return false;
    }
    return _save((s) => s.copyWith(autostartEnabled: value));
  }

  Future<bool> setMasterPasswordStrength(MasterPasswordStrength? strength) =>
      _save((s) => s.copyWith(masterPasswordStrength: strength));

  Future<bool> setLastMasterPasswordChange(DateTime value) =>
      _save((s) => s.copyWith(lastMasterPasswordChange: value.toUtc()));

  Future<bool> setMasterPasswordReminderDays(int days) =>
      _save((s) => s.copyWith(masterPasswordReminderDays: days));

  Future<bool> setMasterPasswordReminderShownAt(DateTime value) =>
      _save((s) => s.copyWith(masterPasswordReminderShownAt: value.toUtc()));

  Future<bool> canUseBiometrics() =>
      ref.read(biometricsRepositoryProvider).isDeviceSupported();

  /// Включение: подтверждение паролем → authenticate → secure storage.
  /// Возвращает null при успехе, иначе ключ ARB-строки.
  Future<String?> enableBiometrics(
    String masterPassword, {
    required String reason,
    required AndroidAuthMessages messages,
  }) async {
    if (masterPassword.isEmpty) return 'fieldRequired';
    final session = ref.read(sessionControllerProvider);
    if (session is! SessionUnlocked) return 'biometricsFailed';

    // Системный диалог уводит приложение в фон — авто-lock не должен стрелять.
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      if (!await _passwordMatches(masterPassword, session.key)) {
        return 'biometricsWrongPassword';
      }
      await ref
          .read(biometricsRepositoryProvider)
          .enable(
            masterPassword: masterPassword,
            reason: reason,
            messages: messages,
          );
      await setBiometricsEnabled(true);
      return null;
    } on BiometricsException catch (e) {
      return biometricsErrorMessageKey(e);
    } catch (e) {
      AppLogger.error('Enable biometrics failed (${e.runtimeType})');
      return 'biometricsFailed';
    } finally {
      busy.end();
    }
  }

  /// Выключение: удаляем пароль + снимаем флаг.
  Future<String?> disableBiometrics() async {
    try {
      await ref.read(biometricsRepositoryProvider).disable();
      await setBiometricsEnabled(false);
      return null;
    } on BiometricsException catch (e) {
      return biometricsErrorMessageKey(e);
    } catch (e) {
      AppLogger.error('Disable biometrics failed (${e.runtimeType})');
      return 'biometricsFailed';
    }
  }

  /// Проверка пароля без изменения сессии.
  Future<bool> _passwordMatches(String password, VaultKey sessionKey) async {
    try {
      final probe = await ref
          .read(sessionMasterKeyProvider)
          .unlockWithPassword(password);
      // Адаптер может вернуть тот же инстанс — обнулять его нельзя.
      if (!identical(probe, sessionKey)) probe.zeroize();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _save(AppSettings Function(AppSettings) mutate) async {
    final repo = ref.read(settingsRepositoryProvider);
    // Кэш репозитория — source of truth: его пишут generator/backup контроллеры.
    final current = await repo.get();
    final next = mutate(current);
    try {
      await repo.save(next);
      state = AsyncData(next);
      return true;
    } catch (e) {
      AppLogger.error('Settings save failed (${e.runtimeType})');
      state = AsyncData(current);
      return false;
    }
  }
}
