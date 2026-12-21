import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/security/master_password_strength_service.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/usecases/change_master_password.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

enum ChangeMasterPasswordOutcome {
  success,
  successLegacyRequired,
  wrongCurrent,
  failed,
  busy,
}

final changeMasterPasswordControllerProvider =
    NotifierProvider<ChangeMasterPasswordController, ChangeMasterPasswordState>(
      ChangeMasterPasswordController.new,
    );

final class ChangeMasterPasswordState {
  const ChangeMasterPasswordState({this.isSubmitting = false});

  final bool isSubmitting;

  ChangeMasterPasswordState copyWith({bool? isSubmitting}) =>
      ChangeMasterPasswordState(
        isSubmitting: isSubmitting ?? this.isSubmitting,
      );
}

final class ChangeMasterPasswordController
    extends Notifier<ChangeMasterPasswordState> {
  @override
  ChangeMasterPasswordState build() => const ChangeMasterPasswordState();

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

  Future<ChangeMasterPasswordOutcome> submit({
    required String current,
    required String next,
  }) async {
    if (state.isSubmitting) return ChangeMasterPasswordOutcome.busy;
    if (ref.read(sessionControllerProvider) is! SessionUnlocked) {
      return ChangeMasterPasswordOutcome.failed;
    }

    state = state.copyWith(isSubmitting: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();

    try {
      final useCase = ChangeMasterPassword(
        masterKey: ref.read(sessionMasterKeyProvider),
        biometrics: ref.read(biometricsRepositoryProvider),
        audit: ref.read(auditLogRepositoryProvider),
        emergencyAccess: ref.read(emergencyAccessRepositoryProvider),
      );

      final result = await useCase(current: current, next: next);

      if (result.status == ChangeMasterPasswordStatus.success ||
          result.status == ChangeMasterPasswordStatus.successLegacyRequired) {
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

        return result.legacyDecisionRequired
            ? ChangeMasterPasswordOutcome.successLegacyRequired
            : ChangeMasterPasswordOutcome.success;
      }

      return switch (result.status) {
        ChangeMasterPasswordStatus.wrongCurrent =>
          ChangeMasterPasswordOutcome.wrongCurrent,
        _ => ChangeMasterPasswordOutcome.failed,
      };
    } finally {
      busy.end();
      state = state.copyWith(isSubmitting: false);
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
