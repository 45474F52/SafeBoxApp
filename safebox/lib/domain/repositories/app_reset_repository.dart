import 'package:riverpod/riverpod.dart';

/// Полный сброс состояния приложения: файлы vault, plain-JSON состояния,
/// ключи в системном keystore. Вызывать только при заблокированной сессии.
abstract interface class AppResetRepository {
  /// Бросает StorageException, если сброс неполный.
  Future<void> wipe();
}

final appResetRepositoryProvider = Provider<AppResetRepository>(
  (ref) => throw UnimplementedError(
    'AppResetRepository: нужен override в app/providers',
  ),
);
