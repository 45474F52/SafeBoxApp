import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/peer.dart';

/// UDP-обнаружение в LAN.
abstract interface class DiscoveryService {
  /// Актуальный список; первое событие приходит сразу после подписки.
  Stream<List<Peer>> get peers;

  Future<void> start();

  Future<void> stop();
}

final discoveryServiceProvider = Provider<DiscoveryService>(
  (ref) => throw UnimplementedError(
    'DiscoveryService: нужен override в app/providers',
  ),
);
