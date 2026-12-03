import 'package:safebox/data/mappers/app_settings_dto.dart';
import 'package:safebox/data/mappers/vault_json.dart';
import 'package:safebox/data/repositories/serialized_repository.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/data/storage/encrypted_file_storage.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// Файл — JSON-объект AppSettingsDto. Нет файла → дефолты AppSettings.
/// Внимание: по зафиксированному формату шифруется vault-ключом (п.3 решений).
final class SettingsRepositoryImpl
    with SerializedRepository
    implements SettingsRepository, VaultParticipant {
  SettingsRepositoryImpl({required EncryptedFileStorage storage})
    : _storage = storage;

  final EncryptedFileStorage _storage;
  AppSettings? _cache;

  @override
  EncryptedFileStorage get storage => _storage;

  @override
  void clearCache() => _cache = null;

  @override
  Future<void> warmUp() => serialized(() async {
    _cache = await _load();
  });

  @override
  Future<AppSettings> get() async {
    final cached = _cache;
    if (cached != null) return cached;

    // Locked-read: отдаём дефолт транзитом, НЕ кэшируем. Иначе lock травит
    // _cache=false, и последующий unlock (если repo не пересоздан принудительно)
    // вернёт отравленный кэш вместо диска.
    if (_storage.isLocked) return const AppSettings();

    await warmUp();
    return _cache!;
  }

  @override
  Future<void> save(AppSettings settings) => serialized(() async {
    await _storage.write(
      VaultJson.encode(
        AppSettingsMapper.fromEntity(settings).toJson(),
        'settings',
      ),
    );
    _cache = settings;
  });

  @override
  Future<void> reset() => save(const AppSettings());

  Future<AppSettings> _load() async {
    final raw = await _storage.read();
    if (raw == null) return const AppSettings();
    return VaultJson.decodeObject(
      raw,
      'settings',
      (json) => AppSettingsMapper.toEntity(AppSettingsDto.fromJson(json)),
    );
  }
}
