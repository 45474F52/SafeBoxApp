import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:safebox/app/providers/biometrics_providers.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/error/biometrics_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';

/// Показывать ли кнопку биометрии на логине. Screen-scoped.
final biometricsLoginAvailableProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  final repo = ref.watch(biometricsRepositoryProvider);
  if (!await repo.isEnabled()) return false;
  final settings = await ref.watch(settingsRepositoryProvider).get();
  if (!settings.biometricsEnabled) return false;
  return repo.isDeviceSupported();
});

/// Состояние — isBusy.
final biometricsLoginControllerProvider =
    NotifierProvider<BiometricsLoginController, bool>(
      BiometricsLoginController.new,
    );

final class BiometricsLoginController extends Notifier<bool> {
  @override
  bool build() => false;

  /// null = успех (сессия открыта), иначе ключ ARB-строки.
  /// [messages] — только Android; на Windows игнорируется.
  Future<String?> unlock({
    required String reason,
    AndroidAuthMessages? messages,
  }) async {
    if (state) return 'biometricsFailed'; // защита от двойного вызова
    state = true;
    try {
      final key = await ref
          .read(biometricsRepositoryProvider)
          .unlock(reason: reason, messages: messages);
      await ref.read(sessionControllerProvider.notifier).unlock(key);
      return null;
    } on BiometricsStaleCredentialsException {
      await _dropFlag();
      return 'biometricsStale';
    } on BiometricsNotEnabledException {
      await _dropFlag();
      return 'biometricsNotEnabled';
    } on BiometricsException catch (e) {
      if (e is BiometricsUnavailableException) {
        // Палец/лицо удалили из системы — прячем кнопку, fallback мастер-пароль.
        ref.invalidate(biometricsLoginAvailableProvider);
        ref.invalidate(biometricsKindsProvider);
      }
      return biometricsErrorMessageKey(e);
    } catch (e) {
      AppLogger.error('Biometric login failed (${e.runtimeType})');
      return 'biometricsFailed';
    } finally {
      state = false;
    }
  }

  /// Пароль в secure storage уже удалён — синхронизируем UI-флаг.
  Future<void> _dropFlag() async {
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final settings = await repo.get();
      if (settings.biometricsEnabled) {
        await repo.save(settings.copyWith(biometricsEnabled: false));
      }
    } catch (e) {
      AppLogger.error('Biometrics flag sync failed (${e.runtimeType})');
    }
    ref.invalidate(biometricsLoginAvailableProvider);
    ref.invalidate(biometricsKindsProvider);
  }
}
