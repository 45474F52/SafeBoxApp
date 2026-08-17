sealed class VaultError implements Exception {
  final String message;

  const VaultError(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Файл повреждён структурно: битый base64, обрезан, не парсится.
final class VaultCorruptedException extends VaultError {
  const VaultCorruptedException(super.message);
}

/// GCM не сошёлся: tampering или не тот ключ.
final class VaultDecryptionException extends VaultError {
  const VaultDecryptionException(super.message);
}