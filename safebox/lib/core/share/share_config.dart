/// Политика QR-шеринга.
abstract final class ShareConfig {
  /// Время жизни QR-кода.
  static const Duration qrTtl = Duration(seconds: 60);
}
