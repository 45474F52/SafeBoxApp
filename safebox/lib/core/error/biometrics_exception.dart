sealed class BiometricsException implements Exception {
  const BiometricsException();

  @override
  String toString() => runtimeType.toString();
}

final class BiometricsUnavailableException extends BiometricsException {
  const BiometricsUnavailableException();
}

final class BiometricsCancelledException extends BiometricsException {
  const BiometricsCancelledException();
}

final class BiometricsFailedException extends BiometricsException {
  const BiometricsFailedException();
}

final class BiometricsLockedException extends BiometricsException {
  const BiometricsLockedException();
}

final class BiometricsNotEnabledException extends BiometricsException {
  const BiometricsNotEnabledException();
}

/// Сохранённый пароль больше не открывает vault (смена мастера / ротация ключа).
final class BiometricsStaleCredentialsException extends BiometricsException {
  const BiometricsStaleCredentialsException();
}

final class BiometricsStorageException extends BiometricsException {
  const BiometricsStorageException();
}

/// Ключ ARB-строки; сам локализованный текст живёт в presentation.
String biometricsErrorMessageKey(BiometricsException e) => switch (e) {
  BiometricsUnavailableException() => 'biometricsUnavailable',
  BiometricsCancelledException() => 'biometricsCancelled',
  BiometricsFailedException() => 'biometricsFailed',
  BiometricsLockedException() => 'biometricsLocked',
  BiometricsNotEnabledException() => 'biometricsNotEnabled',
  BiometricsStaleCredentialsException() => 'biometricsStale',
  BiometricsStorageException() => 'biometricsStorageFailed',
};
