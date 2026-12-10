import 'package:riverpod/riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/security/hibp_checker.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

sealed class HibpCheckState {
  const HibpCheckState();
}

final class HibpIdle extends HibpCheckState {
  const HibpIdle();
}

final class HibpChecking extends HibpCheckState {
  const HibpChecking({required this.checked, required this.total});
  final int checked;
  final int total;
}

final class HibpDone extends HibpCheckState {
  const HibpDone({required this.breached, required this.totalChecked});
  final List<PasswordItem> breached;
  final int totalChecked;
}

final class HibpNetworkError extends HibpCheckState {
  const HibpNetworkError();
}

final class HibpCheckController extends Notifier<HibpCheckState> {
  int _generation = 0;
  bool _cancelled = false;
  bool _running = false;

  @override
  HibpCheckState build() {
    _generation++;
    _cancelled = true;
    _running = false;
    ref.onDispose(() {
      _cancelled = true;
      _running = false;
    });
    return const HibpIdle();
  }

  void cancel() {
    if (!_running) return;
    _cancelled = true;
    _running = false;
    if (!ref.mounted) return;
    if (state is HibpChecking) state = const HibpIdle();
  }

  Future<void> start() async {
    if (_running) return;
    _running = true;
    _cancelled = false;
    final generation = ++_generation;

    bool alive() => ref.mounted && !_cancelled && generation == _generation;
    void safeSet(HibpCheckState next) {
      if (!alive()) return;
      state = next;
    }

    try {
      final settings = await ref.read(settingsControllerProvider.future);
      if (!alive()) return;
      if (!settings.enableHibpCheck) {
        safeSet(const HibpIdle());
        return;
      }

      final checker = ref.read(hibpCheckerProvider);
      final items = await ref.read(passwordsRepositoryProvider).getAll();
      if (!alive()) return;
      if (items.isEmpty) {
        safeSet(const HibpDone(breached: [], totalChecked: 0));
        return;
      }

      // Дедуп: reused-пароли проверяем один раз, кэш + batch быстрее.
      final uniquePasswords = items
          .map((i) => i.password.value)
          .toSet()
          .toList();

      safeSet(HibpChecking(checked: 0, total: uniquePasswords.length));

      final results = await checker.checkPasswordsBatch(
        uniquePasswords,
        onProgress: (p) =>
            safeSet(HibpChecking(checked: p.checked, total: p.total)),
        shouldContinue: alive,
      );
      if (!alive()) return;

      if (checker.hasNetworkError) {
        safeSet(const HibpNetworkError());
        return;
      }

      final breached = items
          .where((i) => results[i.password.value]?.isPwned ?? false)
          .toList();

      AppLogger.info(
        'HIBP batch: total=${items.length}, breached=${breached.length}',
      );

      safeSet(HibpDone(breached: breached, totalChecked: items.length));
    } catch (e, s) {
      AppLogger.error('HIBP batch failed: ${e.runtimeType}, stackTrace: $s');
      if (alive()) safeSet(const HibpNetworkError());
    } finally {
      if (generation == _generation) _running = false;
    }
  }

  void dismissError() {
    if (!ref.mounted) return;
    if (state is HibpNetworkError) state = const HibpIdle();
  }
}

final hibpCheckControllerProvider =
    NotifierProvider.autoDispose<HibpCheckController, HibpCheckState>(
      HibpCheckController.new,
    );

String? hibpErrorMessage(HibpCheckState state, AppLocalizations l10n) {
  return switch (state) {
    HibpNetworkError() => l10n.securityHibpNetworkError,
    _ => null,
  };
}
