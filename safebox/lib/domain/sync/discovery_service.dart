import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/peer.dart';

/// UDP-обнаружение в LAN.
/// Исключение из «Future-only» (ARCHITECTURE.md §5): push-список пиров,
/// иначе UI обязан поллить сокет.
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
