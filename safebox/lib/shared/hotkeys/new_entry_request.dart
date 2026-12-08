import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Счётчик запросов на создание записи от горячих клавиш.
/// List-экраны слушают через ref.listen и реагируют, если их ветка активна.
final newEntryRequestProvider = NotifierProvider<NewEntryRequest, int>(
  NewEntryRequest.new,
);

final class NewEntryRequest extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state = state + 1;
}
