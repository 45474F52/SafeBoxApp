import 'package:riverpod/riverpod.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/domain/entities/history_entry.dart';

abstract interface class HistoryRepository implements VaultParticipant {
  /// Заменяет запись для entityId (одна запись на сущность).
  Future<void> put(HistoryEntry entry);

  /// Пакетная замена: одна запись на entityId, одна запись на диск.
  /// Для bulk-операций — иначе N полных перешифрований файла.
  Future<void> putAll(List<HistoryEntry> entries);

  /// Забывает журнал для списка entityId.
  Future<void> forget(List<String> entityIds);

  /// История сущности, новые сверху.
  Future<List<HistoryEntry>> listByEntity(String entityId);

  /// Общая лента по всем типам, новые сверху.
  Future<List<HistoryEntry>> getRecent({int limit = 100});

  /// Удалить записи старше [age] по createdAt.
  Future<void> purgeOlderThan(Duration age);

  /// Алиас forget([entityId]).
  Future<void> deleteByEntity(String entityId);
}

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => throw UnimplementedError(
    'HistoryRepository: нужен override в app/providers',
  ),
);
