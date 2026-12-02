import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

/// Счётчики ревизий vault — единственный разрешённый канал «фича → фича»
/// (ARCHITECTURE.md §4). Мутатор bump'ает, читатели слушают через select.
/// keepAlive: живёт всю сессию.
final vaultRevisionProvider =
    NotifierProvider<VaultRevisionController, VaultRevision>(
      VaultRevisionController.new,
    );

final class VaultRevision {
  const VaultRevision({this.entities = const {}, this.history = 0});

  final Map<VaultEntityType, int> entities;
  final int history;

  int of(VaultEntityType type) => entities[type] ?? 0;

  VaultRevision bump(VaultEntityType type, {required bool withHistory}) =>
      VaultRevision(
        entities: {...entities, type: of(type) + 1},
        history: withHistory ? history + 1 : history,
      );

  VaultRevision bumpHistory() =>
      VaultRevision(entities: entities, history: history + 1);

  VaultRevision bumpAll() => VaultRevision(
    entities: {for (final t in VaultEntityType.values) t: of(t) + 1},
    history: history + 1,
  );
}

final class VaultRevisionController extends Notifier<VaultRevision> {
  @override
  VaultRevision build() => const VaultRevision();

  /// [withHistory] = true, если операция шла через репозиторий, который
  /// пишет/забывает журнал (update/delete/deleteMany/restore/restoreMany).
  void touch(VaultEntityType type, {required bool withHistory}) =>
      state = state.bump(type, withHistory: withHistory);

  /// Прямая правка журнала (forget из history-экрана).
  void touchHistory() => state = state.bumpHistory();

  /// Импорт, reset, recovery, смена мастера: перечитать всё.
  void touchAll() => state = state.bumpAll();
}
