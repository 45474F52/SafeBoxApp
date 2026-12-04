import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';

abstract class EmergencyAccessRepository {
  Future<EmergencyAccessConfig?> getConfig();
  Future<void> saveConfig(EmergencyAccessConfig config);
  Future<void> updateLastActivity();
  Future<bool> isEmergencyModeActive();
  Future<void> disable();
}

final emergencyAccessRepositoryProvider = Provider<EmergencyAccessRepository>(
  (ref) =>
      throw UnimplementedError('EmergencyAccessRepository binding is missing'),
);

final emergencyAccessConfigProvider =
    FutureProvider.autoDispose<EmergencyAccessConfig?>(
      (ref) => ref.watch(emergencyAccessRepositoryProvider).getConfig(),
    );
