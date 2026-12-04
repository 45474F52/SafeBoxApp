import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

part 'sync_tombstone.freezed.dart';

/// След безвозвратного удаления (purge/forget). Секретов нет.
@freezed
abstract class SyncTombstone with _$SyncTombstone {
  const factory SyncTombstone({
    required String entityId,
    required VaultEntityType entityType,
    required Map<String, int> vectorClock,
    required DateTime deletedAt,
    @Default(SyncChangeKind.item) SyncChangeKind kind,
  }) = _SyncTombstone;
}
