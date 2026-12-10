import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/repositories/audit_log_repository.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';
import 'package:safebox/domain/security/master_password_strength_service.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/change_master_password.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final changeMasterPasswordControllerProvider =
    NotifierProvider<ChangeMasterPasswordController, bool>(
      ChangeMasterPasswordController.new,
    );

final class ChangeMasterPasswordController extends Notifier<bool> {
  @override
  bool build() => false;

  String? validate({
    required String current,
    required String next,
    required String repeat,
  }) {
    if (current.isEmpty || next.isEmpty) return 'fieldRequired';
    if (next.length < 8) return 'passwordTooShort';
    if (next == current) return 'passwordSameAsCurrent';
    if (next != repeat) return 'passwordsDoNotMatch';
    return null;
  }

  Future<String?> submit({
    required String current,
    required String next,
  }) async {
    if (state) return null;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      return 'changeMasterPasswordFailed';
    }

    state = true;
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final useCase = ChangeMasterPassword(
        masterKey: ref.read(sessionMasterKeyProvider),
        biometrics: ref.read(biometricsRepositoryProvider),
        audit: ref.read(auditLogRepositoryProvider),
      );

      final result = await useCase(current: current, next: next);

      if (result.status == ChangeMasterPasswordStatus.success) {
        await _invalidateBiometrics();
        try {
          await ref
              .read(settingsControllerProvider.notifier)
              .setLastMasterPasswordChange(DateTime.now().toUtc());
          final strength = await ref
              .read(masterPasswordStrengthServiceProvider)
              .check(next);
          await ref
              .read(settingsControllerProvider.notifier)
              .setMasterPasswordStrength(strength);
        } catch (e) {
          AppLogger.error('strength flag save failed (${e.runtimeType})');
        }
      }

      return switch (result.status) {
        ChangeMasterPasswordStatus.success => null,
        ChangeMasterPasswordStatus.wrongCurrent =>
          'changeMasterPasswordWrongCurrent',
        ChangeMasterPasswordStatus.failed => 'changeMasterPasswordFailed',
      };
    } finally {
      busy.end();
      state = false;
    }
  }

  Future<void> _invalidateBiometrics() async {
    try {
      await ref.read(biometricsRepositoryProvider).disable();
    } catch (e) {
      AppLogger.error('Biometrics disable failed (${e.runtimeType})');
    }
    await ref
        .read(settingsControllerProvider.notifier)
        .setBiometricsEnabled(false);
  }
}
