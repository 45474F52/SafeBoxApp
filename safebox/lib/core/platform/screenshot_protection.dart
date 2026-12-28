/// Результат применения защиты скриншотов.
enum ScreenshotProtectionStatus {
  /// Применено немедленно.
  applied,

  /// Платформа применит только после перезапуска — показать уведомление.
  requiresRestart,

  /// Платформа не поддерживает защиту (Linux).
  unsupported,

  /// Сбой применения / сохранения.
  failed,
}

/// Защита от скриншотов.
abstract class ScreenshotProtection {
  Future<ScreenshotProtectionStatus> setEnabled(bool enabled);
}
