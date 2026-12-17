import 'package:riverpod/riverpod.dart';

final class AppResetEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}
