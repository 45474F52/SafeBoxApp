/// Действие над отложенной операцией.
enum UndoAction { commit, undo }

/// Проекция операции для UI. Колбэки наружу не отдаются.
final class UndoOperationView {
  const UndoOperationView({
    required this.id,
    required this.messageKey,
    required this.progress,
    this.count = 1,
  });

  final int id;
  final String messageKey;

  /// Сколько сущностей в операции (bulk = N, одиночная = 1).
  final int count;

  /// Остаток окна: 1.0 — полное окно впереди, 0.0 — истекло.
  final double progress;
}

/// Состояние очереди. Immutable, пересоздаётся контроллером на каждый publish.
final class UndoQueueState {
  const UndoQueueState({
    this.operations = const [],
    this.isBusy = false,
    this.failure,
  });

  const UndoQueueState.empty() : this();

  /// [0] — видимая (последняя добавленная). Остальные ждут, таймеры заморожены.
  final List<UndoOperationView> operations;

  /// Идёт commit/undo — кнопки блокируются.
  final bool isBusy;

  /// Ошибка последнего действия над видимой операцией. null — нормальный режим.
  final UndoAction? failure;

  bool get isEmpty => operations.isEmpty;

  UndoOperationView? get current =>
      operations.isEmpty ? null : operations.first;

  /// Сколько операций ждут под видимой (для «ещё N»).
  int get waitingCount => operations.length > 1 ? operations.length - 1 : 0;
}
