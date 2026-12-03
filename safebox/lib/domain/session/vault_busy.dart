import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Критическая секция vault (смена мастера, экспорт).
/// Auto-lock и manual lock обязаны пропускать такт, пока флаг поднят.
final vaultBusyProvider = NotifierProvider<VaultBusyController, bool>(
  VaultBusyController.new,
);

final class VaultBusyController extends Notifier<bool> {
  @override
  bool build() => false;
  void begin() => state = true;
  void end() => state = false;
}
