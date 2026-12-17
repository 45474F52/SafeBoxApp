/// Защита от скриншотов.
abstract class ScreenshotProtection {
  /// true — применено (на не-Android — no-op). false — сбой плагина.
  Future<bool> setEnabled(bool enabled);
}
