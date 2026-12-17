import 'package:safebox/domain/entities/peer.dart';

/// UDP-обнаружение в LAN.
abstract interface class DiscoveryService {
  /// Актуальный список; первое событие приходит сразу после подписки.
  Stream<List<Peer>> get peers;

  Future<void> start();

  Future<void> stop();
}
