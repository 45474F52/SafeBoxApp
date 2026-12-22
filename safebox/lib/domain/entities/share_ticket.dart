/// Одноразовый QR-код. Ключ расшифровки внутри payload (qrData).
final class ShareTicket {
  const ShareTicket({required this.qrData, required this.expiresAt});

  final String qrData;
  final DateTime expiresAt;

  @override
  String toString() => 'ShareTicket(expiresAt: $expiresAt)';
}
