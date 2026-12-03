import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/usecases/change_master_password.dart';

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
      );
      final result = await useCase(current: current, next: next);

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
}
