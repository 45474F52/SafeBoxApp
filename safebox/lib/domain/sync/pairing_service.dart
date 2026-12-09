import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/paired_device.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/peer.dart';

/// ECDH-сопряжение с SAS-защитой от MITM. Ключи не выходят за границу data.
abstract interface class PairingService {
  /// Незавершённые сопряжения (входящие и исходящие), требуют решения пользователя.
  Stream<List<PairingRequest>> get pendingRequests;

  /// QR-сопряжение: toQrString() текущего устройства
  /// (ip, port, публичный ключ, fingerprint, alias).
  Future<String> generateQrPayload();

  /// Фазы 1–4: обмен ключами → сессионный ключ → SAS.
  /// Если обе стороны уже доверенные — completes без SAS (requiresApproval=false).
  Future<PairingRequest> requestPairing(Peer peer);

  /// Тихий reconnect для доверенного пира. Без доверия — SyncNotTrustedException.
  Future<PairedDevice> ensurePaired(Peer peer, {bool force = false});

  /// Фаза 5, локальное «SAS совпал». Ждёт подтверждения второй стороны.
  Future<PairedDevice> approve(String sessionId);

  /// Локальный отказ: ключи уничтожаются, пир уведомляется.
  Future<void> reject(String sessionId);

  /// Отозвать доверие и уничтожить активный канал. Повторное сопряжение — через SAS.
  Future<void> forget(String fingerprint);

  /// Lock: уничтожить все каналы и pending.
  Future<void> cancelAll();
}

final pairingServiceProvider = Provider<PairingService>(
  (ref) => throw UnimplementedError(
    'PairingService: нужен override в app/providers',
  ),
);
