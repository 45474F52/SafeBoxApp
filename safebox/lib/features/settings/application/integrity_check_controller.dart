import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/vault/integrity_report.dart';
import 'package:safebox/domain/vault/vault_integrity_service.dart';

final integrityCheckControllerProvider =
    AsyncNotifierProvider.autoDispose<
      IntegrityCheckController,
      IntegrityReport
    >(IntegrityCheckController.new);

final class IntegrityCheckController extends AsyncNotifier<IntegrityReport> {
  VaultBusyController? _busy;

  @override
  Future<IntegrityReport> build() async {
    // Экран закрылся посреди проверки — флаг busy не должен залипнуть.
    ref.onDispose(() => _busy?.end());

    // Мутация чужого провайдера в синхронной фазе build запрещена Riverpod.
    // Отдаём один такт event loop: после await инициализация завершена.
    await Future<void>.delayed(Duration.zero);
    if (!ref.mounted) {
      return IntegrityReport(
        items: const [],
        checkedAt: DateTime.now().toUtc(),
      );
    }
    return _run();
  }

  Future<void> rerun() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_run);
  }

  Future<IntegrityReport> _run() async {
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      throw VaultException('vault locked');
    }
    // Всё, что читает ref, берём до await.
    final service = ref.read(vaultIntegrityServiceProvider);
    final busy = ref.read(vaultBusyProvider.notifier);
    _busy = busy;
    busy.begin();
    try {
      return await service.run();
    } finally {
      _busy = null;
      busy.end();
    }
  }
}
