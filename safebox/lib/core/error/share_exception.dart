/// Ошибки шеринга через QR.
sealed class ShareException implements Exception {
  const ShareException(this.message);
  final String message;

  @override
  String toString() => 'ShareException($message)';
}

final class ShareExpiredException extends ShareException {
  const ShareExpiredException() : super('share payload expired');
}

final class ShareReusedException extends ShareException {
  const ShareReusedException() : super('share code already used');
}

final class ShareFormatException extends ShareException {
  const ShareFormatException() : super('malformed share payload');
}

final class ShareTooLargeException extends ShareException {
  const ShareTooLargeException() : super('share payload too large for QR');
}

final class ShareItemNotFoundException extends ShareException {
  const ShareItemNotFoundException() : super('record not found');
}
