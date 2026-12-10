import 'dart:async';

import 'package:riverpod/riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/providers/security_analysis_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/security/hibp_checker.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

/// View-state отдельного контроллера HIBP-проверки.
/// Отделён от SecurityAnalysisController по SRP.
sealed class HibpCheckState {
  const HibpCheckState();
}

/// Проверка ещё не запускалась в текущей сессии.
final class HibpIdle extends HibpCheckState {
  const HibpIdle();
}

/// Идёт проверка: checked/total для прогресс-бара.
final class HibpChecking extends HibpCheckState {
  const HibpChecking({required this.checked, required this.total});
  final int checked;
  final int total;
}

/// Результат: список PasswordItem, найденных в утечках.
final class HibpDone extends HibpCheckState {
  const HibpDone({required this.breached, required this.totalChecked});
  final List<PasswordItem> breached;
  final int totalChecked;
}

/// Сеть недоступна — показываем SnackBar и возвращаем в idle.
final class HibpNetworkError extends HibpCheckState {
  const HibpNetworkError();
}

/// Screen-scoped контроллер HIBP batch-проверки.
/// autoDispose — при выходе с экрана состояние сбрасывается,
/// но кэш в HibpChecker (keepAlive) остаётся.
final class HibpCheckController extends Notifier<HibpCheckState> {
  @override
  HibpCheckState build() => const HibpIdle();

  /// Запустить batch-проверку. Ничего не делает, если настройка выключена.
  Future<void> start() async {
    final settings = await ref.read(settingsControllerProvider.future);
    if (!settings.enableHibpCheck) return;

    final checker = ref.read(hibpCheckerProvider);
    final items = await ref.read(passwordsRepositoryProvider).getAll();
    if (items.isEmpty) {
      state = const HibpDone(breached: [], totalChecked: 0);
      return;
    }

    state = HibpChecking(checked: 0, total: items.length);

    try {
      final service = ref.read(securityAnalysisServiceProvider);
      final breached = await service.checkCompromisedPasswords(
        items,
        onProgress: (progress) {
          // Точечное обновление состояния.
          state = HibpChecking(
            checked: progress.checked,
            total: progress.total,
          );
        },
      );

      if (checker.hasNetworkError) {
        state = const HibpNetworkError();
        return;
      }

      state = HibpDone(breached: breached, totalChecked: items.length);
    } catch (e, s) {
      AppLogger.error('HIBP batch failed: ${e.runtimeType}, stackTrace: $s');
      state = const HibpNetworkError();
    }
  }

  /// Сброс в idle после показа SnackBar.
  void dismissError() => state = const HibpIdle();
}

final hibpCheckControllerProvider =
    NotifierProvider.autoDispose<HibpCheckController, HibpCheckState>(
      HibpCheckController.new,
    );

/// Провайдер для SnackBar-слушателя (ref.listen).
/// Возвращает локализованное сообщение об ошибке или null.
String? hibpErrorMessage(HibpCheckState state, AppLocalizations l10n) {
  return switch (state) {
    HibpNetworkError() => l10n.securityHibpNetworkError,
    _ => null,
  };
}
