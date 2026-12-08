import 'package:riverpod/riverpod.dart';

/// Счётчик полных сбросов. app-слой слушает его: пересоздаёт keepAlive
/// провайдеры (в их инстансах остались мёртвые кэши) и уводит роутер.
final appResetEpochProvider = NotifierProvider<AppResetEpoch, int>(
  AppResetEpoch.new,
);

final class AppResetEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}
