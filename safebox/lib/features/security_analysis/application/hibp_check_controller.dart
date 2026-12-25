import 'dart:async';

import 'package:riverpod/riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/entities/password_leak_info.dart';
import 'package:safebox/domain/notifications/notification_state.dart';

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

      await _persistLeakMarks(items, results);

      AppLogger.info(
        'HIBP batch: total=${items.length}, breached=${breached.length}',
      );
      safeSet(HibpDone(breached: breached, totalChecked: items.length));
      unawaited(ref.read(notificationsProvider).showHibpLeak(breached.length));
    } catch (e, s) {
      AppLogger.error('HIBP batch failed: ${e.runtimeType}, stackTrace: $s');
      if (alive()) safeSet(const HibpNetworkError());
    } finally {
      if (generation == _generation) _running = false;
    }
  }

  /// Метки «найден в утечке» + отметка запуска, чтобы планировщик
  /// не повторял проверку сразу после ручной.
  Future<void> _persistLeakMarks(
    List<PasswordItem> items,
    Map<String, dynamic> results,
  ) async {
    try {
      final now = DateTime.now().toUtc();
      final entries = <String, PasswordLeakInfo>{};
      for (final item in items) {
        final result = results[item.password.value];
        if (result == null) continue;
        entries[item.id] = PasswordLeakInfo(
          leaked: result.isPwned as bool,
          checkedAt: now,
          pwnedCount: result.pwnedCount as int,
        );
      }
      await ref.read(leakIndexRepositoryProvider).putAll(entries);
      await ref
          .read(notificationStateRepositoryProvider)
          .markRun(NotificationStateKeys.hibpCheck, at: now);
      if (ref.mounted) ref.invalidate(leakIndexProvider);
    } catch (e) {
      AppLogger.warning('HIBP marks persist failed (${e.runtimeType})');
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
