import 'package:freezed_annotation/freezed_annotation.dart';

part 'peer.freezed.dart';

/// Обнаруженный в LAN пир. Живёт только в памяти сессии.
@freezed
abstract class Peer with _$Peer {
  const factory Peer({
    required String alias,
    required String ip,
    required int port,
    required String fingerprint,
    required bool isPaired,
  }) = _Peer;
}
