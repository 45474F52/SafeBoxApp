import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:safebox/app/hotkeys/hotkey_handlers.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/privacy_providers.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/core/error/biometrics_exception.dart';
import 'package:safebox/core/error/hotkey_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/screenshot_protection.dart';
import 'package:safebox/data/platform/autostart_service.dart';
import 'package:safebox/data/platform/hotkey_service.dart';
import 'package:safebox/data/sync/background_receiver.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/clipboard_clear_mode.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/hotkey_action.dart';
import 'package:safebox/domain/entities/hotkey_config.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/domain/entities/hotkeys_defaults.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/security_presets.dart';

/// keepAlive: настройки не зависят от ключа сессии (plain JSON).
final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

/// Поддержка биометрии устройством. Screen-scoped: при заходе в настройки
/// перечитываем (пользователь мог записать палец/лицо в системных настройках).
final biometricsAvailabilityProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(biometricsRepositoryProvider).isDeviceSupported(),
);

/// Результат применения пресета: успех + статус мгновенного применения
/// защиты скриншотов (для UI-уведомления о перезапуске/неподдержке).
typedef SecurityPresetApplyResult = ({
  bool ok,
  ScreenshotProtectionStatus screenshot,
});

final class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    var settings = await repo.get();
    final enabled = await ref.read(biometricsRepositoryProvider).isEnabled();
    var changed = false;
    if (enabled != settings.biometricsEnabled) {
      settings = settings.copyWith(biometricsEnabled: enabled);
      changed = true;
    }
    // Правки в обход контроллера (экран уведомлений и т.п.) → custom.
    if (settings.securityPreset != SecurityPreset.custom &&
        !SecurityPresets.matches(settings, settings.securityPreset)) {
      settings = settings.copyWith(securityPreset: SecurityPreset.custom);
      changed = true;
    }
    if (changed) {
      try {
        await repo.save(settings);
      } catch (e) {
        AppLogger.error('Settings sync failed (${e.runtimeType})');
      }
    }
    await _pushClipboardConfig();
    await _pushPrivacyCoverConfig();
    await _applyScreenshotProtection(settings.screenshotProtectionEnabled);
    return settings;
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

  Future<bool> setBottomNavSections(List<NavSection> sections) =>
      _save((s) => s.copyWith(bottomNavSections: sections));

  Future<bool> setBiometricsEnabled(bool value) =>
      _save((s) => s.copyWith(biometricsEnabled: value));

  Future<bool> setCloseToTray(bool value) =>
      _save((s) => s.copyWith(closeToTray: value));

  /// Расширенный режим UI. На пресет безопасности не влияет.
  Future<bool> setShowAdvancedSettings(bool value) =>
      _save((s) => s.copyWith(showAdvancedSettings: value));

  /// Сохранение + немедленное применение нативного флага.
  Future<ScreenshotProtectionStatus> setScreenshotProtection(bool value) async {
    final ok = await _save(
      (s) => s.copyWith(screenshotProtectionEnabled: value),
    );
    if (!ok) return ScreenshotProtectionStatus.failed;
    return _applyScreenshotProtection(value);
  }

  /// Privacy-заглушка (Recents/фон). Нативный флаг пушится сразу.
  Future<bool> setPrivacyCoverEnabled(bool value) async {
    final ok = await _save((s) => s.copyWith(privacyCoverEnabled: value));
    await _pushPrivacyCoverConfig();
    return ok;
  }

  Future<bool> setSecureKeyboardEnabled(bool value) =>
      _save((s) => s.copyWith(secureKeyboardEnabled: value));

  Future<bool> setAutofillEnabled(bool value) =>
      _save((s) => s.copyWith(autofillEnabled: value));

  /// Cross-device fallback. Таймаут не настраивается (SyncProtocol).
  Future<bool> setCrossDeviceAutofillEnabled(bool value) =>
      _save((s) => s.copyWith(crossDeviceAutofillEnabled: value));

  Future<bool> setCrossDeviceAutofillRequireConfirmation(bool value) =>
      _save((s) => s.copyWith(crossDeviceAutofillRequireConfirmation: value));

  Future<bool> setClipboardClearEnabled(bool value) async {
    final ok = await _save((s) => s.copyWith(clipboardClearEnabled: value));
    await _pushClipboardConfig();
    return ok;
  }

  Future<bool> setClipboardClearSeconds(int seconds) async {
    final clamped = seconds.clamp(10, 120);
    final ok = await _save((s) => s.copyWith(clipboardClearSeconds: clamped));
    await _pushClipboardConfig();
    return ok;
  }

  Future<bool> setClipboardClearMode(ClipboardClearMode mode) async {
    final ok = await _save((s) => s.copyWith(clipboardClearMode: mode));
    await _pushClipboardConfig();
    return ok;
  }

  /// Android: удержание процесса foreground-сервисом для приёма запросов.
  Future<bool> setCrossDeviceAutofillBackgroundEnabled(bool value) async {
    final ok = await _save(
      (s) => s.copyWith(crossDeviceAutofillBackgroundEnabled: value),
    );
    if (ok && Platform.isAndroid) {
      try {
        if (value) {
          await BackgroundServiceManager.start();
        } else {
          await BackgroundServiceManager.stop();
        }
      } catch (e) {
        AppLogger.warning(
          'Background service toggle failed (${e.runtimeType})',
        );
      }
    }
    return ok;
  }

  Future<bool> setAutostartEnabled(bool value) async {
    try {
      await ref.read(autostartServiceProvider).setEnabled(value);
    } catch (e) {
      AppLogger.error('Autostart update failed (${e.runtimeType})');
      return false;
    }
    return _save((s) => s.copyWith(autostartEnabled: value));
  }

  Future<bool> setDeviceAlias(String value) =>
      _save((s) => s.copyWith(deviceAlias: value));

  Future<bool> setDeviceIcon(DeviceIcon icon) =>
      _save((s) => s.copyWith(deviceIcon: icon));

  Future<bool> setMasterPasswordStrength(MasterPasswordStrength? strength) =>
      _save((s) => s.copyWith(masterPasswordStrength: strength));

  Future<bool> setLastMasterPasswordChange(DateTime value) =>
      _save((s) => s.copyWith(lastMasterPasswordChange: value.toUtc()));

  Future<bool> setMasterPasswordReminderDays(int days) =>
      _save((s) => s.copyWith(masterPasswordReminderDays: days));

  Future<bool> setMasterPasswordReminderShownAt(DateTime value) =>
      _save((s) => s.copyWith(masterPasswordReminderShownAt: value.toUtc()));

  // --- Пресеты безопасности ---

  /// Применяет пресет одним сохранением + немедленные сайд-эффекты
  /// (screenshot, clipboard, privacy cover, остановка FGS).
  /// Включение биометрии для strong — отдельный UI-шаг после применения.
  Future<SecurityPresetApplyResult> applySecurityPreset(
    SecurityPreset preset,
  ) async {
    const failed = (ok: false, screenshot: ScreenshotProtectionStatus.failed);
    if (preset == SecurityPreset.custom) return failed;

    final repo = ref.read(settingsRepositoryProvider);
    final current = await repo.get();
    var target = SecurityPresets.apply(preset, current);

    // weak: выключение биометрии = удаление пароля из secure storage.
    if (current.biometricsEnabled && !target.biometricsEnabled) {
      try {
        await ref.read(biometricsRepositoryProvider).disable();
      } catch (e) {
        AppLogger.error('Preset biometrics disable failed (${e.runtimeType})');
        // Не смогли удалить пароль — флаг оставляем включённым,
        // пресет на следующей загрузке сам станет custom.
        target = target.copyWith(biometricsEnabled: true);
      }
    }

    try {
      await repo.save(target);
      state = AsyncData(target);
    } catch (e) {
      AppLogger.error('Settings save failed (${e.runtimeType})');
      state = AsyncData(current);
      return failed;
    }

    await _pushClipboardConfig();
    await _pushPrivacyCoverConfig();
    final screenshot = await _applyScreenshotProtection(
      target.screenshotProtectionEnabled,
    );

    if (Platform.isAndroid &&
        current.crossDeviceAutofillBackgroundEnabled &&
        !target.crossDeviceAutofillBackgroundEnabled) {
      try {
        await BackgroundServiceManager.stop();
      } catch (e) {
        AppLogger.warning('Background service stop failed (${e.runtimeType})');
      }
    }

    return (ok: true, screenshot: screenshot);
  }

  // --- Горячие клавиши (desktop) ---

  /// Временно снимает все хоткеи (пока открыт диалог записи сочетания).
  Future<void> suspendHotkeys() =>
      ref.read(hotkeyServiceProvider).unregisterAll();

  /// Восстанавливает регистрацию из сохранённых настроек.
  /// Возвращает действия, которые ОС отклонила.
  Future<List<HotkeyAction>> resumeHotkeys() async {
    final settings = await ref.read(settingsRepositoryProvider).get();
    return ref
        .read(hotkeyServiceProvider)
        .registerAll(settings.hotkeys, ref.read(hotkeyHandlersProvider));
  }

  /// null при успехе, иначе ключ ARB-строки ошибки.
  Future<String?> setHotkey(HotkeyAction action, HotKeyConfig config) async {
    if (!config.isValid) return 'hotkeyModifierRequired';
    final current = await ref.read(settingsRepositoryProvider).get();
    if (current.hotkeys.conflictFor(config, except: action) != null) {
      return 'hotkeyConflict';
    }
    final next = {...current.hotkeys, action: config};
    return _saveHotkeys(current, next, probes: {action: config});
  }

  /// Назначает сочетание, меняясь местами с конфликтующим действием.
  Future<String?> swapHotkey(HotkeyAction action, HotKeyConfig config) async {
    if (!config.isValid) return 'hotkeyModifierRequired';
    final current = await ref.read(settingsRepositoryProvider).get();
    final other = current.hotkeys.conflictFor(config, except: action);
    if (other == null) return setHotkey(action, config);

    final old = current.hotkeys[action];
    final next = {...current.hotkeys, action: config};
    final probes = <HotkeyAction, HotKeyConfig>{action: config};
    if (old == null) {
      next.remove(other);
    } else {
      next[other] = old;
      probes[other] = old;
    }
    return _saveHotkeys(
      current,
      next,
      probes: probes,
      unregisters: old == null ? [other] : const [],
    );
  }

  Future<bool> resetHotkeys() async {
    final repo = ref.read(settingsRepositoryProvider);
    try {
      await repo.resetHotkeysToDefaults();
      state = AsyncData(await repo.get());
      return true;
    } catch (e) {
      AppLogger.error('Hotkeys reset failed (${e.runtimeType})');
      return false;
    }
  }

  /// Пробная регистрация в ОС → сохранение. При отказе — откат регистраций,
  /// настройки остаются старыми.
  Future<String?> _saveHotkeys(
    AppSettings current,
    Map<HotkeyAction, HotKeyConfig> next, {
    required Map<HotkeyAction, HotKeyConfig> probes,
    List<HotkeyAction> unregisters = const [],
  }) async {
    final service = ref.read(hotkeyServiceProvider);
    final handlers = ref.read(hotkeyHandlersProvider);
    final done = <HotkeyAction>[];

    try {
      for (final entry in probes.entries) {
        await service.updateHotkey(
          entry.key,
          entry.value,
          handlers[entry.key]!,
        );
        done.add(entry.key);
      }
      for (final action in unregisters) {
        await service.unregister(action);
        done.add(action);
      }
    } on HotkeyRegistrationException {
      await _rollbackHotkeys(service, handlers, current.hotkeys, done);
      return 'hotkeyOsRejected';
    } catch (e) {
      AppLogger.error('Hotkey probe failed (${e.runtimeType})');
      await _rollbackHotkeys(service, handlers, current.hotkeys, done);
      return 'hotkeyOsRejected';
    }

    final updated = current.copyWith(hotkeys: next);
    try {
      await ref.read(settingsRepositoryProvider).save(updated);
      state = AsyncData(updated);
      return null;
    } catch (e) {
      AppLogger.error('Settings save failed (${e.runtimeType})');
      await _rollbackHotkeys(service, handlers, current.hotkeys, done);
      return 'hotkeySaveFailed';
    }
  }

  Future<void> _rollbackHotkeys(
    HotkeyService service,
    Map<HotkeyAction, void Function()> handlers,
    Map<HotkeyAction, HotKeyConfig> original,
    List<HotkeyAction> done,
  ) async {
    for (final action in done) {
      final config = original[action];
      try {
        if (config == null) {
          await service.unregister(action);
        } else {
          await service.updateHotkey(action, config, handlers[action]!);
        }
      } catch (e) {
        AppLogger.warning('Hotkey rollback failed (${e.runtimeType})');
      }
    }
  }

  Future<bool> canUseBiometrics() =>
      ref.read(biometricsRepositoryProvider).isDeviceSupported();

  /// Включение: подтверждение паролем → authenticate → secure storage.
  /// Возвращает null при успехе, иначе ключ ARB-строки.
  /// [messages] — Android-строки промпта; на Windows не передаются.
  Future<String?> enableBiometrics(
    String masterPassword, {
    required String reason,
    AndroidAuthMessages? messages,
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

  Future<void> _pushClipboardConfig() async {
    try {
      final settings = await ref.read(settingsRepositoryProvider).get();
      await ref
          .read(clipboardServiceProvider)
          .applyConfig(
            enabled: settings.clipboardClearEnabled,
            ttl: Duration(seconds: settings.clipboardClearSeconds),
            mode: settings.clipboardClearMode,
          );
    } catch (e) {
      AppLogger.warning('Clipboard config push failed (${e.runtimeType})');
    }
  }

  Future<void> _pushPrivacyCoverConfig() async {
    if (!Platform.isAndroid) return;
    try {
      final settings = await ref.read(settingsRepositoryProvider).get();
      await ref
          .read(privacyCoverProvider)
          .setEnabled(settings.privacyCoverEnabled);
    } catch (e) {
      AppLogger.warning('Privacy cover push failed (${e.runtimeType})');
    }
  }

  Future<ScreenshotProtectionStatus> _applyScreenshotProtection(
    bool value,
  ) async {
    try {
      return await ref.read(screenshotProtectionProvider).setEnabled(value);
    } catch (e) {
      AppLogger.error('Screenshot protection apply failed (${e.runtimeType})');
      return ScreenshotProtectionStatus.failed;
    }
  }

  Future<bool> _save(AppSettings Function(AppSettings) mutate) async {
    final repo = ref.read(settingsRepositoryProvider);
    // Кэш репозитория — source of truth: его пишут generator/backup контроллеры.
    final current = await repo.get();
    var next = mutate(current);
    // Ручная правка закреплённого поля → пресет больше не активен.
    if (current.securityPreset != SecurityPreset.custom &&
        SecurityPresets.hasGovernedChanges(
          current,
          next,
          current.securityPreset,
        )) {
      next = next.copyWith(securityPreset: SecurityPreset.custom);
    }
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
