import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/audit_event.dart';
import 'package:safebox/domain/repositories/app_reset_repository.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/vault/app_reset_epoch.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';

/// Состояние — isResetting.
final resetAllDataControllerProvider =
    NotifierProvider<ResetAllDataController, bool>(ResetAllDataController.new);

final class ResetAllDataController extends Notifier<bool> {
  @override
  bool build() => false;

  /// [expected] — локализованная фраза из ARB, контроллер о l10n не знает.
  String? validate({required String typed, required String expected}) {
    if (typed.trim().isEmpty) return 'fieldRequired';
    if (typed.trim() != expected) return 'resetDataPhraseMismatch';
    return null;
  }

  /// null = успех (app-слой уведёт на /create-master), иначе ключ ARB.
  Future<String?> resetAll() async {
    if (state) return null;
    if (ref.read(vaultBusyProvider)) return 'resetDataFailed';
    state = true;
    try {
      // Сначала lock: undo-очередь коммитится/чистится, репозитории теряют
      // ключ. После этого никто не сможет записать файлы поверх сброса.
      await ref.read(lockControllerProvider.notifier).lock();
      if (ref.read(sessionControllerProvider) is! SessionLocked) {
        return 'resetDataFailed';
      }

      await ref
          .read(auditLogRepositoryProvider)
          .log(AuditEventType.vaultCleared);

      final busy = ref.read(vaultBusyProvider.notifier)..begin();
      try {
        await ref.read(appResetRepositoryProvider).wipe();
        // SettingsRepositoryImpl биндится overrideWithValue: кэш живёт
        // в инстансе, invalidate его не сбросит. reset() пишет дефолты.
        await ref.read(settingsRepositoryProvider).reset();
      } finally {
        busy.end();
      }

      if (!ref.mounted) return null;
      ref.read(appResetEpochProvider.notifier).bump();
      return null;
    } catch (e) {
      AppLogger.error('App reset failed (${e.runtimeType})');
      return 'resetDataFailed';
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
