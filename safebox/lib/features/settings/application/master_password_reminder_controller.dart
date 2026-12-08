import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final class MasterPasswordReminderState {
  const MasterPasswordReminderState({
    this.pending = false,
    this.days = 0,
    this.isWeak = false,
  });

  final bool pending;
  final int days;
  final bool isWeak;
}

/// keepAlive: одноразовость на весь запуск приложения.
final masterPasswordReminderControllerProvider =
    NotifierProvider<
      MasterPasswordReminderController,
      MasterPasswordReminderState
    >(MasterPasswordReminderController.new);

final class MasterPasswordReminderController
    extends Notifier<MasterPasswordReminderState> {
  static const int _weakIntervalDays = 7;
  static const int _normalIntervalDays = 30;

  bool _evaluated = false;

  @override
  MasterPasswordReminderState build() => const MasterPasswordReminderState();

  Future<void> evaluate() async {
    if (_evaluated) return;
    _evaluated = true;

    final controller = ref.read(settingsControllerProvider.notifier);
    try {
      final settings = await ref.read(settingsControllerProvider.future);
      final now = DateTime.now().toUtc();
      final last = settings.lastMasterPasswordChange;

      // Старые пользователи: молча ставим точку отсчёта, не пугаем сразу.
      if (last == null) {
        await controller.setLastMasterPasswordChange(now);
        return;
      }

      final age = now.difference(last.toUtc()).inDays;
      if (age < settings.masterPasswordReminderDays) return;

      final isWeak =
          settings.masterPasswordStrength == MasterPasswordStrength.weak;
      final gate = isWeak ? _weakIntervalDays : _normalIntervalDays;
      final shownAt = settings.masterPasswordReminderShownAt;
      if (shownAt != null && now.difference(shownAt.toUtc()).inDays < gate) {
        return;
      }

      // Персист до показа: краш не зациклит напоминание.
      await controller.setMasterPasswordReminderShownAt(now);
      if (!ref.mounted) return;
      state = MasterPasswordReminderState(
        pending: true,
        days: age,
        isWeak: isWeak,
      );
    } catch (e) {
      AppLogger.error('Master reminder check failed (${e.runtimeType})');
    }
  }

  void consume() => state = const MasterPasswordReminderState();
}
