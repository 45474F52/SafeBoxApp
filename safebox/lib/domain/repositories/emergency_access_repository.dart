import 'package:safebox/domain/entities/emergency_access_config.dart';

abstract class EmergencyAccessRepository {
  Future<EmergencyAccessConfig?> getConfig();
  Future<void> saveConfig(EmergencyAccessConfig config);
  Future<void> updateLastActivity();
  Future<bool> isEmergencyModeActive();
  Future<void> disable();
  Future<void> markNeedsReenrollment();
  Future<void> clearNeedsReenrollment();
}
