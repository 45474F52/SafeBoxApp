import 'dart:async';

final class AutofillRequestQueue {
  static final _instance = AutofillRequestQueue._();
  factory AutofillRequestQueue() => _instance;
  AutofillRequestQueue._();

  final _pending = <String, Completer<List<Map<String, dynamic>>>>{};
  
  /// Добавляет запрос в очередь, возвращает Future с результатом
  Future<List<Map<String, dynamic>>> enqueue(String requestId, String domain) {
    final completer = Completer<List<Map<String, dynamic>>>();
    _pending[requestId] = completer;
    return completer.future;
  }

  /// Вызывается после успешной разблокировки: разрешает все ожидающие запросы
  Future<void> resolveAll(Future<List<Map<String, dynamic>>> Function(String domain) lookupFn) async {
    for (final entry in _pending.entries.toList()) {
      try {
        final result = await lookupFn(entry.key);
        if (!entry.value.isCompleted) entry.value.complete(result);
      } catch (e) {
        if (!entry.value.isCompleted) entry.value.completeError(e);
      }
    }
    _pending.clear();
  }

  /// Отклоняет все запросы (при отмене диалога/таймауте)
  void rejectAll(Object error) {
    for (final completer in _pending.values) {
      if (!completer.isCompleted) completer.completeError(error);
    }
    _pending.clear();
  }

  bool get hasPending => _pending.isNotEmpty;
}