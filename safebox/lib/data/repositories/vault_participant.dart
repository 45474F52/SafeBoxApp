import 'package:safebox/data/storage/encrypted_file_storage.dart';

/// Участник vault-оркестрации (VaultRepositoryImpl):
/// своё хранилище + прогрев/сброс кэша.
abstract interface class VaultParticipant {
  EncryptedFileStorage get storage;
  Future<void> warmUp();
  void clearCache();
}
