import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_result.dart';

abstract interface class SyncRepository {
  Future<SyncResult> sync(SyncDecision decision);
}

final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => throw UnimplementedError(
    'SyncRepository: нужен override в app/providers',
  ),
);
