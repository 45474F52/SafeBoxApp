import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/peer.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_exchange_result.dart';
import 'package:safebox/domain/entities/sync_report.dart';

abstract interface class SyncService {
  bool get isRunning;

  SyncReport? get lastReport;
  SyncReport? get lastIncomingReport;

  Future<void> start();

  Future<void> stop();

  Future<SyncExchangeResult> sync(
    Peer peer, {
    SyncDecision decision = SyncDecision.fullSync,
  });
}

final syncServiceProvider = Provider<SyncService>(
  (ref) => throw UnimplementedError('SyncService: нужен override'),
);
