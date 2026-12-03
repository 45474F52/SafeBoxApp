import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/clipboard_policy.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';

final class BackupState {
  const BackupState({required this.mnemonic, required this.isCopied});
  final Sensitive<String> mnemonic;
  final bool isCopied;

  BackupState copyWith({bool? isCopied}) =>
      BackupState(mnemonic: mnemonic, isCopied: isCopied ?? this.isCopied);
}

final backupControllerProvider =
    AsyncNotifierProvider.autoDispose<BackupController, BackupState>(
      BackupController.new,
    );

class BackupController extends AsyncNotifier<BackupState> {
  bool _disposed = false;

  @override
  Future<BackupState> build() async {
    ref.onDispose(() {
      _disposed = true;
    });

    final session = ref.read(sessionControllerProvider);
    if (session is! SessionUnlocked) {
      throw StateError('Vault is locked');
    }

    final mnemonic = await ref
        .read(sessionMasterKeyProvider)
        .getMnemonic(session.key);
    return BackupState(mnemonic: mnemonic, isCopied: false);
  }

  Future<void> copy() async {
    final current = state.value;
    if (current == null || _disposed) return;

    await ref
        .read(clipboardServiceProvider)
        .copy(current.mnemonic.value, autoClear: ClipboardPolicy.secretTtl);

    state = AsyncData(current.copyWith(isCopied: true));
    Future.delayed(const Duration(seconds: 2), () {
      if (_disposed) return;
      final v = state.value;
      if (v == null) return;
      state = AsyncData(v.copyWith(isCopied: false));
    });
  }
}
