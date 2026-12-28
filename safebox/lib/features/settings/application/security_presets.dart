import 'package:safebox/domain/entities/app_settings.dart';

/// Поля, которые затрагивают пресеты безопасности.
enum SecurityPresetField {
  autoLockTimeout,
  biometricsEnabled,
  screenshotProtectionEnabled,
  privacyCoverEnabled,
  clipboardClearEnabled,
  clipboardClearSeconds,
  crossDeviceAutofillEnabled,
  crossDeviceAutofillRequireConfirmation,
  crossDeviceAutofillBackgroundEnabled,
  notificationsEnabled,
  securityNotificationsEnabled,
  syncNotificationsEnabled,
  remindersNotificationsEnabled,
  hibpLeakAlertEnabled,
  weakReusedAlertEnabled,
  masterPasswordReminderEnabled,
  pairingRequestAlertEnabled,
  legacyInactivityWarningEnabled,
  legacyActivationAlertEnabled,
  syncCompletedAlertEnabled,
  cloudBackupReminderEnabled,
  weakReusedReminderIntervalHours,
}

/// Чистая логика пресетов: целевые значения + детект ручных изменений.
/// Биометрия в strong — опциональный шаг AFTER применения (нужен пароль),
/// поэтому в governed-поля strong не входит.
abstract final class SecurityPresets {
  /// Целевые настройки пресета поверх текущих. Не мутирует [current].
  static AppSettings apply(SecurityPreset preset, AppSettings current) =>
      switch (preset) {
        SecurityPreset.weak => current.copyWith(
          securityPreset: SecurityPreset.weak,
          autoLockTimeout: null,
          biometricsEnabled: false,
          screenshotProtectionEnabled: false,
          privacyCoverEnabled: false,
          clipboardClearEnabled: false,
          crossDeviceAutofillEnabled: false,
          crossDeviceAutofillBackgroundEnabled: false,
          notificationsEnabled: false,
        ),
        SecurityPreset.medium => current.copyWith(
          securityPreset: SecurityPreset.medium,
          autoLockTimeout: const Duration(minutes: 10),
          screenshotProtectionEnabled: true,
          privacyCoverEnabled: true,
          clipboardClearEnabled: true,
          clipboardClearSeconds: 30,
          crossDeviceAutofillEnabled: false,
          crossDeviceAutofillBackgroundEnabled: false,
          notificationsEnabled: true,
          securityNotificationsEnabled: true,
          syncNotificationsEnabled: true,
          remindersNotificationsEnabled: true,
        ),
        SecurityPreset.strong => current.copyWith(
          securityPreset: SecurityPreset.strong,
          autoLockTimeout: const Duration(minutes: 2),
          screenshotProtectionEnabled: true,
          privacyCoverEnabled: true,
          clipboardClearEnabled: true,
          clipboardClearSeconds: 15,
          crossDeviceAutofillEnabled: true,
          crossDeviceAutofillRequireConfirmation: true,
          notificationsEnabled: true,
          securityNotificationsEnabled: true,
          syncNotificationsEnabled: true,
          remindersNotificationsEnabled: true,
          hibpLeakAlertEnabled: true,
          weakReusedAlertEnabled: true,
          masterPasswordReminderEnabled: true,
          pairingRequestAlertEnabled: true,
          legacyInactivityWarningEnabled: true,
          legacyActivationAlertEnabled: true,
          syncCompletedAlertEnabled: true,
          cloudBackupReminderEnabled: true,
          weakReusedReminderIntervalHours:
              current.weakReusedReminderIntervalHours == 0
              ? 168
              : current.weakReusedReminderIntervalHours,
        ),
        SecurityPreset.custom => current,
      };

