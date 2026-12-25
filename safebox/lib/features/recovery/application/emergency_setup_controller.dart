import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/session/session_state.dart';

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

/// Session-scoped: нужен, чтобы LegacyKitDecisionHost мог подготовить shares
/// ДО монтирования SharesScreen, не рискуя автодиспозом между push-ом.
final emergencySetupControllerProvider =
    NotifierProvider<EmergencySetupController, EmergencySetupState>(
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
      final repo = ref.read(emergencyAccessRepositoryProvider);
      // Перегенерация kit не должна терять настройки check-in.
      final previous = await repo.getConfig();
      final keepCheckIn = previous?.checkInEnabled ?? false;
      final now = DateTime.now().toUtc();
      await repo.saveConfig(
        EmergencyAccessConfig(
          inactivityDays: state.inactivityDays,
          totalShares: state.totalShares,
          threshold: state.threshold,
          lastActivity: now,
          isEnabled: true,
          needsReenrollment: false,
          checkInEnabled: keepCheckIn,
          lastCheckInAt: keepCheckIn ? now : previous?.lastCheckInAt,
        ),
      );
      ref.invalidate(emergencyAccessConfigProvider);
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

  /// Switch «Check-in». Включение = пользователь активен → таймер с нуля.
  Future<String?> setCheckInEnabled(bool value) async {
    if (state.isGenerating || _disposed) return null;
    state = state.copyWith(isGenerating: true);
    try {
      final repo = ref.read(emergencyAccessRepositoryProvider);
      final config = await repo.getConfig();
      if (config == null || !config.isEnabled) return 'checkInFailed';
      final now = DateTime.now().toUtc();
      await repo.saveConfig(
        value
            ? config.copyWith(
                checkInEnabled: true,
                lastCheckInAt: now,
                lastActivity: now,
              )
            : config.copyWith(checkInEnabled: false),
      );
      ref.invalidate(emergencyAccessConfigProvider);
      return null;
    } catch (e) {
      AppLogger.error('check-in toggle failed (${e.runtimeType})');
      return 'checkInFailed';
    } finally {
      if (!_disposed) state = state.copyWith(isGenerating: false);
    }
  }

  /// Кнопка «Я жив» — явный check-in без троттлинга.
  Future<String?> checkIn() async {
    if (state.isGenerating || _disposed) return null;
    state = state.copyWith(isGenerating: true);
    try {
      await ref.read(emergencyAccessRepositoryProvider).checkIn(force: true);
      ref.invalidate(emergencyAccessConfigProvider);
      return null;
    } catch (e) {
      AppLogger.error('check-in failed (${e.runtimeType})');
      return 'checkInFailed';
    } finally {
      if (!_disposed) state = state.copyWith(isGenerating: false);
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

  /// Используется LegacyKitDecisionHost для передачи новых шар
  /// после смены мастер-пароля на экран SharesScreen.
  void prepareReshare(List<Sensitive<String>> shares, int threshold) {
    if (_disposed) return;
    state = state.copyWith(shares: shares, generatedThreshold: threshold);
  }

  /// Очистка после того, как пользователь просмотрел shares.
  void clearShares() {
    if (_disposed) return;
    state = state.copyWith(shares: const [], generatedThreshold: 0);
  }
}
