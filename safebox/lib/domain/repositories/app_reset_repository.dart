/// Полный сброс состояния приложения: файлы vault, plain-JSON состояния,
/// ключи в системном keystore. Вызывать только при заблокированной сессии.
abstract interface class AppResetRepository {
  /// Бросает StorageException, если сброс неполный.
  Future<void> wipe();
}
