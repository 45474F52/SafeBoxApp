import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/clipboard_policy.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';

final class BackupState {
  const BackupState({
    required this.mnemonic,
    required this.isConfirmed,
    required this.isSaved,
    required this.isCopied,
    required this.isSubmitting,
  });

  final Sensitive<String> mnemonic;
  final bool isConfirmed;
  final bool isSaved;
  final bool isCopied;
  final bool isSubmitting;

  BackupState copyWith({
    bool? isConfirmed,
    bool? isSaved,
    bool? isCopied,
    bool? isSubmitting,
  }) => BackupState(
    mnemonic: mnemonic,
    isConfirmed: isConfirmed ?? this.isConfirmed,
    isSaved: isSaved ?? this.isSaved,
    isCopied: isCopied ?? this.isCopied,
    isSubmitting: isSubmitting ?? this.isSubmitting,
  );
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

    final settings = await ref.read(settingsRepositoryProvider).get();

    return BackupState(
      mnemonic: mnemonic,
      isConfirmed: settings.isBackupCompleted,
      isSaved: settings.isBackupCompleted,
      isCopied: false,
      isSubmitting: false,
    );
  }

  void setConfirmed(bool value) {
    final current = state.value;
    if (current == null || _disposed) return;
    state = AsyncData(current.copyWith(isConfirmed: value));
  }

  Future<void> copy() async {
    final current = state.value;
    if (current == null || _disposed) return;

    await ref
        .read(clipboardServiceProvider)
        .copy(current.mnemonic.value, autoClear: ClipboardPolicy.secretTtl);

    state = AsyncData(current.copyWith(isCopied: true));
    unawaited(
      Future<void>.delayed(const Duration(seconds: 2)).then((_) {
        if (_disposed) return;
        final v = state.value;
        if (v == null) return;
        state = AsyncData(v.copyWith(isCopied: false));
      }),
    );
  }

  Future<String?> confirm() async {
    final current = state.value;
    if (current == null || _disposed) return null;
    if (current.isSubmitting) return null;

    state = AsyncData(current.copyWith(isSubmitting: true));
    try {
      final ok = await ref
          .read(settingsControllerProvider.notifier)
          .setBackupCompleted(true);
      if (_disposed) return null;
      if (ok && !_disposed) {
        final v = state.value;
        if (v != null) state = AsyncData(v.copyWith(isSaved: true));
      }
      return ok ? null : 'backupSaveFailed';
    } finally {
      if (!_disposed) {
        final v = state.value;
        if (v != null) state = AsyncData(v.copyWith(isSubmitting: false));
      }
    }
  }
}
