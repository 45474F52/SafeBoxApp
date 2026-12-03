import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';

/// Статус цифрового наследия.
final emergencyStatusProvider =
    FutureProvider.autoDispose<EmergencyAccessConfig?>((ref) async {
      return ref.read(emergencyAccessRepositoryProvider).getConfig();
    });
