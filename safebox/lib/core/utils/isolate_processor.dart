import 'package:flutter/foundation.dart';

/// Утилита для выполнения тяжёлых операций в Isolate.
abstract final class IsolateProcessor {
  /// Выполняет операцию в отдельном Isolate.
  /// [items] — список для обработки
  /// [processor] — функция обработки (должна быть top-level или static)
  static Future<List<T>> processInIsolate<T, P>({
    required List<T> items,
    required P params,
    required List<T> Function(List<T> items, P params) processor,
  }) async {
    // Для маленьких списков (< 50 элементов) не используем Isolate
    // из-за накладных расходов на сериализацию
    if (items.length < 50) {
      return processor(items, params);
    }

    return compute(
      _isolateWrapper<T, P>,
      _IsolateParams<T, P>(items: items, params: params, processor: processor),
    );
  }
}

class _IsolateParams<T, P> {
  final List<T> items;
  final P params;
  final List<T> Function(List<T> items, P params) processor;

  _IsolateParams({
    required this.items,
    required this.params,
    required this.processor,
  });
}

List<T> _isolateWrapper<T, P>(_IsolateParams<T, P> params) {
  return params.processor(params.items, params.params);
}