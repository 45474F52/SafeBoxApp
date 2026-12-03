import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// Session-scoped: пересоздаётся при смене сессии/ключа (repo watch'ит session).
final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

final class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.watch(settingsRepositoryProvider).get();

  Future<bool> setAutoLockTimeout(Duration? timeout) =>
      _save((s) => s.copyWith(autoLockTimeout: timeout));

  Future<bool> setLockOnBackground(bool enabled) =>
      _save((s) => s.copyWith(lockOnBackground: enabled));

  Future<bool> setBackupCompleted(bool value) =>
      _save((s) => s.copyWith(isBackupCompleted: value));

  Future<bool> _save(AppSettings Function(AppSettings) mutate) async {
    final current =
        state.value ?? await ref.read(settingsRepositoryProvider).get();
    final next = mutate(current);
    try {
      await ref.read(settingsRepositoryProvider).save(next);
      state = AsyncData(next);
      return true;
    } catch (e) {
      AppLogger.error('Settings save failed (${e.runtimeType})');
      state = AsyncData(current);
      return false;
    }
  }
}
