import 'package:riverpod/riverpod.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/domain/entities/history_entry.dart';

/// Append-only журнал версий. При обычных мутации записи создают
/// репозитории сущностей; [append] — для явных сценариев (import и т.п.).
abstract interface class HistoryRepository implements VaultParticipant {
  Future<void> append(HistoryEntry entry);

  /// История сущности, новые сверху.
  Future<List<HistoryEntry>> listByEntity(String entityId);

  /// Общая лента по всем типам, новые сверху.
  Future<List<HistoryEntry>> getRecent({int limit = 100});

  /// Удалить записи старше [age] по createdAt.
  Future<void> purgeOlderThan(Duration age);

  /// Удалить всю историю сущности (вызывается при purge записи).
  Future<void> deleteByEntity(String entityId);
}

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => throw UnimplementedError(
    'HistoryRepository: нужен override в app/providers',
  ),
);
