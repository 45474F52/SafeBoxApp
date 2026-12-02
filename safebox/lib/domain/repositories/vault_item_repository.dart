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
  /// Активные записи (deletedAt == null), из кэша; холодный кэш грузится лениво.
  Future<List<T>> getAll();

  /// Мягко удалённые записи (корзина).
  Future<List<T>> getDeleted();

  /// Поиск по id среди активных и удалённых; null, если нет.
  Future<T?> getById(String id);

  /// Создание (id не должен существовать). История: created.
  Future<void> add(T item);

  /// Bulk-вставка: одна атомарная запись, без per-item history.
  Future<void> addAll(List<T> items);

  /// Обновление существующей записи. История: updated.
  Future<void> update(T item, {bool recordHistory = true});

  /// Bulk upsert (CSV import). Атомарно, без per-item history —
  /// итог импорта показывает use-case отчётом.
  Future<void> saveAll(List<T> items);

  /// Мягкое удаление (deletedAt = now). Журнал: deleted (заменяет предыдущий).
  Future<void> delete(String id);

  /// Мягкое удаление пачки: одна атомарная запись + одна общая запись журнала
  /// (entityId = batch:&lt;uuid&gt;, members = ids). Идемпотентно.
  Future<void> deleteMany(List<String> ids);

  /// Снятие deletedAt. Журнал записи очищается — откат съедает историю.
  Future<void> restore(String id);

  /// Восстановление пачки (undo): одна атомарная запись, журнал очищается.
  Future<void> restoreMany(List<T> items);

  /// Безвозвратное удаление записи и её журнала.
  Future<void> purge(String id);

  /// Безвозвратное удаление пачки и её журнала. Одна атомарная запись.
  Future<void> purgeMany(List<String> ids);

  /// Перечитать хранилище в кэш.
  Future<void> refresh();
}
