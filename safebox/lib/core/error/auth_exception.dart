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
  static const usbKeyWrongPin = 'usb_key_wrong_pin';
  static const usbKeyMismatch = 'usb_key_mismatch';
  static const usbKeyNotFound = 'usb_key_not_found';
  static const usbKeyInvalid = 'usb_key_invalid';
  static const usbPinInvalid = 'usb_pin_invalid';
}
