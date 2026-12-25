import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/domain/entities/password_leak_info.dart';
import 'package:safebox/domain/notifications/notification_state.dart';
import 'package:safebox/domain/repositories/leak_index_repository.dart';
import 'package:safebox/domain/repositories/notification_state_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/security/hibp_checker.dart';
import 'package:safebox/domain/security/security_analysis_service.dart';

/// Проверки, требующие разблокированного vault. Только UI-изолят.
final class VaultNotificationChecks {
  VaultNotificationChecks({
    required PasswordsRepository passwords,
    required SettingsRepository settings,
    required HibpChecker hibp,
    required SecurityAnalysisService analysis,
    required LeakIndexRepository leakIndex,
    required NotificationStateRepository state,
    required NotificationService notifications,
    required void Function() onLeakIndexUpdated,
    DateTime Function()? now,
  }) : _passwords = passwords,
       _settings = settings,
       _hibp = hibp,
       _analysis = analysis,
       _leakIndex = leakIndex,
       _state = state,
       _notifications = notifications,
       _onLeakIndexUpdated = onLeakIndexUpdated,
       _now = now ?? DateTime.now;

  final PasswordsRepository _passwords;
  final SettingsRepository _settings;
  final HibpChecker _hibp;
  final SecurityAnalysisService _analysis;
  final LeakIndexRepository _leakIndex;
  final NotificationStateRepository _state;
  final NotificationService _notifications;
  final void Function() _onLeakIndexUpdated;
  final DateTime Function() _now;

  /// Обновляет метки утечек и показывает уведомление (если разрешено).
  Future<void> runHibp({bool force = false}) async {
    try {
      final settings = await _settings.get();
      final interval = settings.hibpCheckIntervalHours;
      if (!force) {
        if (interval <= 0) return;
        final state = await _state.get();
        final last = state.at(NotificationStateKeys.hibpCheck);
        if (last != null &&
            _now().toUtc().difference(last).inHours < interval) {
          return;
        }
      }

      final items = (await _passwords.getAll())
          .where((e) => e.deletedAt == null)
          .toList(growable: false);
      if (items.isEmpty) {
        await _state.markRun(NotificationStateKeys.hibpCheck);
        return;
      }

      final unique = items.map((e) => e.password.value).toSet().toList();
      final results = await _hibp.checkPasswordsBatch(unique, concurrency: 5);
      if (_hibp.hasNetworkError) return; // не отмечаем запуск → повторим позже

      final now = _now().toUtc();
      final entries = <String, PasswordLeakInfo>{};
      var leaked = 0;
      for (final item in items) {
        final result = results[item.password.value];
        if (result == null) continue;
        entries[item.id] = PasswordLeakInfo(
          leaked: result.isPwned,
          checkedAt: now,
          pwnedCount: result.pwnedCount,
        );
        if (result.isPwned) leaked++;
      }
      await _leakIndex.putAll(entries);
      _onLeakIndexUpdated();
      await _state.markRun(NotificationStateKeys.hibpCheck, at: now);
      AppLogger.info('HIBP scheduled check: checked=${entries.length}');
      await _notifications.showHibpLeak(leaked);
    } catch (e) {
      AppLogger.warning('HIBP check failed (${e.runtimeType})');
    }
  }

  Future<void> runWeakReused({bool force = false}) async {
    try {
      final settings = await _settings.get();
      final interval = settings.weakReusedReminderIntervalHours;
      if (!force) {
        if (interval <= 0) return;
        final state = await _state.get();
        final last = state.at(NotificationStateKeys.weakReusedCheck);
        if (last != null &&
            _now().toUtc().difference(last).inHours < interval) {
          return;
        }
      }

      final items = (await _passwords.getAll())
          .where((e) => e.deletedAt == null)
          .toList(growable: false);
      final report = await _analysis.analyze(items);
      await _state.markRun(NotificationStateKeys.weakReusedCheck);
      await _notifications.showWeakReused(
        report.weak.length,
        report.reused.length,
      );
    } catch (e) {
      AppLogger.warning('Weak/reused check failed (${e.runtimeType})');
    }
  }
}
