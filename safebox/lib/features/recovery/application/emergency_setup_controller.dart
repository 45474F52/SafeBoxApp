import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';

final class EmergencySetupState {
  const EmergencySetupState({
    required this.inactivityDays,
    required this.totalShares,
    required this.threshold,
    required this.isGenerating,
  });
  final int inactivityDays;
  final int totalShares;
  final int threshold;
  final bool isGenerating;

  EmergencySetupState copyWith({
    int? inactivityDays,
    int? totalShares,
    int? threshold,
    bool? isGenerating,
  }) => EmergencySetupState(
    inactivityDays: inactivityDays ?? this.inactivityDays,
    totalShares: totalShares ?? this.totalShares,
    threshold: threshold ?? this.threshold,
    isGenerating: isGenerating ?? this.isGenerating,
  );
}

final emergencySetupControllerProvider =
    NotifierProvider.autoDispose<EmergencySetupController, EmergencySetupState>(
      EmergencySetupController.new,
    );

class EmergencySetupController extends Notifier<EmergencySetupState> {
  bool _disposed = false;

  @override
  EmergencySetupState build() {
    ref.onDispose(() {
      _disposed = true;
    });
    return const EmergencySetupState(
      inactivityDays: 30,
      totalShares: 5,
      threshold: 3,
      isGenerating: false,
    );
  }

  void setInactivityDays(int value) {
    if (_disposed) return;
    state = state.copyWith(inactivityDays: value.clamp(7, 90));
  }

  void setTotalShares(int value) {
    if (_disposed) return;
    final next = value.clamp(3, 9);
    state = state.copyWith(
      totalShares: next,
      threshold: state.threshold > next ? next : state.threshold,
    );
  }

  void setThreshold(int value) {
    if (_disposed) return;
    state = state.copyWith(threshold: value.clamp(2, state.totalShares));
  }

  Future<({List<Sensitive<String>> shares, int threshold, String? errorKey})>
  generate() async {
    if (state.isGenerating || _disposed) {
      return (
        shares: const <Sensitive<String>>[],
        threshold: state.threshold,
        errorKey: null,
      );
    }
    state = state.copyWith(isGenerating: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final session = ref.read(sessionControllerProvider);
      if (session is! SessionUnlocked) {
        return (
          shares: const <Sensitive<String>>[],
          threshold: state.threshold,
          errorKey: 'vaultLocked',
        );
      }

      final shares = await ref
          .read(recoveryCryptoProvider)
          .splitKey(
            session.key,
            total: state.totalShares,
            threshold: state.threshold,
          );

      // Конфиг сохраняем только после успешной генерации.
      await ref
          .read(emergencyAccessRepositoryProvider)
          .saveConfig(
            EmergencyAccessConfig(
              inactivityDays: state.inactivityDays,
              totalShares: state.totalShares,
              threshold: state.threshold,
              lastActivity: DateTime.now().toUtc(),
              isEnabled: true,
            ),
          );

      return (shares: shares, threshold: state.threshold, errorKey: null);
    } catch (e) {
      AppLogger.error('emergency setup failed (${e.runtimeType})');
      return (
        shares: const <Sensitive<String>>[],
        threshold: state.threshold,
        errorKey: 'emergencyGenerateFailed',
      );
    } finally {
      busy.end();
      if (!_disposed) state = state.copyWith(isGenerating: false);
    }
  }
}
