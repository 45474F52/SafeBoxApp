import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'undo_state.dart';

/// Контракт единой системы отложенных операций.
abstract class UndoController {
  void schedule({
    required String messageKey,
    String? entityId,
    int count = 1,
    required Future<void> Function() commit,
    required Future<void> Function() undo,
    VoidCallback? onDiscard,
    Duration window = const Duration(seconds: 5),
  });

  Future<void> commitNow();
  Future<void> undoNow();
  Future<void> flushAll();
  void dismissTop();
}

/// Часть операций не закоммитилась при flushAll (lock/exit).
/// Данные на диске не тронуты для failed-операций; app решает, как показать.
final class UndoFlushException implements Exception {
  const UndoFlushException(this.failedCount);

  final int failedCount;

  @override
  String toString() => 'UndoFlushException(failedCount: $failedCount)';
}

/// keepAlive: очередь живёт на всю сессию (дефолт ручных провайдеров Riverpod 3).
final undoControllerProvider =
    NotifierProvider<UndoControllerImpl, UndoQueueState>(
      UndoControllerImpl.new,
    );

final class UndoControllerImpl extends Notifier<UndoQueueState>
    implements UndoController {
  static const _tick = Duration(milliseconds: 100);

  /// [0] — верх (LIFO).
  final List<_PendingOperation> _queue = [];

  Timer? _ticker;
  Stopwatch? _clock;
  int _nextId = 0;
  bool _busy = false;
  bool _flushing = false;
  bool _runningCallbacks = false;

  @override
  UndoQueueState build() {
    ref.onDispose(() {
      // await в dispose невозможен: flushAll — обязанность app до lock/exit.
      _ticker?.cancel();
      _ticker = null;
      _clock = null;
      _queue.clear();
    });
    return const UndoQueueState.empty();
  }

  @override
  void schedule({
    required String messageKey,
    String? entityId,
    int count = 1,
    required Future<void> Function() commit,
    required Future<void> Function() undo,
    VoidCallback? onDiscard,
    Duration window = const Duration(seconds: 5),
  }) {
    assert(
      !_runningCallbacks && !_flushing,
      'schedule() из commit/undo/flushAll запрещён (реентерабельность)',
    );
    assert(count >= 1, 'count должен быть >= 1');

    if (_runningCallbacks || _flushing) {
      throw StateError('schedule() during commit/undo/flushAll');
    }

    if (_queue.any(
      (op) => op.messageKey == messageKey && op.entityId == entityId,
    )) {
      return;
    }

    _pauseTicker();
    _queue.insert(
      0,
      _PendingOperation(
        id: _nextId++,
        messageKey: messageKey,
        entityId: entityId ?? '',
        count: count,
        commit: commit,
        undo: undo,
        onDiscard: onDiscard,
        window: window,
      ),
    );
    _publish();
    _startTicker();
  }

  @override
  Future<void> commitNow() => _execute(UndoAction.commit);

  @override
  Future<void> undoNow() => _execute(UndoAction.undo);

  @override
  Future<void> flushAll() async {
    assert(!_runningCallbacks, 'flushAll() из commit/undo запрещён');
    if (_runningCallbacks) {
      throw StateError('flushAll() during commit/undo');
    }
    if (_queue.isEmpty) return;
    _flushing = true;
    _pauseTicker();

    final failedOps = <_PendingOperation>[];
    _busy = true;
    _publish();

    _runningCallbacks = true;
    try {
      for (var i = _queue.length - 1; i >= 0; i--) {
        final op = _queue[i];
        try {
          await op.commit();
        } catch (_) {
          failedOps.add(op);
        }
      }

      _queue.removeWhere((op) => !failedOps.contains(op));

      if (failedOps.isNotEmpty) {
        throw UndoFlushException(failedOps.length);
      }
    } finally {
      _runningCallbacks = false;
      _flushing = false;
      _busy = false;
      _publish();
      _startTicker();
    }
  }

  @override
  void dismissTop() {
    if (_queue.isEmpty || _busy) return;
    _pauseTicker();
    final dropped = _queue.removeAt(0);
    _publish();
    _startTicker();
    dropped.onDiscard?.call();
  }

  Future<void> _execute(UndoAction action) async {
    if (_busy || _flushing || _queue.isEmpty) {
      return;
    }
    _pauseTicker();
    final op = _queue.first;
    _busy = true;
    _publish();
    await _run(op, action);
  }

  Future<void> _run(_PendingOperation op, UndoAction action) async {
    _runningCallbacks = true;
    try {
      switch (action) {
        case UndoAction.commit:
          await op.commit();
        case UndoAction.undo:
          await op.undo();
      }
      op.failedAction = null;
      _queue.remove(op);
    } catch (_) {
      // Не теряем и не логируем (секреты). Операция остаётся верхней,
      // таймер не перезапускается: плашка переходит в режим ошибки.
      op.failedAction = action;
    } finally {
      _runningCallbacks = false;
      _busy = false;
      _publish();
      _startTicker();
    }
  }

  /// Замораживает остаток окна текущей верхней операции.
  void _pauseTicker() {
    final clock = _clock;
    if (_ticker != null && clock != null && _queue.isNotEmpty) {
      final top = _queue.first;
      top.remaining -= clock.elapsed;
      if (top.remaining < Duration.zero) {
        top.remaining = Duration.zero;
      }
    }
    _ticker?.cancel();
    _ticker = null;
    _clock = null;
  }

  void _startTicker() {
    if (_flushing || _busy || _queue.isEmpty) {
      return;
    }
    final top = _queue.first;
    if (top.failedAction != null) {
      return; // режим ошибки: решает пользователь, автокоммита нет
    }
    if (top.remaining <= Duration.zero) {
      unawaited(_execute(UndoAction.commit));
      return;
    }
    _clock = Stopwatch()..start();
    _ticker = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    final clock = _clock;
    if (clock == null || _queue.isEmpty) {
      return;
    }
    final top = _queue.first;
    top.remaining -= clock.elapsed;
    clock.reset();
    if (top.remaining <= Duration.zero) {
      top.remaining = Duration.zero;
      _publish();
      _pauseTicker();
      unawaited(_execute(UndoAction.commit));
    } else {
      _publish();
    }
  }

  void _publish() {
    state = UndoQueueState(
      operations: [for (final op in _queue) op.toView()],
      isBusy: _busy,
      failure: _queue.isEmpty ? null : _queue.first.failedAction,
    );
  }
}

final class _PendingOperation {
  _PendingOperation({
    required this.id,
    required this.messageKey,
    required this.entityId,
    required this.count,
    required this.commit,
    required this.undo,
    required this.onDiscard,
    required this.window,
  }) : remaining = window;

  final int id;
  final String messageKey;
  final String entityId;
  final int count;
  final Future<void> Function() commit;
  final Future<void> Function() undo;
  final VoidCallback? onDiscard;
  final Duration window;

  Duration remaining;
  UndoAction? failedAction;

  UndoOperationView toView() {
    final total = window.inMicroseconds;
    if (total <= 0) {
      return UndoOperationView(
        id: id,
        messageKey: messageKey,
        progress: 0,
        count: count,
      );
    }
    final left = remaining.inMicroseconds.clamp(0, total);
    return UndoOperationView(
      id: id,
      messageKey: messageKey,
      progress: left / total,
      count: count,
    );
  }
}
