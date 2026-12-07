class AuthException implements Exception {
  final String message;

  /// Сколько ждать до следующей попытки.
  final Duration? retryAfter;

  /// Сколько попыток осталось до блокировки.
  final int? remainingAttempts;

  const AuthException(this.message, {this.retryAfter, this.remainingAttempts});

  @override
  String toString() => '$runtimeType: $message';
}

abstract final class AuthErrorCode {
  static const lockedOut = 'locked_out';
  static const wrongPassword = 'wrong_password';
}
