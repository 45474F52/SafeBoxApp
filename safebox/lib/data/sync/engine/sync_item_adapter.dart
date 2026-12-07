import 'package:safebox/data/sync/repositories/sync_aware_vault_repository.dart';
import 'package:safebox/domain/entities/history_snapshot.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';

/// Стирание дженерика на границе движка: наружу — VaultItem,
/// внутрь — типизированный репозиторий (cast внутри замыканий).
final class SyncItemAdapter {
  const SyncItemAdapter({
    required this.type,
    required this.byId,
    required this.byIdWithDeleted,
    required this.allWithDeleted,
    required this.write,
    required this.purge,
    required this.withClock,
    required this.snapshotOf,
    required this.titleOf,
    required this.decode,
    required this.encode,
  });

  final VaultEntityType type;
  final Future<VaultItem?> Function(String id) byId;
  final Future<VaultItem?> Function(String id) byIdWithDeleted;
  final Future<List<VaultItem>> Function() allWithDeleted;
  final Future<void> Function(List<VaultItem> items) write;
  final Future<void> Function(List<String> ids) purge;
  final VaultItem Function(VaultItem item, Map<String, int> clock) withClock;
  final HistorySnapshot Function(VaultItem item) snapshotOf;
  final String Function(VaultItem item) titleOf;
  final VaultItem Function(Map<String, dynamic> json) decode;
  final Map<String, dynamic> Function(VaultItem item) encode;

  static SyncItemAdapter of<T extends VaultItem>({
    required VaultEntityType type,
    required SyncAwareVaultRepository<T> repository,
    required T Function(Map<String, dynamic> json) decode,
    required Map<String, dynamic> Function(T item) encode,
    required T Function(T item, Map<String, int> clock) withClock,
    required HistorySnapshot Function(T item) snapshotOf,
    required String Function(T item) titleOf,
  }) => SyncItemAdapter(
    type: type,
    byId: repository.getById,
    byIdWithDeleted: (id) async {
      final all = await repository.allWithDeleted();
      for (final item in all) {
        if (item.id == id) return item;
      }
      return null;
    },
    allWithDeleted: repository.allWithDeleted,
    write: repository.applyRemote,
    purge: repository.applyRemotePurge,
    withClock: (item, clock) => withClock(item as T, clock),
    snapshotOf: (item) => snapshotOf(item as T),
    titleOf: (item) => titleOf(item as T),
    decode: decode,
    encode: (item) => encode(item as T),
  );
}
