/// Одноразовый ключ (не VaultKey) показывается пользователю отдельно от QR.
final class ShareTicket {
  const ShareTicket({
    required this.qrData,
    required this.decryptionKey,
    required this.expiresAt,
  });

  final String qrData;
  final String decryptionKey;
  final DateTime expiresAt;

  @override
  String toString() => 'ShareTicket(expiresAt: $expiresAt)';
}
