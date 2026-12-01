import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/domain/entities/sync_decision.dart';
import 'package:safebox/domain/entities/sync_result.dart';
import 'package:safebox/domain/repositories/sync_repository.dart';

/// Каркас без логики: LAN-sync — отдельная сессия.
final class SyncRepositoryImpl implements SyncRepository {
  const SyncRepositoryImpl();

  @override
  Future<SyncResult> sync(SyncDecision decision) =>
      throw const SyncException('not implemented');
}
