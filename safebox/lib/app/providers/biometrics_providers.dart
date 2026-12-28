import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/domain/repositories/biometrics_repository.dart';

/// Доступные типы биометрии. autoDispose: перечитывается при каждом заходе
/// на логин/в настройки (пользователь мог добавить/удалить палец/лицо).
final biometricsKindsProvider = FutureProvider.autoDispose<Set<BiometricKind>>(
  (ref) => ref.watch(biometricsRepositoryProvider).availableKinds(),
);
