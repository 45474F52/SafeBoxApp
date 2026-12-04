/// Причины отказа разбора otpauth://. Секретов и содержимого URI тут нет.
enum OtpAuthError {
  invalidUri,
  unsupportedType,
  missingSecret,
  invalidAlgorithm,
  invalidDigits,
  invalidPeriod,
}

final class OtpAuthException implements Exception {
  const OtpAuthException(this.reason);

  final OtpAuthError reason;

  @override
  String toString() => 'OtpAuthException(${reason.name})';
}
