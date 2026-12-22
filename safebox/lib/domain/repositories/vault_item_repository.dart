import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/domain/entities/vault_item.dart';

/// Базовый CRUD-контракт vault-сущностей.
/// Future-based, без стримов; обновление UI — явный refresh/invalidate.
/// Кэш в памяти на сессию; запись атомарна (уровень data).
/// Бросает типизированные исключения core/error; сырые ошибки наружу не выходят.
/// add/update/delete/restore атомарно пишут HistoryEntry внутри data.
/// Провайдер объявляется в каждом конкретном контракте, не здесь.
abstract interface class VaultItemRepository<T extends VaultItem>
    implements VaultParticipant {
  Future<void> refresh();
  Future<List<T>> getAll();
  Future<List<T>> getDeleted();
  Future<T?> getById(String id);
  Future<void> add(T item);
  Future<void> addAll(List<T> items);
  Future<void> update(T item, {bool recordHistory = true});
  Future<void> saveAll(List<T> items);
  Future<void> delete(String id);
  Future<void> deleteMany(List<String> ids);
  Future<void> restore(String id);
  Future<void> restoreMany(List<T> items);
  Future<void> purge(String id);
  Future<void> purgeMany(List<String> ids);
  Future<String> exportRawJson();
  Future<void> importRawJson(String json);
  Future<void> clear();
}
