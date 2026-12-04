import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/features/recovery/application/emergency_status_provider.dart';

final class EmergencySetupState {
  const EmergencySetupState({
    required this.inactivityDays,
    required this.totalShares,
    required this.threshold,
    required this.isGenerating,
    this.shares = const [],
    this.generatedThreshold = 0,
  });

  final int inactivityDays;
  final int totalShares;
  final int threshold;
  final bool isGenerating;
  final List<Sensitive<String>> shares;
  final int generatedThreshold;

  bool get hasGenerated => shares.isNotEmpty;

  EmergencySetupState copyWith({
    int? inactivityDays,
    int? totalShares,
    int? threshold,
    bool? isGenerating,
    List<Sensitive<String>>? shares,
    int? generatedThreshold,
  }) => EmergencySetupState(
    inactivityDays: inactivityDays ?? this.inactivityDays,
    totalShares: totalShares ?? this.totalShares,
    threshold: threshold ?? this.threshold,
    isGenerating: isGenerating ?? this.isGenerating,
    shares: shares ?? this.shares,
    generatedThreshold: generatedThreshold ?? this.generatedThreshold,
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

  Future<String?> generate() async {
    if (state.isGenerating || _disposed) return null;
    state = state.copyWith(isGenerating: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final session = ref.read(sessionControllerProvider);
      if (session is! SessionUnlocked) {
        return 'vaultLocked';
      }

      final shares = await ref
          .read(recoveryCryptoProvider)
          .splitKey(
            session.key,
            total: state.totalShares,
            threshold: state.threshold,
          );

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

      ref.invalidate(emergencyStatusProvider);

      if (!_disposed) {
        state = state.copyWith(
          shares: shares,
          generatedThreshold: state.threshold,
        );
      }
      return null;
    } catch (e) {
      AppLogger.error('emergency setup failed (${e.runtimeType})');
      return 'emergencyGenerateFailed';
    } finally {
      busy.end();
      if (!_disposed) {
        state = state.copyWith(isGenerating: false);
      }
    }
  }

  Future<String?> disable() async {
    if (state.isGenerating || _disposed) return null;
    state = state.copyWith(isGenerating: true);
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      await ref.read(emergencyAccessRepositoryProvider).disable();
      ref.invalidate(emergencyAccessConfigProvider);
      if (!_disposed) {
        state = state.copyWith(shares: const [], generatedThreshold: 0);
      }
      return null;
    } catch (e) {
      AppLogger.error('emergency disable failed (${e.runtimeType})');
      return 'emergencyDisableFailed';
    } finally {
      busy.end();
      if (!_disposed) state = state.copyWith(isGenerating: false);
    }
  }
}
