import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_result.dart';

/// Заглушка LAN-sync. Возврат — новая реализация + замена биндинга.
abstract interface class SyncRepository {
  Future<SyncResult> sync(SyncDecision decision);
}

final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => throw UnimplementedError(
    'SyncRepository: нужен override в app/providers',
  ),
);
