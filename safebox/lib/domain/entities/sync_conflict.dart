import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

part 'sync_conflict.freezed.dart';

/// Concurrent-версии разрешены по LWW. Проигравшая ушла в History(conflict).
@freezed
abstract class SyncConflict with _$SyncConflict {
  const factory SyncConflict({
    required String entityId,
    required VaultEntityType entityType,
    required String title,
    required String winnerNodeId,
    required String loserNodeId,
    required DateTime resolvedAt,
  }) = _SyncConflict;
}
