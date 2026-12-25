import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';

/// keepAlive: одноразовость проверки на цикл разблокировки.
/// Состояние — флаг «проверка идёт».
final masterPasswordReminderControllerProvider =
    NotifierProvider<MasterPasswordReminderController, bool>(
      MasterPasswordReminderController.new,
    );

/// Напоминание о мастер-пароле теперь уведомление, а не in-app диалог.
/// Интервалы, приоритет «давность > слабость» и тихие часы — в checks/service.
final class MasterPasswordReminderController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> evaluate() async {
    if (state) return;
    state = true;
    try {
      await ref.read(settingsNotificationChecksProvider).checkMasterPassword();
    } catch (e) {
      AppLogger.warning('Master reminder check failed (${e.runtimeType})');
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
