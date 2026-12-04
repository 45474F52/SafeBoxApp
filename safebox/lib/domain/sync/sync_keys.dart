import 'package:safebox/domain/entities/sync_change.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

/// Ключи журнала доставки (revisions/tombstones).
abstract final class SyncKeys {
  static String item(VaultEntityType type, String id) =>
      'item:${type.name}:$id';
  static String history(String entityId) => 'history:$entityId';

  static String of(SyncChangeKind kind, VaultEntityType type, String id) =>
      kind == SyncChangeKind.history ? history(id) : item(type, id);
}
