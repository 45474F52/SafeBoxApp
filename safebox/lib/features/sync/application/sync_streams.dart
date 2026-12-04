import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/pairing_service.dart';

final syncPeersProvider = StreamProvider.autoDispose<List<Peer>>(
  (ref) => ref.watch(discoveryServiceProvider).peers,
);

final syncPendingPairingsProvider =
    StreamProvider.autoDispose<List<PairingRequest>>(
      (ref) => ref.watch(pairingServiceProvider).pendingRequests,
    );
