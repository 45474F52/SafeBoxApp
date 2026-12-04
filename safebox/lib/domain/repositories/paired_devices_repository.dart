import 'package:riverpod/riverpod.dart';
import 'package:safebox/domain/entities/paired_device.dart';

/// Список доверенных устройств. Не шифруется vault-ключом (публичные данные),
/// живёт отдельным файлом рядом с настройками.
abstract interface class PairedDevicesRepository {
  Future<List<PairedDevice>> getAll();

  Future<PairedDevice?> getByFingerprint(String fingerprint);

  /// Upsert по fingerprint.
  Future<void> save(PairedDevice device);

  Future<void> remove(String fingerprint);

  Future<void> clear();

  /// Перечитать файл в кэш.
  Future<void> refresh();
}

final pairedDevicesRepositoryProvider = Provider<PairedDevicesRepository>(
  (ref) => throw UnimplementedError(
    'PairedDevicesRepository: нужен override в app/providers',
  ),
);
