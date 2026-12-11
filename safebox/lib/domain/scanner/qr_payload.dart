/// Тип распознанного QR + сырая строка.
sealed class QrPayload {
  const QrPayload(this.raw);

  final String raw;

  @override
  String toString() => '$runtimeType(***)';
}

/// otpauth://totp|hotp/... — предзаполнение формы OTP.
final class QrOtpAuth extends QrPayload {
  const QrOtpAuth(super.raw);
}

/// Запрос LAN-сопряжения.
final class QrSyncPairing extends QrPayload {
  const QrSyncPairing(super.raw);
}

/// Передача/импорт записи (share).
final class QrShareImport extends QrPayload {
  const QrShareImport(super.raw);
}

/// Всё прочее, включая http(s).
final class QrUnknown extends QrPayload {
  const QrUnknown(super.raw);
}
