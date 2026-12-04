import 'dart:typed_data';

/// Публичная идентичность устройства (долговременный ключ P-256).
/// Приватный ключ никогда не покидает адаптер.
final class SyncIdentity {
  const SyncIdentity({
    required this.publicKeyBase64,
    required this.fingerprint,
  });

  /// Uncompressed point (65 байт), base64.
  final String publicKeyBase64;

  /// sha256(raw public key bytes), hex lowercase, 64 символа.
  final String fingerprint;

  @override
  String toString() => 'SyncIdentity($fingerprint)';
}

/// AES-GCM контейнер. Ключа здесь нет.
final class SyncSealedPayload {
  const SyncSealedPayload({required this.iv, required this.cipherText});

  final Uint8List iv;
  final Uint8List cipherText;

  @override
  String toString() => 'SyncSealedPayload(***)';
}

/// Сессионный канал. Ключ и SAS живут внутри реализации.
abstract interface class SyncSession {
  String get sessionId;

  /// 6 цифр, одинаковые на обеих сторонах.
  String get sas;

  bool get isDestroyed;

  /// [route] попадает в AAD: подмена маршрута/направления ломает тег.
  SyncSealedPayload seal(Uint8List plaintext, {required String route});

  Uint8List open(SyncSealedPayload payload, {required String route});

  /// Затирает байты ключа. Идемпотентно.
  void destroy();
}

abstract interface class SyncCrypto {
  /// Загружает identity из secure storage или создаёт новую.
  Future<SyncIdentity> identity();

  /// sha256 публичного ключа пира; бросает SyncCryptoException при мусоре.
  String fingerprintOf(String publicKeyBase64);

  /// CSPRNG nonce (base64, 16 байт).
  String newNonce();

  /// ECDH(static identity, remote) → HKDF-SHA256(salt: nonces, info: sessionId).
  Future<SyncSession> openSession({
    required String sessionId,
    required String remotePublicKeyBase64,
    required String localNonce,
    required String remoteNonce,
  });

  /// Удаляет identity (reset-all). существующие пары станут недействительны.
  Future<void> wipeIdentity();
}
