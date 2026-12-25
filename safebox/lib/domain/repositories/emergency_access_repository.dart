import 'package:safebox/domain/entities/emergency_access_config.dart';

abstract class EmergencyAccessRepository {
  Future<EmergencyAccessConfig?> getConfig();
  Future<void> saveConfig(EmergencyAccessConfig config);
  Future<void> updateLastActivity();
  Future<bool> isEmergencyModeActive();
  Future<void> disable();
  Future<void> markNeedsReenrollment();
  Future<void> clearNeedsReenrollment();

  /// Check-in «я жив»: обновляет lastCheckInAt + lastActivity, если
  /// Digital Legacy и check-in включены. [force] = явная кнопка (без
  /// троттлинга); авто-вызовы троттлятся (не чаще раза в час).
  Future<void> checkIn({bool force = false});
}
