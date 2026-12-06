import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/pairing_request.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/pairing_service.dart';
import 'package:safebox/domain/sync/sync_service.dart';

final syncPeersProvider = StreamProvider.autoDispose<List<Peer>>(
  (ref) => ref.watch(discoveryServiceProvider).peers,
);

final syncPendingPairingsProvider =
    StreamProvider.autoDispose<List<PairingRequest>>(
      (ref) => ref.watch(pairingServiceProvider).pendingRequests,
    );

final syncIncomingReportProvider =
    NotifierProvider.autoDispose<SyncIncomingReportNotifier, SyncReport?>(
      SyncIncomingReportNotifier.new,
    );

final class SyncIncomingReportNotifier extends Notifier<SyncReport?> {
  StreamSubscription<SyncReport?>? _sub;

  @override
  SyncReport? build() {
    final service = ref.watch(syncServiceProvider);
    _sub = service.incomingReports.listen((report) => state = report);
    ref.onDispose(() => _sub?.cancel());
    return service.lastIncomingReport;
  }

  void dismiss() {
    ref.read(syncServiceProvider).dismissIncomingReport();
  }
}