  /// Поля, «закреплённые» пресетом. Ручное изменение любого → custom.
  static Set<SecurityPresetField> governedFields(SecurityPreset preset) =>
      switch (preset) {
        SecurityPreset.weak => const {
          SecurityPresetField.autoLockTimeout,
          SecurityPresetField.biometricsEnabled,
          SecurityPresetField.screenshotProtectionEnabled,
          SecurityPresetField.privacyCoverEnabled,
          SecurityPresetField.clipboardClearEnabled,
          SecurityPresetField.crossDeviceAutofillEnabled,
          SecurityPresetField.crossDeviceAutofillBackgroundEnabled,
          SecurityPresetField.notificationsEnabled,
        },
        SecurityPreset.medium => const {
          SecurityPresetField.autoLockTimeout,
          SecurityPresetField.screenshotProtectionEnabled,
          SecurityPresetField.privacyCoverEnabled,
          SecurityPresetField.clipboardClearEnabled,
          SecurityPresetField.clipboardClearSeconds,
          SecurityPresetField.crossDeviceAutofillEnabled,
          SecurityPresetField.crossDeviceAutofillBackgroundEnabled,
          SecurityPresetField.notificationsEnabled,
          SecurityPresetField.securityNotificationsEnabled,
          SecurityPresetField.syncNotificationsEnabled,
          SecurityPresetField.remindersNotificationsEnabled,
        },
        SecurityPreset.strong => const {
          SecurityPresetField.autoLockTimeout,
          SecurityPresetField.screenshotProtectionEnabled,
          SecurityPresetField.privacyCoverEnabled,
          SecurityPresetField.clipboardClearEnabled,
          SecurityPresetField.clipboardClearSeconds,
          SecurityPresetField.crossDeviceAutofillEnabled,
          SecurityPresetField.crossDeviceAutofillRequireConfirmation,
          SecurityPresetField.notificationsEnabled,
          SecurityPresetField.securityNotificationsEnabled,
          SecurityPresetField.syncNotificationsEnabled,
          SecurityPresetField.remindersNotificationsEnabled,
          SecurityPresetField.hibpLeakAlertEnabled,
          SecurityPresetField.weakReusedAlertEnabled,
          SecurityPresetField.masterPasswordReminderEnabled,
          SecurityPresetField.pairingRequestAlertEnabled,
          SecurityPresetField.legacyInactivityWarningEnabled,
          SecurityPresetField.legacyActivationAlertEnabled,
          SecurityPresetField.syncCompletedAlertEnabled,
          SecurityPresetField.cloudBackupReminderEnabled,
          SecurityPresetField.weakReusedReminderIntervalHours,
        },
        SecurityPreset.custom => const {},
      };

  /// Есть ли различия по закреплённым полям между [a] и [b].
  static bool hasGovernedChanges(
    AppSettings a,
    AppSettings b,
    SecurityPreset preset,
  ) {
    for (final field in governedFields(preset)) {
      if (_value(a, field) != _value(b, field)) return true;
    }
    return false;
  }

  /// Настройки всё ещё соответствуют пресету (ловит правки в обход
  /// контроллера — например, экран настроек уведомлений).
  static bool matches(AppSettings settings, SecurityPreset preset) =>
      preset != SecurityPreset.custom &&
      !hasGovernedChanges(settings, apply(preset, settings), preset);

  static Object? _value(AppSettings s, SecurityPresetField f) => switch (f) {
    SecurityPresetField.autoLockTimeout => s.autoLockTimeout,
    SecurityPresetField.biometricsEnabled => s.biometricsEnabled,
    SecurityPresetField.screenshotProtectionEnabled =>
      s.screenshotProtectionEnabled,
    SecurityPresetField.privacyCoverEnabled => s.privacyCoverEnabled,
    SecurityPresetField.clipboardClearEnabled => s.clipboardClearEnabled,
    SecurityPresetField.clipboardClearSeconds => s.clipboardClearSeconds,
    SecurityPresetField.crossDeviceAutofillEnabled =>
      s.crossDeviceAutofillEnabled,
    SecurityPresetField.crossDeviceAutofillRequireConfirmation =>
      s.crossDeviceAutofillRequireConfirmation,
    SecurityPresetField.crossDeviceAutofillBackgroundEnabled =>
      s.crossDeviceAutofillBackgroundEnabled,
    SecurityPresetField.notificationsEnabled => s.notificationsEnabled,
    SecurityPresetField.securityNotificationsEnabled =>
      s.securityNotificationsEnabled,
    SecurityPresetField.syncNotificationsEnabled => s.syncNotificationsEnabled,
    SecurityPresetField.remindersNotificationsEnabled =>
      s.remindersNotificationsEnabled,
    SecurityPresetField.hibpLeakAlertEnabled => s.hibpLeakAlertEnabled,
    SecurityPresetField.weakReusedAlertEnabled => s.weakReusedAlertEnabled,
    SecurityPresetField.masterPasswordReminderEnabled =>
      s.masterPasswordReminderEnabled,
    SecurityPresetField.pairingRequestAlertEnabled =>
      s.pairingRequestAlertEnabled,
    SecurityPresetField.legacyInactivityWarningEnabled =>
      s.legacyInactivityWarningEnabled,
    SecurityPresetField.legacyActivationAlertEnabled =>
      s.legacyActivationAlertEnabled,
    SecurityPresetField.syncCompletedAlertEnabled =>
      s.syncCompletedAlertEnabled,
    SecurityPresetField.cloudBackupReminderEnabled =>
      s.cloudBackupReminderEnabled,
    SecurityPresetField.weakReusedReminderIntervalHours =>
      s.weakReusedReminderIntervalHours,
  };
}
