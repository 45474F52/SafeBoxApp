enum ClipboardClearMode {
  /// Проверка «своё/чужое» по SHA-256 (Android foreground, desktop).
  /// На Android 10+ в фоне — fallback на слепую очистку (платформа запрещает чтение).
  safe,

  /// Слепая clearPrimaryClip() по таймеру без проверки хэша.
  aggressive,
}
